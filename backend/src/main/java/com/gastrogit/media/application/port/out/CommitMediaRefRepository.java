package com.gastrogit.media.application.port.out;

import java.util.Set;
import java.util.UUID;

public interface CommitMediaRefRepository {

    void attachAll(UUID commitId, Set<UUID> mediaIds);

    void deleteAllByOwnerMedia(UUID ownerUserId);
}
