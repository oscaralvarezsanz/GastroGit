package com.gastrogit.versioning.application.port.in;

import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.versioning.domain.model.Commit;
import java.util.Map;
import java.util.UUID;

public interface GetCommitPort {

    CommitView getCommit(String ownerHandle, String recipeSlug, String commitRef, UUID requesterId);

    record CommitView(Commit commit, String authorHandle, Map<UUID, SignedMediaUrl> signedMediaUrls) {

        public CommitView {
            signedMediaUrls = signedMediaUrls != null ? Map.copyOf(signedMediaUrls) : Map.of();
        }

        public CommitView(Commit commit, String authorHandle) {
            this(commit, authorHandle, Map.of());
        }
    }
}
