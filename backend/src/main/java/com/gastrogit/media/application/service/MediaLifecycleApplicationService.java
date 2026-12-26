package com.gastrogit.media.application.service;

import com.gastrogit.media.application.port.in.ManageMediaLifecyclePort;
import com.gastrogit.media.application.port.in.ResolveMediaUrlPort;
import com.gastrogit.media.application.port.out.CommitMediaRefRepository;
import com.gastrogit.media.application.port.out.MediaAssetRepository;
import com.gastrogit.media.application.port.out.MediaDeletionOutboxRepository;
import com.gastrogit.media.application.port.out.MediaOutboxTriggerPort;
import com.gastrogit.media.application.port.out.MediaStoragePort;
import com.gastrogit.media.domain.exception.InvalidMediaException;
import com.gastrogit.media.domain.exception.MediaAccessDeniedException;
import com.gastrogit.media.domain.exception.MediaNotFoundException;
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
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class MediaLifecycleApplicationService implements ResolveMediaUrlPort, ManageMediaLifecyclePort {

    public static final int OUTBOX_DEAD_LETTER_WARNING_ATTEMPTS = 10;

    private static final Logger log = LoggerFactory.getLogger(MediaLifecycleApplicationService.class);
    private static final long INITIAL_BACKOFF_SECONDS = 60L;
    private static final Duration MAX_BACKOFF = Duration.ofHours(6);
    private static final int MAX_ERROR_LENGTH = 500;
    private static final int MAX_REASON_LENGTH = 32;

    private static final String EXPIRED_PENDING_REASON = "EXPIRED_PENDING";
    private static final String UNREFERENCED_GC_REASON = "UNREFERENCED_GC";
    private static final String ACCOUNT_DELETED_REASON = "ACCOUNT_DELETED";
    private static final String DEFAULT_TAKEDOWN_REASON = "MODERATION_TAKEDOWN";

    private final MediaAssetRepository mediaAssetRepository;
    private final CommitMediaRefRepository commitMediaRefRepository;
    private final MediaDeletionOutboxRepository mediaDeletionOutboxRepository;
    private final MediaStoragePort mediaStoragePort;
    private final MediaOutboxTriggerPort mediaOutboxTriggerPort;
    private final Clock clock;

    @Autowired
    public MediaLifecycleApplicationService(
            MediaAssetRepository mediaAssetRepository,
            CommitMediaRefRepository commitMediaRefRepository,
            MediaDeletionOutboxRepository mediaDeletionOutboxRepository,
            MediaStoragePort mediaStoragePort,
            MediaOutboxTriggerPort mediaOutboxTriggerPort) {
        this(
                mediaAssetRepository,
                commitMediaRefRepository,
                mediaDeletionOutboxRepository,
                mediaStoragePort,
                mediaOutboxTriggerPort,
                Clock.systemUTC());
    }

    public MediaLifecycleApplicationService(
            MediaAssetRepository mediaAssetRepository,
            CommitMediaRefRepository commitMediaRefRepository,
            MediaDeletionOutboxRepository mediaDeletionOutboxRepository,
            MediaStoragePort mediaStoragePort,
            MediaOutboxTriggerPort mediaOutboxTriggerPort,
            Clock clock) {
        this.mediaAssetRepository = mediaAssetRepository;
        this.commitMediaRefRepository = commitMediaRefRepository;
        this.mediaDeletionOutboxRepository = mediaDeletionOutboxRepository;
        this.mediaStoragePort = mediaStoragePort;
        this.mediaOutboxTriggerPort = mediaOutboxTriggerPort;
        this.clock = clock;
    }

    @Override
    @Transactional(readOnly = true)
    public Map<UUID, SignedMediaUrl> resolveReadableUrls(Set<UUID> mediaIds, CacheVisibility visibility) {
        if (!mediaStoragePort.isEnabled() || mediaIds == null || mediaIds.isEmpty()) {
            return Map.of();
        }
        List<MediaAsset> assets = mediaAssetRepository.findAllByIds(mediaIds);
        Map<UUID, SignedMediaUrl> resolved = new HashMap<>();
        for (MediaAsset asset : assets) {
            if (asset.isReady()) {
                resolved.put(asset.getId(), mediaStoragePort.presignGet(asset.getObjectKey(), visibility));
            }
        }
        return Collections.unmodifiableMap(resolved);
    }

    @Override
    @Transactional(readOnly = true)
    public Map<UUID, ValidatedMediaMetadata> validateRecipeMediaRefs(
            UUID committingUserId, Set<UUID> requestedMediaIds, Set<UUID> inheritedParentMediaIds) {
        if (requestedMediaIds == null || requestedMediaIds.isEmpty()) {
            return Map.of();
        }
        Set<UUID> inherited = inheritedParentMediaIds != null ? inheritedParentMediaIds : Set.of();
        Map<UUID, MediaAsset> foundById = new HashMap<>();
        for (MediaAsset asset : mediaAssetRepository.findAllByIds(requestedMediaIds)) {
            foundById.put(asset.getId(), asset);
        }

        Map<UUID, ValidatedMediaMetadata> validated = new LinkedHashMap<>();
        for (UUID mediaId : requestedMediaIds) {
            MediaAsset asset = foundById.get(mediaId);
            if (asset == null || asset.isDeleted()) {
                throw new MediaNotFoundException("Media asset not found: " + mediaId);
            }
            if (!asset.isOwnedBy(committingUserId) && !inherited.contains(mediaId)) {
                throw new MediaAccessDeniedException("Access denied to media asset: " + mediaId);
            }
            if (!asset.isReady()) {
                throw new InvalidMediaException("Media asset is not ready: " + mediaId);
            }
            if (asset.getPurpose() != MediaPurpose.RECIPE_PHOTO) {
                throw new InvalidMediaException("Media asset is not a recipe photo: " + mediaId);
            }
            validated.put(
                    mediaId,
                    ValidatedMediaMetadata.builder()
                            .mediaId(asset.getId())
                            .sha256(asset.getSha256())
                            .width(asset.getWidth())
                            .height(asset.getHeight())
                            .build());
        }
        return Collections.unmodifiableMap(validated);
    }

    @Override
    @Transactional
    public void attachCommitMediaRefs(UUID commitId, Set<UUID> mediaIds) {
        if (mediaIds == null || mediaIds.isEmpty()) {
            return;
        }
        commitMediaRefRepository.attachAll(commitId, mediaIds);
    }

    @Override
    @Transactional(readOnly = true)
    public MediaAsset validateOwnedReadyAvatar(UUID ownerUserId, UUID mediaId) {
        if (mediaId == null) {
            throw new InvalidMediaException("Media id must not be null");
        }
        MediaAsset asset = mediaAssetRepository
                .findById(mediaId)
                .orElseThrow(() -> new MediaNotFoundException("Media asset not found: " + mediaId));
        if (asset.isDeleted()) {
            throw new MediaNotFoundException("Media asset not found: " + mediaId);
        }
        if (!asset.isOwnedBy(ownerUserId)) {
            throw new MediaAccessDeniedException("Access denied to media asset: " + mediaId);
        }
        if (!asset.isReady()) {
            throw new InvalidMediaException("Avatar media asset is not ready: " + mediaId);
        }
        if (asset.getPurpose() != MediaPurpose.AVATAR) {
            throw new InvalidMediaException("Media asset is not an avatar: " + mediaId);
        }
        return asset;
    }

    @Override
    @Transactional
    public void markDeletedAndEnqueue(UUID mediaId, String reason) {
        if (mediaId == null) {
            return;
        }
        Optional<MediaAsset> optionalAsset = mediaAssetRepository.findById(mediaId);
        if (optionalAsset.isEmpty() || optionalAsset.get().isDeleted()) {
            return;
        }
        MediaAsset asset = optionalAsset.get();
        if (!mediaAssetRepository.updateStatusToDeleted(asset.getId())) {
            return;
        }
        mediaDeletionOutboxRepository.enqueue(
                newOutboxEntry(asset.getObjectKey(), normalizeReason(reason, "DELETED"), Instant.now(clock)));
        mediaOutboxTriggerPort.triggerDrainAfterCommit();
    }

    @Override
    @Transactional
    public void enqueueAllUserMediaForDeletion(UUID ownerUserId) {
        List<MediaAsset> activeAssets = mediaAssetRepository.findAllActiveByOwnerUserId(ownerUserId);
        Instant now = Instant.now(clock);
        if (!activeAssets.isEmpty()) {
            List<MediaDeletionOutboxEntry> entries = new ArrayList<>(activeAssets.size());
            for (MediaAsset asset : activeAssets) {
                entries.add(newOutboxEntry(asset.getObjectKey(), ACCOUNT_DELETED_REASON, now));
            }
            mediaDeletionOutboxRepository.enqueueAll(entries);
        }
        commitMediaRefRepository.deleteAllByOwnerMedia(ownerUserId);
        if (!activeAssets.isEmpty()) {
            mediaOutboxTriggerPort.triggerDrainAfterCommit();
        }
    }

    @Override
    @Transactional(readOnly = true)
    public List<ExportedMediaAsset> exportUserMedia(UUID ownerUserId) {
        List<MediaAsset> activeAssets = mediaAssetRepository.findAllActiveByOwnerUserId(ownerUserId);
        boolean storageEnabled = mediaStoragePort.isEnabled();
        List<ExportedMediaAsset> exported = new ArrayList<>(activeAssets.size());
        for (MediaAsset asset : activeAssets) {
            String downloadUrl = null;
            Instant expiresAt = null;
            if (storageEnabled && asset.isReady()) {
                SignedMediaUrl signed = mediaStoragePort.presignGet(asset.getObjectKey(), CacheVisibility.PRIVATE);
                downloadUrl = signed.getUrl();
                expiresAt = signed.getExpiresAt();
            }
            exported.add(ExportedMediaAsset.builder()
                    .id(asset.getId())
                    .purpose(asset.getPurpose())
                    .contentType(asset.getContentType())
                    .sizeBytes(asset.getSizeBytes())
                    .sha256(asset.getSha256())
                    .createdAt(asset.getCreatedAt())
                    .downloadUrl(downloadUrl)
                    .downloadUrlExpiresAt(expiresAt)
                    .build());
        }
        return exported;
    }

    @Override
    @Transactional
    public void takedownMedia(UUID mediaId, String reason) {
        markDeletedAndEnqueue(mediaId, normalizeReason(reason, DEFAULT_TAKEDOWN_REASON));
    }

    @Override
    @Transactional
    public int sweepExpiredPendingUploads(Instant cutoff) {
        List<MediaAsset> expired = mediaAssetRepository.findExpiredPending(cutoff);
        if (expired.isEmpty()) {
            return 0;
        }
        Instant now = Instant.now(clock);
        List<MediaDeletionOutboxEntry> entries = new ArrayList<>();
        for (MediaAsset asset : expired) {
            if (mediaAssetRepository.deletePendingById(asset.getId())) {
                entries.add(newOutboxEntry(asset.getObjectKey(), EXPIRED_PENDING_REASON, now));
            }
        }
        if (!entries.isEmpty()) {
            mediaDeletionOutboxRepository.enqueueAll(entries);
        }
        return entries.size();
    }

    @Override
    @Transactional
    public int sweepUnreferencedRecipePhotos(Instant confirmedBefore) {
        List<MediaAsset> unreferenced = mediaAssetRepository.findUnreferencedReadyRecipePhotos(confirmedBefore);
        if (unreferenced.isEmpty()) {
            return 0;
        }
        Instant now = Instant.now(clock);
        List<MediaDeletionOutboxEntry> entries = new ArrayList<>();
        for (MediaAsset asset : unreferenced) {
            if (mediaAssetRepository.updateStatusToDeleted(asset.getId())) {
                entries.add(newOutboxEntry(asset.getObjectKey(), UNREFERENCED_GC_REASON, now));
            }
        }
        if (!entries.isEmpty()) {
            mediaDeletionOutboxRepository.enqueueAll(entries);
        }
        return entries.size();
    }

    @Override
    public int drainDeletionOutbox(int batchSize) {
        if (!mediaStoragePort.isEnabled()) {
            return 0;
        }
        Instant now = Instant.now(clock);
        List<MediaDeletionOutboxEntry> due = mediaDeletionOutboxRepository.findDue(now, batchSize);
        int deletedCount = 0;
        for (MediaDeletionOutboxEntry entry : due) {
            try {
                mediaStoragePort.deleteObject(entry.getObjectKey());
                mediaDeletionOutboxRepository.deleteById(entry.getId());
                deletedCount++;
            } catch (RuntimeException ex) {
                int nextAttempts = entry.getAttempts() + 1;
                Instant nextAttemptAt = now.plus(computeBackoff(nextAttempts));
                String lastError = truncateError(ex);
                mediaDeletionOutboxRepository.recordFailure(entry.getId(), nextAttempts, nextAttemptAt, lastError);
                if (nextAttempts >= OUTBOX_DEAD_LETTER_WARNING_ATTEMPTS) {
                    log.warn(
                            "Media deletion outbox entry {} for objectKey={} exceeded {} attempts (lastError={})",
                            entry.getId(),
                            entry.getObjectKey(),
                            nextAttempts,
                            lastError);
                }
            }
        }
        return deletedCount;
    }

    private static MediaDeletionOutboxEntry newOutboxEntry(String objectKey, String reason, Instant now) {
        return MediaDeletionOutboxEntry.builder()
                .id(UUID.randomUUID())
                .objectKey(objectKey)
                .reason(reason)
                .attempts(0)
                .nextAttemptAt(now)
                .createdAt(now)
                .build();
    }

    private static Duration computeBackoff(int attempts) {
        int exponent = Math.min(Math.max(attempts - 1, 0), 10);
        long seconds = Math.min(MAX_BACKOFF.toSeconds(), INITIAL_BACKOFF_SECONDS << exponent);
        return Duration.ofSeconds(seconds);
    }

    private static String normalizeReason(String reason, String fallback) {
        String value = (reason == null || reason.isBlank()) ? fallback : reason.trim();
        return value.length() > MAX_REASON_LENGTH ? value.substring(0, MAX_REASON_LENGTH) : value;
    }

    private static String truncateError(RuntimeException ex) {
        String message = ex.getMessage();
        if (message == null || message.isBlank()) {
            message = ex.getClass().getSimpleName();
        }
        return message.length() > MAX_ERROR_LENGTH ? message.substring(0, MAX_ERROR_LENGTH) : message;
    }
}
