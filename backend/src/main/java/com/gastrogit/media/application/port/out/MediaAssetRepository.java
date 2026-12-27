package com.gastrogit.media.application.port.out;

import com.gastrogit.media.domain.model.MediaAsset;
import com.gastrogit.media.domain.model.MediaPurpose;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface MediaAssetRepository {

    MediaAsset save(MediaAsset asset);

    Optional<MediaAsset> findById(UUID id);

    List<MediaAsset> findAllByIds(Set<UUID> ids);

    Optional<MediaAsset> findReadyByOwnerPurposeAndSha256(UUID ownerUserId, MediaPurpose purpose, String sha256);

    List<MediaAsset> findAllActiveByOwnerUserId(UUID ownerUserId);

    void lockQuotaForUpdate();

    long sumActiveBytesTotal();

    long sumActiveBytesByOwnerUserId(UUID ownerUserId);

    boolean updateStatusToReady(UUID id, Instant confirmedAt);

    boolean updateStatusToDeleted(UUID id);

    List<MediaAsset> findExpiredPending(Instant cutoff);

    boolean deletePendingById(UUID id);

    List<MediaAsset> findUnreferencedReadyRecipePhotos(Instant confirmedBefore);
}
