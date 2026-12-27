package com.gastrogit.media.application.port.in;

import com.gastrogit.media.domain.model.ExportedMediaAsset;
import com.gastrogit.media.domain.model.MediaAsset;
import com.gastrogit.media.domain.model.ValidatedMediaMetadata;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

public interface ManageMediaLifecyclePort {

    Map<UUID, ValidatedMediaMetadata> validateRecipeMediaRefs(
            UUID committingUserId, Set<UUID> requestedMediaIds, Set<UUID> inheritedParentMediaIds);

    void attachCommitMediaRefs(UUID commitId, Set<UUID> mediaIds);

    MediaAsset validateOwnedReadyAvatar(UUID ownerUserId, UUID mediaId);

    void markDeletedAndEnqueue(UUID mediaId, String reason);

    void enqueueAllUserMediaForDeletion(UUID ownerUserId);

    List<ExportedMediaAsset> exportUserMedia(UUID ownerUserId);

    void takedownMedia(UUID mediaId, String reason);

    int sweepExpiredPendingUploads(Instant cutoff);

    int sweepUnreferencedRecipePhotos(Instant confirmedBefore);

    int drainDeletionOutbox(int batchSize);
}
