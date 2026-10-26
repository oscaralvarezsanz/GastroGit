package com.gastrogit.versioning.application.port.in;

import com.gastrogit.versioning.application.port.in.CreateRecipePort.RecipeDetailView;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import java.util.UUID;

public interface UpdateRecipeVisibilityPort {

    RecipeDetailView updateVisibility(
            String ownerHandle, String recipeSlug, UUID requesterId, RecipeVisibility newVisibility);
}
