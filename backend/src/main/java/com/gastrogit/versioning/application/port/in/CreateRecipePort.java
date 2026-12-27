package com.gastrogit.versioning.application.port.in;

import com.gastrogit.kitchen.domain.model.MediaRef;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import java.util.Map;
import java.util.UUID;

public interface CreateRecipePort {

    RecipeDetailView createRecipe(CreateRecipeCommand command);

    record CreateRecipeCommand(
            UUID ownerId,
            String name,
            String description,
            RecipeVisibility visibility,
            String initialCommitMessage,
            RecipeSnapshot initialSnapshot) {}

    record RecipeDetailView(
            Recipe recipe,
            String ownerHandle,
            Branch defaultBranch,
            Commit headCommit,
            MediaRef coverPhoto,
            UUID ownerAvatarMediaId,
            Map<UUID, SignedMediaUrl> signedMediaUrls) {

        public RecipeDetailView {
            signedMediaUrls = signedMediaUrls != null ? Map.copyOf(signedMediaUrls) : Map.of();
        }

        public RecipeDetailView(Recipe recipe, String ownerHandle, Branch defaultBranch, Commit headCommit) {
            this(
                    recipe,
                    ownerHandle,
                    defaultBranch,
                    headCommit,
                    headCommit != null && headCommit.getSnapshot() != null
                            ? headCommit.getSnapshot().getCoverPhoto()
                            : null,
                    null,
                    Map.of());
        }
    }
}
