package com.gastrogit.media.application.service;

import com.gastrogit.media.application.port.in.ConfirmMediaUploadPort;
import com.gastrogit.media.application.port.in.RequestMediaUploadPort;
import com.gastrogit.media.application.port.out.MediaAssetRepository;
import com.gastrogit.media.application.port.out.MediaDeletionOutboxRepository;
import com.gastrogit.media.application.port.out.MediaOutboxTriggerPort;
import com.gastrogit.media.application.port.out.MediaStoragePort;
import com.gastrogit.media.application.port.out.MediaStoragePort.PresignedPut;
import com.gastrogit.media.application.port.out.MediaStoragePort.StoredObjectHead;
import com.gastrogit.media.domain.exception.InvalidMediaException;
import com.gastrogit.media.domain.exception.MediaAccessDeniedException;
import com.gastrogit.media.domain.exception.MediaNotFoundException;
import com.gastrogit.media.domain.exception.MediaQuotaExceededException;
import com.gastrogit.media.domain.exception.MediaQuotaExceededException.Scope;
import com.gastrogit.media.domain.exception.MediaUnavailableException;
import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.ImageMagicBytesValidator;
import com.gastrogit.media.domain.model.MediaAsset;
import com.gastrogit.media.domain.model.MediaDeletionOutboxEntry;
import com.gastrogit.media.domain.model.MediaStatus;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.media.domain.model.UploadGrant;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionOperations;
import org.springframework.transaction.support.TransactionTemplate;

@Service
public class MediaUploadApplicationService implements RequestMediaUploadPort, ConfirmMediaUploadPort {

    public static final long DEFAULT_MAX_TOTAL_BYTES = 8_589_934_592L;
    public static final long DEFAULT_MAX_USER_BYTES = 52_428_800L;
    public static final Duration UPLOAD_URL_TTL = Duration.ofMinutes(5);

    private static final String INVALID_CONTENT_REASON = "INVALID_CONTENT";

    private final MediaAssetRepository mediaAssetRepository;
    private final MediaDeletionOutboxRepository mediaDeletionOutboxRepository;
    private final MediaStoragePort mediaStoragePort;
    private final MediaOutboxTriggerPort mediaOutboxTriggerPort;
    private final long maxTotalBytes;
    private final long maxUserBytes;
    private final Clock clock;
    private final TransactionOperations transactionOperations;

    @Autowired
    public MediaUploadApplicationService(
            MediaAssetRepository mediaAssetRepository,
            MediaDeletionOutboxRepository mediaDeletionOutboxRepository,
            MediaStoragePort mediaStoragePort,
            MediaOutboxTriggerPort mediaOutboxTriggerPort,
            @Value("${gastrogit.media.max-total-bytes:8589934592}") long maxTotalBytes,
            @Value("${gastrogit.media.max-user-bytes:52428800}") long maxUserBytes,
            PlatformTransactionManager transactionManager) {
        this(
                mediaAssetRepository,
                mediaDeletionOutboxRepository,
                mediaStoragePort,
                mediaOutboxTriggerPort,
                maxTotalBytes,
                maxUserBytes,
                Clock.systemUTC(),
                new TransactionTemplate(transactionManager));
    }

    public MediaUploadApplicationService(
            MediaAssetRepository mediaAssetRepository,
            MediaDeletionOutboxRepository mediaDeletionOutboxRepository,
            MediaStoragePort mediaStoragePort,
            MediaOutboxTriggerPort mediaOutboxTriggerPort,
            long maxTotalBytes,
            long maxUserBytes,
            Clock clock) {
        this(
                mediaAssetRepository,
                mediaDeletionOutboxRepository,
                mediaStoragePort,
                mediaOutboxTriggerPort,
                maxTotalBytes,
                maxUserBytes,
                clock,
                TransactionOperations.withoutTransaction());
    }

    public MediaUploadApplicationService(
            MediaAssetRepository mediaAssetRepository,
            MediaDeletionOutboxRepository mediaDeletionOutboxRepository,
            MediaStoragePort mediaStoragePort,
            MediaOutboxTriggerPort mediaOutboxTriggerPort,
            long maxTotalBytes,
            long maxUserBytes,
            Clock clock,
            TransactionOperations transactionOperations) {
        this.mediaAssetRepository = mediaAssetRepository;
        this.mediaDeletionOutboxRepository = mediaDeletionOutboxRepository;
        this.mediaStoragePort = mediaStoragePort;
        this.mediaOutboxTriggerPort = mediaOutboxTriggerPort;
        this.maxTotalBytes = maxTotalBytes;
        this.maxUserBytes = maxUserBytes;
        this.clock = clock;
        this.transactionOperations = transactionOperations;
    }

    @Override
    @Transactional
    public UploadGrant requestUpload(RequestUploadCommand command) {
        if (!mediaStoragePort.isEnabled()) {
            throw new MediaUnavailableException("Media storage is disabled");
        }
        if (command == null) {
            throw new InvalidMediaException("Upload command must not be null");
        }

        Instant now = Instant.now(clock);
        MediaAsset pending = MediaAsset.createPending(
                UUID.randomUUID(),
                command.ownerUserId(),
                command.purpose(),
                command.contentType(),
                command.sizeBytes(),
                command.sha256(),
                command.width(),
                command.height(),
                now);

        Optional<MediaAsset> existing = mediaAssetRepository.findReadyByOwnerPurposeAndSha256(
                command.ownerUserId(), command.purpose(), command.sha256());
        if (existing.isPresent()) {
            MediaAsset asset = existing.get();
            SignedMediaUrl signedUrl = mediaStoragePort.presignGet(asset.getObjectKey(), CacheVisibility.PRIVATE);
            return UploadGrant.builder()
                    .mediaId(asset.getId())
                    .status(MediaStatus.READY)
                    .alreadyExists(true)
                    .url(signedUrl.getUrl())
                    .expiresAt(signedUrl.getExpiresAt())
                    .build();
        }

        mediaAssetRepository.lockQuotaForUpdate();

        long totalActiveBytes = mediaAssetRepository.sumActiveBytesTotal();
        if (totalActiveBytes > maxTotalBytes - pending.getSizeBytes()) {
            throw new MediaQuotaExceededException(Scope.GLOBAL, "Global media storage quota exceeded");
        }

        long userActiveBytes = mediaAssetRepository.sumActiveBytesByOwnerUserId(command.ownerUserId());
        if (userActiveBytes > maxUserBytes - pending.getSizeBytes()) {
            throw new MediaQuotaExceededException(Scope.USER, "User media storage quota exceeded");
        }

        MediaAsset saved = mediaAssetRepository.save(pending);
        PresignedPut presignedPut = mediaStoragePort.presignPut(
                saved.getObjectKey(), saved.getContentType(), saved.getSizeBytes(), UPLOAD_URL_TTL);

        return UploadGrant.builder()
                .mediaId(saved.getId())
                .status(MediaStatus.PENDING)
                .alreadyExists(false)
                .uploadUrl(presignedPut.url())
                .requiredHeaders(presignedPut.requiredHeaders())
                .expiresAt(presignedPut.expiresAt())
                .build();
    }

    @Override
    public ConfirmedMedia confirmUpload(UUID ownerUserId, UUID mediaId) {
        if (!mediaStoragePort.isEnabled()) {
            throw new MediaUnavailableException("Media storage is disabled");
        }
        if (ownerUserId == null || mediaId == null) {
            throw new InvalidMediaException("ownerUserId and mediaId must not be null");
        }

        MediaAsset asset = mediaAssetRepository
                .findById(mediaId)
                .orElseThrow(() -> new MediaNotFoundException("Media asset not found: " + mediaId));

        if (!asset.isOwnedBy(ownerUserId)) {
            throw new MediaAccessDeniedException("Access denied to media asset: " + mediaId);
        }
        if (asset.isDeleted()) {
            throw new MediaNotFoundException("Media asset not found: " + mediaId);
        }
        if (asset.isReady()) {
            SignedMediaUrl signedUrl = mediaStoragePort.presignGet(asset.getObjectKey(), CacheVisibility.PRIVATE);
            return new ConfirmedMedia(asset, signedUrl);
        }

        StoredObjectHead head = mediaStoragePort
                .headObject(asset.getObjectKey())
                .orElseThrow(() -> new InvalidMediaException("Uploaded object not found in storage"));

        if (head.contentLength() != asset.getSizeBytes()) {
            rejectAndEnqueueDeletion(
                    asset,
                    "Uploaded object size mismatch: expected " + asset.getSizeBytes() + " bytes, got "
                            + head.contentLength());
        }

        byte[] header = mediaStoragePort
                .readHeaderBytes(asset.getObjectKey(), ImageMagicBytesValidator.HEADER_BYTES_REQUIRED)
                .orElse(null);
        if (!ImageMagicBytesValidator.matches(asset.getContentType(), header)) {
            rejectAndEnqueueDeletion(
                    asset, "Uploaded object content does not match declared content type: " + asset.getContentType());
        }

        Instant now = Instant.now(clock);
        MediaAsset readyAsset = transactionOperations.execute(status -> {
            if (mediaAssetRepository.updateStatusToReady(asset.getId(), now)) {
                return asset.markReady(now);
            }
            MediaAsset reloaded = mediaAssetRepository
                    .findById(asset.getId())
                    .orElseThrow(() -> new MediaNotFoundException("Media asset not found: " + mediaId));
            if (!reloaded.isReady()) {
                throw new MediaNotFoundException("Media asset not found: " + mediaId);
            }
            return reloaded;
        });
        if (readyAsset == null) {
            throw new MediaNotFoundException("Media asset not found: " + mediaId);
        }

        SignedMediaUrl signedUrl = mediaStoragePort.presignGet(readyAsset.getObjectKey(), CacheVisibility.PRIVATE);
        return new ConfirmedMedia(readyAsset, signedUrl);
    }

    private void rejectAndEnqueueDeletion(MediaAsset asset, String message) {
        transactionOperations.executeWithoutResult(status -> {
            if (mediaAssetRepository.updateStatusToDeleted(asset.getId())) {
                Instant now = Instant.now(clock);
                MediaDeletionOutboxEntry entry = MediaDeletionOutboxEntry.builder()
                        .id(UUID.randomUUID())
                        .objectKey(asset.getObjectKey())
                        .reason(INVALID_CONTENT_REASON)
                        .attempts(0)
                        .nextAttemptAt(now)
                        .createdAt(now)
                        .build();
                mediaDeletionOutboxRepository.enqueue(entry);
                mediaOutboxTriggerPort.triggerDrainAfterCommit();
            }
        });
        throw new InvalidMediaException(message);
    }
}
