package com.gastrogit.media.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.media.application.port.in.ConfirmMediaUploadPort.ConfirmedMedia;
import com.gastrogit.media.application.port.in.RequestMediaUploadPort.RequestUploadCommand;
import com.gastrogit.media.application.port.out.MediaAssetRepository;
import com.gastrogit.media.application.port.out.MediaDeletionOutboxRepository;
import com.gastrogit.media.application.port.out.MediaOutboxTriggerPort;
import com.gastrogit.media.application.port.out.MediaStoragePort;
import com.gastrogit.media.application.port.out.MediaStoragePort.PresignedPut;
import com.gastrogit.media.application.port.out.MediaStoragePort.StoredObjectHead;
import com.gastrogit.media.domain.exception.InvalidMediaException;
import com.gastrogit.media.domain.exception.MediaAccessDeniedException;
import com.gastrogit.media.domain.exception.MediaQuotaExceededException;
import com.gastrogit.media.domain.exception.MediaUnavailableException;
import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.MediaAsset;
import com.gastrogit.media.domain.model.MediaDeletionOutboxEntry;
import com.gastrogit.media.domain.model.MediaPurpose;
import com.gastrogit.media.domain.model.MediaStatus;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.media.domain.model.UploadGrant;
import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.function.Consumer;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.mockito.InOrder;
import org.springframework.transaction.TransactionStatus;
import org.springframework.transaction.support.TransactionCallback;
import org.springframework.transaction.support.TransactionOperations;

class MediaUploadApplicationServiceTest {

    private static final Instant FIXED_NOW = Instant.parse("2026-12-26T18:30:00Z");
    private static final Clock FIXED_CLOCK = Clock.fixed(FIXED_NOW, ZoneOffset.UTC);
    private static final long MAX_TOTAL_BYTES = 8_589_934_592L;
    private static final long MAX_USER_BYTES = 52_428_800L;
    private static final String VALID_SHA256 = "abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789";
    private static final byte[] VALID_WEBP_HEADER =
            new byte[] {'R', 'I', 'F', 'F', 0x20, 0x00, 0x00, 0x00, 'W', 'E', 'B', 'P'};

    private final MediaAssetRepository mediaAssetRepository = mock(MediaAssetRepository.class);
    private final MediaDeletionOutboxRepository mediaDeletionOutboxRepository =
            mock(MediaDeletionOutboxRepository.class);
    private final MediaStoragePort mediaStoragePort = mock(MediaStoragePort.class);
    private final MediaOutboxTriggerPort mediaOutboxTriggerPort = mock(MediaOutboxTriggerPort.class);

    private final MediaUploadApplicationService service = new MediaUploadApplicationService(
            mediaAssetRepository,
            mediaDeletionOutboxRepository,
            mediaStoragePort,
            mediaOutboxTriggerPort,
            MAX_TOTAL_BYTES,
            MAX_USER_BYTES,
            FIXED_CLOCK);

    private UUID ownerUserId;
    private UUID mediaId;
    private SignedMediaUrl signedGetUrl;

    @BeforeEach
    void setUp() {
        ownerUserId = UUID.randomUUID();
        mediaId = UUID.randomUUID();
        signedGetUrl = new SignedMediaUrl("https://r2.example.com/signed-get", FIXED_NOW.plus(Duration.ofHours(2)));
        when(mediaStoragePort.isEnabled()).thenReturn(true);
    }

    @Test
    void shouldReturnExistingReadyAssetWithoutCreatingUploadWhenSha256Matches() {
        MediaAsset existing = MediaAsset.createPending(
                        mediaId,
                        ownerUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        245_760L,
                        VALID_SHA256,
                        1600,
                        1200,
                        FIXED_NOW.minusSeconds(300))
                .markReady(FIXED_NOW.minusSeconds(250));
        RequestUploadCommand command = new RequestUploadCommand(
                ownerUserId, MediaPurpose.RECIPE_PHOTO, "image/webp", 245_760L, VALID_SHA256, 1600, 1200);

        when(mediaAssetRepository.findReadyByOwnerPurposeAndSha256(
                        ownerUserId, MediaPurpose.RECIPE_PHOTO, VALID_SHA256))
                .thenReturn(Optional.of(existing));
        when(mediaStoragePort.presignGet(existing.getObjectKey(), CacheVisibility.PRIVATE))
                .thenReturn(signedGetUrl);

        UploadGrant grant = service.requestUpload(command);

        assertThat(grant.isAlreadyExists()).isTrue();
        assertThat(grant.getMediaId()).isEqualTo(mediaId);
        assertThat(grant.getStatus()).isEqualTo(MediaStatus.READY);
        assertThat(grant.getUrl()).isEqualTo(signedGetUrl.getUrl());
        assertThat(grant.getExpiresAt()).isEqualTo(signedGetUrl.getExpiresAt());
        assertThat(grant.getUploadUrl()).isNull();
        verify(mediaAssetRepository, never()).lockQuotaForUpdate();
        verify(mediaAssetRepository, never()).save(any());
        verify(mediaStoragePort, never()).presignPut(anyString(), anyString(), anyLong(), any());
    }

    @Test
    void shouldCreatePendingAssetAndReturnPresignedPutWhenNew() {
        RequestUploadCommand command = new RequestUploadCommand(
                ownerUserId, MediaPurpose.RECIPE_PHOTO, "image/webp", 300_000L, VALID_SHA256, 1600, 1200);
        Instant putExpiresAt = FIXED_NOW.plus(Duration.ofMinutes(5));
        Map<String, String> headers = Map.of("Content-Type", "image/webp", "Content-Length", "300000");

        when(mediaAssetRepository.findReadyByOwnerPurposeAndSha256(
                        ownerUserId, MediaPurpose.RECIPE_PHOTO, VALID_SHA256))
                .thenReturn(Optional.empty());
        when(mediaAssetRepository.sumActiveBytesTotal()).thenReturn(1_000_000L);
        when(mediaAssetRepository.sumActiveBytesByOwnerUserId(ownerUserId)).thenReturn(500_000L);
        when(mediaAssetRepository.save(any(MediaAsset.class))).thenAnswer(inv -> inv.getArgument(0));
        when(mediaStoragePort.presignPut(anyString(), eq("image/webp"), eq(300_000L), eq(Duration.ofMinutes(5))))
                .thenReturn(new PresignedPut("https://r2.example.com/put-url", headers, putExpiresAt));

        UploadGrant grant = service.requestUpload(command);

        ArgumentCaptor<MediaAsset> savedCaptor = ArgumentCaptor.forClass(MediaAsset.class);
        InOrder inOrder = inOrder(mediaAssetRepository);
        inOrder.verify(mediaAssetRepository).lockQuotaForUpdate();
        inOrder.verify(mediaAssetRepository).sumActiveBytesTotal();
        inOrder.verify(mediaAssetRepository).sumActiveBytesByOwnerUserId(ownerUserId);
        inOrder.verify(mediaAssetRepository).save(savedCaptor.capture());
        MediaAsset saved = savedCaptor.getValue();

        assertThat(saved.getStatus()).isEqualTo(MediaStatus.PENDING);
        assertThat(saved.getOwnerUserId()).isEqualTo(ownerUserId);
        assertThat(saved.getPurpose()).isEqualTo(MediaPurpose.RECIPE_PHOTO);
        assertThat(saved.getSizeBytes()).isEqualTo(300_000L);
        assertThat(saved.getObjectKey()).isEqualTo("recipes/" + ownerUserId + "/" + saved.getId() + ".webp");
        assertThat(saved.getCreatedAt()).isEqualTo(FIXED_NOW);

        assertThat(grant.isAlreadyExists()).isFalse();
        assertThat(grant.getMediaId()).isEqualTo(saved.getId());
        assertThat(grant.getStatus()).isEqualTo(MediaStatus.PENDING);
        assertThat(grant.getUploadUrl()).isEqualTo("https://r2.example.com/put-url");
        assertThat(grant.getRequiredHeaders()).isEqualTo(headers);
        assertThat(grant.getExpiresAt()).isEqualTo(putExpiresAt);
        assertThat(grant.getUrl()).isNull();
    }

    @Test
    void shouldThrowMediaUnavailableWhenStorageDisabled() {
        when(mediaStoragePort.isEnabled()).thenReturn(false);
        RequestUploadCommand command = new RequestUploadCommand(
                ownerUserId, MediaPurpose.AVATAR, "image/webp", 100_000L, VALID_SHA256, 512, 512);

        assertThatThrownBy(() -> service.requestUpload(command)).isInstanceOf(MediaUnavailableException.class);

        verify(mediaAssetRepository, never()).lockQuotaForUpdate();
        verify(mediaAssetRepository, never()).save(any());
        verify(mediaStoragePort, never()).presignPut(anyString(), anyString(), anyLong(), any());
    }

    @Test
    void shouldThrowGlobalQuotaExceededWhenTotalActiveBytesExceedsCap() {
        RequestUploadCommand command = new RequestUploadCommand(
                ownerUserId, MediaPurpose.RECIPE_PHOTO, "image/webp", 500_000L, VALID_SHA256, 1200, 900);
        when(mediaAssetRepository.findReadyByOwnerPurposeAndSha256(
                        ownerUserId, MediaPurpose.RECIPE_PHOTO, VALID_SHA256))
                .thenReturn(Optional.empty());
        // Global active bytes leaves only 499_999 bytes free: exceeds MAX_TOTAL_BYTES
        when(mediaAssetRepository.sumActiveBytesTotal()).thenReturn(MAX_TOTAL_BYTES - 499_999L);

        assertThatThrownBy(() -> service.requestUpload(command))
                .isInstanceOf(MediaQuotaExceededException.class)
                .satisfies(ex -> {
                    MediaQuotaExceededException quotaEx = (MediaQuotaExceededException) ex;
                    assertThat(quotaEx.getScope()).isEqualTo(MediaQuotaExceededException.Scope.GLOBAL);
                    assertThat(quotaEx.errorCode()).isEqualTo("MEDIA_STORAGE_QUOTA_EXCEEDED");
                });

        verify(mediaAssetRepository, never()).save(any());
        verify(mediaStoragePort, never()).presignPut(anyString(), anyString(), anyLong(), any());
    }

    @Test
    void shouldThrowUserQuotaExceededWhenUserActiveBytesExceedsCap() {
        RequestUploadCommand command = new RequestUploadCommand(
                ownerUserId, MediaPurpose.RECIPE_PHOTO, "image/webp", 500_000L, VALID_SHA256, 1200, 900);
        when(mediaAssetRepository.findReadyByOwnerPurposeAndSha256(
                        ownerUserId, MediaPurpose.RECIPE_PHOTO, VALID_SHA256))
                .thenReturn(Optional.empty());
        when(mediaAssetRepository.sumActiveBytesTotal()).thenReturn(1_000_000L);
        // User active bytes leaves only 499_999 bytes free: exceeds MAX_USER_BYTES
        when(mediaAssetRepository.sumActiveBytesByOwnerUserId(ownerUserId)).thenReturn(MAX_USER_BYTES - 499_999L);

        assertThatThrownBy(() -> service.requestUpload(command))
                .isInstanceOf(MediaQuotaExceededException.class)
                .satisfies(ex -> {
                    MediaQuotaExceededException quotaEx = (MediaQuotaExceededException) ex;
                    assertThat(quotaEx.getScope()).isEqualTo(MediaQuotaExceededException.Scope.USER);
                    assertThat(quotaEx.errorCode()).isEqualTo("USER_MEDIA_QUOTA_EXCEEDED");
                });

        verify(mediaAssetRepository, never()).save(any());
        verify(mediaStoragePort, never()).presignPut(anyString(), anyString(), anyLong(), any());
    }

    @Test
    void shouldConfirmValidPendingUploadAndReturnSignedUrl() {
        MediaAsset pending = MediaAsset.createPending(
                mediaId,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/webp",
                245_760L,
                VALID_SHA256,
                1600,
                1200,
                FIXED_NOW.minusSeconds(20));
        when(mediaAssetRepository.findById(mediaId)).thenReturn(Optional.of(pending));
        when(mediaStoragePort.headObject(pending.getObjectKey()))
                .thenReturn(Optional.of(new StoredObjectHead(245_760L, "image/webp")));
        when(mediaStoragePort.readHeaderBytes(pending.getObjectKey(), 12)).thenReturn(Optional.of(VALID_WEBP_HEADER));
        when(mediaAssetRepository.updateStatusToReady(mediaId, FIXED_NOW)).thenReturn(true);
        when(mediaStoragePort.presignGet(pending.getObjectKey(), CacheVisibility.PRIVATE))
                .thenReturn(signedGetUrl);

        ConfirmedMedia result = service.confirmUpload(ownerUserId, mediaId);

        assertThat(result.asset().getStatus()).isEqualTo(MediaStatus.READY);
        assertThat(result.asset().getConfirmedAt()).isEqualTo(FIXED_NOW);
        assertThat(result.signedUrl()).isEqualTo(signedGetUrl);
        verify(mediaAssetRepository).updateStatusToReady(mediaId, FIXED_NOW);
        verify(mediaDeletionOutboxRepository, never()).enqueue(any());
        verify(mediaOutboxTriggerPort, never()).triggerDrainAfterCommit();
    }

    @Test
    void shouldBeIdempotentWhenConfirmingAlreadyReadyAsset() {
        MediaAsset ready = MediaAsset.createPending(
                        mediaId,
                        ownerUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        245_760L,
                        VALID_SHA256,
                        1600,
                        1200,
                        FIXED_NOW.minusSeconds(120))
                .markReady(FIXED_NOW.minusSeconds(60));
        when(mediaAssetRepository.findById(mediaId)).thenReturn(Optional.of(ready));
        when(mediaStoragePort.presignGet(ready.getObjectKey(), CacheVisibility.PRIVATE))
                .thenReturn(signedGetUrl);

        ConfirmedMedia result = service.confirmUpload(ownerUserId, mediaId);

        assertThat(result.asset()).isEqualTo(ready);
        assertThat(result.signedUrl()).isEqualTo(signedGetUrl);
        verify(mediaStoragePort, never()).headObject(anyString());
        verify(mediaStoragePort, never()).readHeaderBytes(anyString(), anyInt());
        verify(mediaAssetRepository, never()).updateStatusToReady(any(), any());
    }

    @Test
    void shouldRejectConfirmWhenCallerIsNotOwner() {
        UUID otherUserId = UUID.randomUUID();
        MediaAsset pending = MediaAsset.createPending(
                mediaId,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/webp",
                245_760L,
                VALID_SHA256,
                1600,
                1200,
                FIXED_NOW.minusSeconds(20));
        when(mediaAssetRepository.findById(mediaId)).thenReturn(Optional.of(pending));

        assertThatThrownBy(() -> service.confirmUpload(otherUserId, mediaId))
                .isInstanceOf(MediaAccessDeniedException.class);

        verify(mediaStoragePort, never()).headObject(anyString());
        verify(mediaAssetRepository, never()).updateStatusToReady(any(), any());
        verify(mediaDeletionOutboxRepository, never()).enqueue(any());
    }

    @Test
    void shouldRejectForgedContentTypeOnConfirmAndEnqueueObjectForDeletion() {
        MediaAsset pending = MediaAsset.createPending(
                mediaId,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/webp",
                245_760L,
                VALID_SHA256,
                1600,
                1200,
                FIXED_NOW.minusSeconds(20));
        byte[] svgPayload = "<svg xmlns=\"http://www.w3.org/2000/svg\"></svg>".getBytes(StandardCharsets.UTF_8);

        when(mediaAssetRepository.findById(mediaId)).thenReturn(Optional.of(pending));
        when(mediaStoragePort.headObject(pending.getObjectKey()))
                .thenReturn(Optional.of(new StoredObjectHead(245_760L, "image/webp")));
        when(mediaStoragePort.readHeaderBytes(pending.getObjectKey(), 12)).thenReturn(Optional.of(svgPayload));
        when(mediaAssetRepository.updateStatusToDeleted(mediaId)).thenReturn(true);

        assertThatThrownBy(() -> service.confirmUpload(ownerUserId, mediaId)).isInstanceOf(InvalidMediaException.class);

        verify(mediaAssetRepository).updateStatusToDeleted(mediaId);
        verify(mediaAssetRepository, never()).updateStatusToReady(any(), any());

        ArgumentCaptor<MediaDeletionOutboxEntry> entryCaptor = ArgumentCaptor.forClass(MediaDeletionOutboxEntry.class);
        verify(mediaDeletionOutboxRepository).enqueue(entryCaptor.capture());
        assertThat(entryCaptor.getValue().getObjectKey()).isEqualTo(pending.getObjectKey());
        assertThat(entryCaptor.getValue().getReason()).isEqualTo("INVALID_CONTENT");
        verify(mediaOutboxTriggerPort).triggerDrainAfterCommit();
    }

    @Test
    void shouldRejectConfirmWhenStoredObjectSizeDiffersFromDeclaredSize() {
        MediaAsset pending = MediaAsset.createPending(
                mediaId,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/webp",
                245_760L,
                VALID_SHA256,
                1600,
                1200,
                FIXED_NOW.minusSeconds(20));
        when(mediaAssetRepository.findById(mediaId)).thenReturn(Optional.of(pending));
        when(mediaStoragePort.headObject(pending.getObjectKey()))
                .thenReturn(Optional.of(new StoredObjectHead(245_761L, "image/webp")));
        when(mediaAssetRepository.updateStatusToDeleted(mediaId)).thenReturn(true);

        assertThatThrownBy(() -> service.confirmUpload(ownerUserId, mediaId)).isInstanceOf(InvalidMediaException.class);

        verify(mediaStoragePort, never()).readHeaderBytes(anyString(), anyInt());
        verify(mediaAssetRepository).updateStatusToDeleted(mediaId);
        verify(mediaAssetRepository, never()).updateStatusToReady(any(), any());
        verify(mediaDeletionOutboxRepository).enqueue(any(MediaDeletionOutboxEntry.class));
        verify(mediaOutboxTriggerPort).triggerDrainAfterCommit();
    }

    @Test
    void shouldRejectConfirmWhenUploadedObjectIsMissingFromStorage() {
        MediaAsset pending = MediaAsset.createPending(
                mediaId,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/webp",
                245_760L,
                VALID_SHA256,
                1600,
                1200,
                FIXED_NOW.minusSeconds(20));
        when(mediaAssetRepository.findById(mediaId)).thenReturn(Optional.of(pending));
        when(mediaStoragePort.headObject(pending.getObjectKey())).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.confirmUpload(ownerUserId, mediaId)).isInstanceOf(InvalidMediaException.class);

        verify(mediaAssetRepository, never()).updateStatusToReady(any(), any());
        verify(mediaAssetRepository, never()).updateStatusToDeleted(any());
        verify(mediaDeletionOutboxRepository, never()).enqueue(any());
    }

    @Test
    void shouldRunRemoteStorageChecksOutsideTransactionDuringConfirm() {
        AtomicBoolean inTransaction = new AtomicBoolean(false);
        AtomicBoolean headCalledInTransaction = new AtomicBoolean(false);
        AtomicBoolean readHeaderCalledInTransaction = new AtomicBoolean(false);
        AtomicBoolean updateReadyCalledInTransaction = new AtomicBoolean(false);
        TransactionOperations trackingTx = new TransactionOperations() {
            @Override
            public <T> T execute(TransactionCallback<T> action) {
                inTransaction.set(true);
                try {
                    return action.doInTransaction(mock(TransactionStatus.class));
                } finally {
                    inTransaction.set(false);
                }
            }

            @Override
            public void executeWithoutResult(Consumer<TransactionStatus> action) {
                inTransaction.set(true);
                try {
                    action.accept(mock(TransactionStatus.class));
                } finally {
                    inTransaction.set(false);
                }
            }
        };
        MediaUploadApplicationService txService = new MediaUploadApplicationService(
                mediaAssetRepository,
                mediaDeletionOutboxRepository,
                mediaStoragePort,
                mediaOutboxTriggerPort,
                MAX_TOTAL_BYTES,
                MAX_USER_BYTES,
                FIXED_CLOCK,
                trackingTx);
        MediaAsset pending = MediaAsset.createPending(
                mediaId,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/webp",
                245_760L,
                VALID_SHA256,
                1600,
                1200,
                FIXED_NOW.minusSeconds(20));

        when(mediaAssetRepository.findById(mediaId)).thenReturn(Optional.of(pending));
        when(mediaStoragePort.headObject(pending.getObjectKey())).thenAnswer(inv -> {
            headCalledInTransaction.set(inTransaction.get());
            return Optional.of(new StoredObjectHead(245_760L, "image/webp"));
        });
        when(mediaStoragePort.readHeaderBytes(pending.getObjectKey(), 12)).thenAnswer(inv -> {
            readHeaderCalledInTransaction.set(inTransaction.get());
            return Optional.of(VALID_WEBP_HEADER);
        });
        when(mediaAssetRepository.updateStatusToReady(mediaId, FIXED_NOW)).thenAnswer(inv -> {
            updateReadyCalledInTransaction.set(inTransaction.get());
            return true;
        });
        when(mediaStoragePort.presignGet(pending.getObjectKey(), CacheVisibility.PRIVATE))
                .thenReturn(signedGetUrl);

        ConfirmedMedia result = txService.confirmUpload(ownerUserId, mediaId);

        assertThat(result.asset().getStatus()).isEqualTo(MediaStatus.READY);
        assertThat(headCalledInTransaction).isFalse();
        assertThat(readHeaderCalledInTransaction).isFalse();
        assertThat(updateReadyCalledInTransaction).isTrue();
    }

    @Test
    void shouldCommitInvalidContentDeletionAndTriggerInsideTransactionBeforeThrowing() {
        AtomicBoolean inTransaction = new AtomicBoolean(false);
        AtomicBoolean deleteCalledInTransaction = new AtomicBoolean(false);
        AtomicBoolean enqueueCalledInTransaction = new AtomicBoolean(false);
        AtomicBoolean triggerCalledInTransaction = new AtomicBoolean(false);
        TransactionOperations trackingTx = new TransactionOperations() {
            @Override
            public <T> T execute(TransactionCallback<T> action) {
                inTransaction.set(true);
                try {
                    return action.doInTransaction(mock(TransactionStatus.class));
                } finally {
                    inTransaction.set(false);
                }
            }

            @Override
            public void executeWithoutResult(Consumer<TransactionStatus> action) {
                inTransaction.set(true);
                try {
                    action.accept(mock(TransactionStatus.class));
                } finally {
                    inTransaction.set(false);
                }
            }
        };
        MediaUploadApplicationService txService = new MediaUploadApplicationService(
                mediaAssetRepository,
                mediaDeletionOutboxRepository,
                mediaStoragePort,
                mediaOutboxTriggerPort,
                MAX_TOTAL_BYTES,
                MAX_USER_BYTES,
                FIXED_CLOCK,
                trackingTx);
        MediaAsset pending = MediaAsset.createPending(
                mediaId,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/webp",
                245_760L,
                VALID_SHA256,
                1600,
                1200,
                FIXED_NOW.minusSeconds(20));
        byte[] svgPayload = "<svg xmlns=\"http://www.w3.org/2000/svg\"></svg>".getBytes(StandardCharsets.UTF_8);

        when(mediaAssetRepository.findById(mediaId)).thenReturn(Optional.of(pending));
        when(mediaStoragePort.headObject(pending.getObjectKey()))
                .thenReturn(Optional.of(new StoredObjectHead(245_760L, "image/webp")));
        when(mediaStoragePort.readHeaderBytes(pending.getObjectKey(), 12)).thenReturn(Optional.of(svgPayload));
        when(mediaAssetRepository.updateStatusToDeleted(mediaId)).thenAnswer(inv -> {
            deleteCalledInTransaction.set(inTransaction.get());
            return true;
        });
        doAnswer(inv -> {
                    enqueueCalledInTransaction.set(inTransaction.get());
                    return null;
                })
                .when(mediaDeletionOutboxRepository)
                .enqueue(any(MediaDeletionOutboxEntry.class));
        doAnswer(inv -> {
                    triggerCalledInTransaction.set(inTransaction.get());
                    return null;
                })
                .when(mediaOutboxTriggerPort)
                .triggerDrainAfterCommit();

        assertThatThrownBy(() -> txService.confirmUpload(ownerUserId, mediaId))
                .isInstanceOf(InvalidMediaException.class);

        assertThat(inTransaction).isFalse();
        assertThat(deleteCalledInTransaction).isTrue();
        assertThat(enqueueCalledInTransaction).isTrue();
        assertThat(triggerCalledInTransaction).isTrue();
    }
}
