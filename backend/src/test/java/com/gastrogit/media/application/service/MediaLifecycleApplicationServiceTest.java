package com.gastrogit.media.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.media.application.port.out.CommitMediaRefRepository;
import com.gastrogit.media.application.port.out.MediaAssetRepository;
import com.gastrogit.media.application.port.out.MediaDeletionOutboxRepository;
import com.gastrogit.media.application.port.out.MediaOutboxTriggerPort;
import com.gastrogit.media.application.port.out.MediaStoragePort;
import com.gastrogit.media.domain.exception.InvalidMediaException;
import com.gastrogit.media.domain.exception.MediaAccessDeniedException;
import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.ExportedMediaAsset;
import com.gastrogit.media.domain.model.MediaAsset;
import com.gastrogit.media.domain.model.MediaDeletionOutboxEntry;
import com.gastrogit.media.domain.model.MediaPurpose;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.media.domain.model.ValidatedMediaMetadata;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;

class MediaLifecycleApplicationServiceTest {

    private static final Instant FIXED_NOW = Instant.parse("2026-12-26T18:30:00Z");
    private static final Clock FIXED_CLOCK = Clock.fixed(FIXED_NOW, ZoneOffset.UTC);
    private static final String SHA_1 = "1111111111111111111111111111111111111111111111111111111111111111";
    private static final String SHA_2 = "2222222222222222222222222222222222222222222222222222222222222222";

    private final MediaAssetRepository mediaAssetRepository = mock(MediaAssetRepository.class);
    private final CommitMediaRefRepository commitMediaRefRepository = mock(CommitMediaRefRepository.class);
    private final MediaDeletionOutboxRepository mediaDeletionOutboxRepository =
            mock(MediaDeletionOutboxRepository.class);
    private final MediaStoragePort mediaStoragePort = mock(MediaStoragePort.class);
    private final MediaOutboxTriggerPort mediaOutboxTriggerPort = mock(MediaOutboxTriggerPort.class);

    private final MediaLifecycleApplicationService service = new MediaLifecycleApplicationService(
            mediaAssetRepository,
            commitMediaRefRepository,
            mediaDeletionOutboxRepository,
            mediaStoragePort,
            mediaOutboxTriggerPort,
            FIXED_CLOCK);

    private UUID ownerUserId;
    private UUID otherUserId;
    private UUID mediaId1;
    private UUID mediaId2;

    @BeforeEach
    void setUp() {
        ownerUserId = UUID.randomUUID();
        otherUserId = UUID.randomUUID();
        mediaId1 = UUID.randomUUID();
        mediaId2 = UUID.randomUUID();
        when(mediaStoragePort.isEnabled()).thenReturn(true);
    }

    @Test
    void shouldValidateOwnedRecipePhotosAndReturnAuthoritativeMetadata() {
        MediaAsset readyPhoto = MediaAsset.createPending(
                        mediaId1,
                        ownerUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        200_000L,
                        SHA_1,
                        1600,
                        1200,
                        FIXED_NOW.minusSeconds(60))
                .markReady(FIXED_NOW.minusSeconds(30));
        when(mediaAssetRepository.findAllByIds(Set.of(mediaId1))).thenReturn(List.of(readyPhoto));

        Map<UUID, ValidatedMediaMetadata> result =
                service.validateRecipeMediaRefs(ownerUserId, Set.of(mediaId1), Set.of());

        assertThat(result).containsOnlyKeys(mediaId1);
        ValidatedMediaMetadata meta = result.get(mediaId1);
        assertThat(meta.getMediaId()).isEqualTo(mediaId1);
        assertThat(meta.getSha256()).isEqualTo(SHA_1);
        assertThat(meta.getWidth()).isEqualTo(1600);
        assertThat(meta.getHeight()).isEqualTo(1200);
    }

    @Test
    void shouldAllowInheritedParentCommitMediaOwnedByAnotherUser() {
        MediaAsset inheritedPhoto = MediaAsset.createPending(
                        mediaId1,
                        otherUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/jpeg",
                        150_000L,
                        SHA_1,
                        1200,
                        900,
                        FIXED_NOW.minusSeconds(600))
                .markReady(FIXED_NOW.minusSeconds(500));
        when(mediaAssetRepository.findAllByIds(Set.of(mediaId1))).thenReturn(List.of(inheritedPhoto));

        Map<UUID, ValidatedMediaMetadata> result =
                service.validateRecipeMediaRefs(ownerUserId, Set.of(mediaId1), Set.of(mediaId1));

        assertThat(result).containsOnlyKeys(mediaId1);
        assertThat(result.get(mediaId1).getSha256()).isEqualTo(SHA_1);
    }

    @Test
    void shouldRejectUnownedMediaNotInParentCommit() {
        MediaAsset otherUsersPhoto = MediaAsset.createPending(
                        mediaId1,
                        otherUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        150_000L,
                        SHA_1,
                        1200,
                        900,
                        FIXED_NOW.minusSeconds(600))
                .markReady(FIXED_NOW.minusSeconds(500));
        when(mediaAssetRepository.findAllByIds(Set.of(mediaId1))).thenReturn(List.of(otherUsersPhoto));

        assertThatThrownBy(() -> service.validateRecipeMediaRefs(ownerUserId, Set.of(mediaId1), Set.of()))
                .isInstanceOf(MediaAccessDeniedException.class);
    }

    @Test
    void shouldRejectUnownedAvatarOrPendingAssetWithAccessDeniedWithoutLeakingStatusOrPurpose() {
        MediaAsset otherUsersPendingAvatar = MediaAsset.createPending(
                mediaId1,
                otherUserId,
                MediaPurpose.AVATAR,
                "image/webp",
                80_000L,
                SHA_1,
                512,
                512,
                FIXED_NOW.minusSeconds(120));
        when(mediaAssetRepository.findAllByIds(Set.of(mediaId1))).thenReturn(List.of(otherUsersPendingAvatar));

        assertThatThrownBy(() -> service.validateRecipeMediaRefs(ownerUserId, Set.of(mediaId1), Set.of()))
                .isInstanceOf(MediaAccessDeniedException.class);
    }

    @Test
    void shouldRejectAvatarPurposeUsedAsRecipePhoto() {
        MediaAsset avatarAsset = MediaAsset.createPending(
                        mediaId1,
                        ownerUserId,
                        MediaPurpose.AVATAR,
                        "image/webp",
                        80_000L,
                        SHA_1,
                        512,
                        512,
                        FIXED_NOW.minusSeconds(120))
                .markReady(FIXED_NOW.minusSeconds(60));
        when(mediaAssetRepository.findAllByIds(Set.of(mediaId1))).thenReturn(List.of(avatarAsset));

        assertThatThrownBy(() -> service.validateRecipeMediaRefs(ownerUserId, Set.of(mediaId1), Set.of()))
                .isInstanceOf(InvalidMediaException.class);
    }

    @Test
    void shouldValidateOwnedReadyAvatar() {
        MediaAsset avatarAsset = MediaAsset.createPending(
                        mediaId1,
                        ownerUserId,
                        MediaPurpose.AVATAR,
                        "image/webp",
                        80_000L,
                        SHA_1,
                        512,
                        512,
                        FIXED_NOW.minusSeconds(120))
                .markReady(FIXED_NOW.minusSeconds(60));
        when(mediaAssetRepository.findById(mediaId1)).thenReturn(Optional.of(avatarAsset));

        MediaAsset result = service.validateOwnedReadyAvatar(ownerUserId, mediaId1);

        assertThat(result).isEqualTo(avatarAsset);
    }

    @Test
    void shouldOmitDeletedAndMissingMediaFromResolvedUrls() {
        UUID missingId = UUID.randomUUID();
        MediaAsset readyAsset = MediaAsset.createPending(
                        mediaId1,
                        ownerUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        200_000L,
                        SHA_1,
                        1600,
                        1200,
                        FIXED_NOW.minusSeconds(120))
                .markReady(FIXED_NOW.minusSeconds(60));
        MediaAsset deletedAsset = MediaAsset.createPending(
                        mediaId2,
                        ownerUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        150_000L,
                        SHA_2,
                        1200,
                        900,
                        FIXED_NOW.minusSeconds(120))
                .markReady(FIXED_NOW.minusSeconds(60))
                .markDeleted();
        SignedMediaUrl expectedUrl =
                new SignedMediaUrl("https://r2.example.com/1", FIXED_NOW.plus(Duration.ofHours(2)));
        Set<UUID> requestedIds = Set.of(mediaId1, mediaId2, missingId);

        when(mediaAssetRepository.findAllByIds(requestedIds)).thenReturn(List.of(readyAsset, deletedAsset));
        when(mediaStoragePort.presignGet(readyAsset.getObjectKey(), CacheVisibility.PUBLIC))
                .thenReturn(expectedUrl);

        Map<UUID, SignedMediaUrl> result = service.resolveReadableUrls(requestedIds, CacheVisibility.PUBLIC);

        assertThat(result).containsOnlyKeys(mediaId1);
        assertThat(result.get(mediaId1)).isEqualTo(expectedUrl);
        verify(mediaStoragePort, never()).presignGet(eq(deletedAsset.getObjectKey()), any());
    }

    @Test
    void shouldReturnEmptyMapWhenResolvingUrlsWithStorageDisabled() {
        when(mediaStoragePort.isEnabled()).thenReturn(false);

        Map<UUID, SignedMediaUrl> result = service.resolveReadableUrls(Set.of(mediaId1), CacheVisibility.PUBLIC);

        assertThat(result).isEmpty();
        verify(mediaAssetRepository, never()).findAllByIds(any());
    }

    @Test
    void shouldMarkDeletedEnqueueOutboxAndTriggerDrain() {
        MediaAsset avatar = MediaAsset.createPending(
                        mediaId1,
                        ownerUserId,
                        MediaPurpose.AVATAR,
                        "image/webp",
                        80_000L,
                        SHA_1,
                        512,
                        512,
                        FIXED_NOW.minusSeconds(600))
                .markReady(FIXED_NOW.minusSeconds(500));
        when(mediaAssetRepository.findById(mediaId1)).thenReturn(Optional.of(avatar));
        when(mediaAssetRepository.updateStatusToDeleted(mediaId1)).thenReturn(true);

        service.markDeletedAndEnqueue(mediaId1, "AVATAR_REPLACED");

        verify(mediaAssetRepository).updateStatusToDeleted(mediaId1);
        ArgumentCaptor<MediaDeletionOutboxEntry> captor = ArgumentCaptor.forClass(MediaDeletionOutboxEntry.class);
        verify(mediaDeletionOutboxRepository).enqueue(captor.capture());
        assertThat(captor.getValue().getObjectKey()).isEqualTo(avatar.getObjectKey());
        assertThat(captor.getValue().getReason()).isEqualTo("AVATAR_REPLACED");
        verify(mediaOutboxTriggerPort).triggerDrainAfterCommit();
    }

    @Test
    void shouldEnqueueAllUserActiveMediaKeysForDeletion() {
        MediaAsset asset1 = MediaAsset.createPending(
                        mediaId1,
                        ownerUserId,
                        MediaPurpose.AVATAR,
                        "image/webp",
                        80_000L,
                        SHA_1,
                        512,
                        512,
                        FIXED_NOW.minusSeconds(600))
                .markReady(FIXED_NOW.minusSeconds(500));
        MediaAsset asset2 = MediaAsset.createPending(
                mediaId2,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/png",
                300_000L,
                SHA_2,
                1024,
                768,
                FIXED_NOW.minusSeconds(200));
        when(mediaAssetRepository.findAllActiveByOwnerUserId(ownerUserId)).thenReturn(List.of(asset1, asset2));

        service.enqueueAllUserMediaForDeletion(ownerUserId);

        @SuppressWarnings("unchecked")
        ArgumentCaptor<List<MediaDeletionOutboxEntry>> captor = ArgumentCaptor.forClass(List.class);
        verify(mediaDeletionOutboxRepository).enqueueAll(captor.capture());
        assertThat(captor.getValue())
                .extracting(MediaDeletionOutboxEntry::getObjectKey)
                .containsExactlyInAnyOrder(asset1.getObjectKey(), asset2.getObjectKey());
        verify(commitMediaRefRepository).deleteAllByOwnerMedia(ownerUserId);
        verify(mediaOutboxTriggerPort).triggerDrainAfterCommit();
    }

    @Test
    void shouldExportUserMediaWithSignedUrlsForReadyAssets() {
        MediaAsset readyAsset = MediaAsset.createPending(
                        mediaId1,
                        ownerUserId,
                        MediaPurpose.AVATAR,
                        "image/webp",
                        80_000L,
                        SHA_1,
                        512,
                        512,
                        FIXED_NOW.minusSeconds(600))
                .markReady(FIXED_NOW.minusSeconds(500));
        MediaAsset pendingAsset = MediaAsset.createPending(
                mediaId2,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/jpeg",
                200_000L,
                SHA_2,
                1200,
                900,
                FIXED_NOW.minusSeconds(100));
        SignedMediaUrl url = new SignedMediaUrl("https://r2.example.com/avatar", FIXED_NOW.plus(Duration.ofHours(2)));

        when(mediaAssetRepository.findAllActiveByOwnerUserId(ownerUserId))
                .thenReturn(List.of(readyAsset, pendingAsset));
        when(mediaStoragePort.presignGet(readyAsset.getObjectKey(), CacheVisibility.PRIVATE))
                .thenReturn(url);

        List<ExportedMediaAsset> exported = service.exportUserMedia(ownerUserId);

        assertThat(exported).hasSize(2);
        assertThat(exported.get(0).getId()).isEqualTo(mediaId1);
        assertThat(exported.get(0).getDownloadUrl()).isEqualTo(url.getUrl());
        assertThat(exported.get(0).getDownloadUrlExpiresAt()).isEqualTo(url.getExpiresAt());
        assertThat(exported.get(1).getId()).isEqualTo(mediaId2);
        assertThat(exported.get(1).getDownloadUrl()).isNull();
        assertThat(exported.get(1).getDownloadUrlExpiresAt()).isNull();
    }

    @Test
    void shouldTriggerDrainAfterTakedownMedia() {
        MediaAsset photo = MediaAsset.createPending(
                        mediaId1,
                        ownerUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        180_000L,
                        SHA_1,
                        1200,
                        900,
                        FIXED_NOW.minusSeconds(600))
                .markReady(FIXED_NOW.minusSeconds(500));
        when(mediaAssetRepository.findById(mediaId1)).thenReturn(Optional.of(photo));
        when(mediaAssetRepository.updateStatusToDeleted(mediaId1)).thenReturn(true);

        service.takedownMedia(mediaId1, "POLICY_VIOLATION");

        verify(mediaAssetRepository).updateStatusToDeleted(mediaId1);
        verify(mediaDeletionOutboxRepository).enqueue(any(MediaDeletionOutboxEntry.class));
        verify(mediaOutboxTriggerPort).triggerDrainAfterCommit();
    }

    @Test
    void shouldSweepExpiredPendingUploadsAndEnqueueObjectKeys() {
        Instant cutoff = FIXED_NOW.minus(Duration.ofHours(1));
        MediaAsset expired = MediaAsset.createPending(
                mediaId1,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/webp",
                200_000L,
                SHA_1,
                1600,
                1200,
                cutoff.minusSeconds(30));
        when(mediaAssetRepository.findExpiredPending(cutoff)).thenReturn(List.of(expired));
        when(mediaAssetRepository.deletePendingById(mediaId1)).thenReturn(true);

        int swept = service.sweepExpiredPendingUploads(cutoff);

        assertThat(swept).isEqualTo(1);
        @SuppressWarnings("unchecked")
        ArgumentCaptor<List<MediaDeletionOutboxEntry>> captor = ArgumentCaptor.forClass(List.class);
        verify(mediaDeletionOutboxRepository).enqueueAll(captor.capture());
        assertThat(captor.getValue()).hasSize(1);
        assertThat(captor.getValue().get(0).getObjectKey()).isEqualTo(expired.getObjectKey());
        assertThat(captor.getValue().get(0).getReason()).isEqualTo("EXPIRED_PENDING");
        verify(mediaAssetRepository).deletePendingById(mediaId1);
    }

    @Test
    void shouldSkipOutboxEnqueueWhenExpiredPendingAssetNoLongerPending() {
        Instant cutoff = FIXED_NOW.minus(Duration.ofHours(1));
        MediaAsset confirmedConcurrently = MediaAsset.createPending(
                mediaId1,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/webp",
                200_000L,
                SHA_1,
                1600,
                1200,
                cutoff.minusSeconds(30));
        MediaAsset stillPending = MediaAsset.createPending(
                mediaId2,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/png",
                150_000L,
                SHA_2,
                1200,
                900,
                cutoff.minusSeconds(60));
        when(mediaAssetRepository.findExpiredPending(cutoff)).thenReturn(List.of(confirmedConcurrently, stillPending));
        when(mediaAssetRepository.deletePendingById(mediaId1)).thenReturn(false);
        when(mediaAssetRepository.deletePendingById(mediaId2)).thenReturn(true);

        int swept = service.sweepExpiredPendingUploads(cutoff);

        assertThat(swept).isEqualTo(1);
        verify(mediaAssetRepository).deletePendingById(mediaId1);
        verify(mediaAssetRepository).deletePendingById(mediaId2);
        @SuppressWarnings("unchecked")
        ArgumentCaptor<List<MediaDeletionOutboxEntry>> captor = ArgumentCaptor.forClass(List.class);
        verify(mediaDeletionOutboxRepository).enqueueAll(captor.capture());
        assertThat(captor.getValue())
                .extracting(MediaDeletionOutboxEntry::getObjectKey)
                .containsExactly(stillPending.getObjectKey());
    }

    @Test
    void shouldNotEnqueueOutboxWhenAllExpiredPendingAssetsWereAlreadyConfirmed() {
        Instant cutoff = FIXED_NOW.minus(Duration.ofHours(1));
        MediaAsset confirmedConcurrently = MediaAsset.createPending(
                mediaId1,
                ownerUserId,
                MediaPurpose.RECIPE_PHOTO,
                "image/webp",
                200_000L,
                SHA_1,
                1600,
                1200,
                cutoff.minusSeconds(30));
        when(mediaAssetRepository.findExpiredPending(cutoff)).thenReturn(List.of(confirmedConcurrently));
        when(mediaAssetRepository.deletePendingById(mediaId1)).thenReturn(false);

        int swept = service.sweepExpiredPendingUploads(cutoff);

        assertThat(swept).isZero();
        verify(mediaDeletionOutboxRepository, never()).enqueueAll(any());
    }

    @Test
    void shouldSweepUnreferencedRecipePhotosOlderThanGraceWindow() {
        Instant confirmedBefore = FIXED_NOW.minus(Duration.ofHours(24));
        MediaAsset unreferenced = MediaAsset.createPending(
                        mediaId1,
                        ownerUserId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        200_000L,
                        SHA_1,
                        1600,
                        1200,
                        confirmedBefore.minusSeconds(3600))
                .markReady(confirmedBefore.minusSeconds(60));
        when(mediaAssetRepository.findUnreferencedReadyRecipePhotos(confirmedBefore))
                .thenReturn(List.of(unreferenced));
        when(mediaAssetRepository.updateStatusToDeleted(mediaId1)).thenReturn(true);

        int swept = service.sweepUnreferencedRecipePhotos(confirmedBefore);

        assertThat(swept).isEqualTo(1);
        verify(mediaAssetRepository).updateStatusToDeleted(mediaId1);
        @SuppressWarnings("unchecked")
        ArgumentCaptor<List<MediaDeletionOutboxEntry>> captor = ArgumentCaptor.forClass(List.class);
        verify(mediaDeletionOutboxRepository).enqueueAll(captor.capture());
        assertThat(captor.getValue()).hasSize(1);
        assertThat(captor.getValue().get(0).getObjectKey()).isEqualTo(unreferenced.getObjectKey());
        assertThat(captor.getValue().get(0).getReason()).isEqualTo("UNREFERENCED_GC");
    }

    @Test
    void shouldDrainDeletionOutboxAndRecordBackoffOnTransientStorageError() {
        MediaDeletionOutboxEntry successEntry = MediaDeletionOutboxEntry.builder()
                .id(UUID.randomUUID())
                .objectKey("avatars/" + ownerUserId + "/" + mediaId1 + ".webp")
                .reason("AVATAR_REPLACED")
                .attempts(0)
                .nextAttemptAt(FIXED_NOW.minusSeconds(10))
                .createdAt(FIXED_NOW.minusSeconds(60))
                .build();
        MediaDeletionOutboxEntry failingEntry = MediaDeletionOutboxEntry.builder()
                .id(UUID.randomUUID())
                .objectKey("recipes/" + ownerUserId + "/" + mediaId2 + ".webp")
                .reason("UNREFERENCED_GC")
                .attempts(2)
                .nextAttemptAt(FIXED_NOW.minusSeconds(10))
                .createdAt(FIXED_NOW.minusSeconds(600))
                .build();
        when(mediaDeletionOutboxRepository.findDue(FIXED_NOW, 10)).thenReturn(List.of(successEntry, failingEntry));
        doThrow(new RuntimeException("R2 503 temporary outage"))
                .when(mediaStoragePort)
                .deleteObject(failingEntry.getObjectKey());

        int deletedCount = service.drainDeletionOutbox(10);

        assertThat(deletedCount).isEqualTo(1);
        verify(mediaStoragePort).deleteObject(successEntry.getObjectKey());
        verify(mediaDeletionOutboxRepository).deleteById(successEntry.getId());
        verify(mediaDeletionOutboxRepository, never()).deleteById(failingEntry.getId());

        // attempts becomes 3 -> backoff = min(6h, 60s * 2^(3-1)) = 240s
        verify(mediaDeletionOutboxRepository)
                .recordFailure(
                        eq(failingEntry.getId()), eq(3), eq(FIXED_NOW.plusSeconds(240)), eq("R2 503 temporary outage"));
    }

    @Test
    void shouldReturnZeroWhenDrainingOutboxWithStorageDisabled() {
        when(mediaStoragePort.isEnabled()).thenReturn(false);

        int deletedCount = service.drainDeletionOutbox(20);

        assertThat(deletedCount).isZero();
        verify(mediaDeletionOutboxRepository, never()).findDue(any(), anyInt());
        verify(mediaStoragePort, never()).deleteObject(anyString());
    }
}
