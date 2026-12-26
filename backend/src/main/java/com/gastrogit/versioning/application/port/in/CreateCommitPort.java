package com.gastrogit.versioning.application.port.in;

import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.Commit;
import java.util.Map;
import java.util.UUID;

public interface CreateCommitPort {

    CommitResult createCommit(CreateCommitCommand command);

    record CreateCommitCommand(
            String ownerHandle,
            String recipeSlug,
            UUID authorId,
            String branchName,
            UUID expectedHeadCommitId,
            String message,
            RecipeSnapshot snapshot) {}

    record CommitResult(
            Commit commit,
            String authorHandle,
            Branch updatedBranch,
            boolean reusedExistingCommit,
            Map<UUID, SignedMediaUrl> signedMediaUrls) {

        public CommitResult {
            signedMediaUrls = signedMediaUrls != null ? Map.copyOf(signedMediaUrls) : Map.of();
        }

        public CommitResult(Commit commit, String authorHandle, Branch updatedBranch, boolean reusedExistingCommit) {
            this(commit, authorHandle, updatedBranch, reusedExistingCommit, Map.of());
        }
    }
}
