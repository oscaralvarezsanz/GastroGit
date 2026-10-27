package com.gastrogit.versioning.application.port.in;

import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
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

    record RecipeDetailView(Recipe recipe, String ownerHandle, Branch defaultBranch, Commit headCommit) {}
}
