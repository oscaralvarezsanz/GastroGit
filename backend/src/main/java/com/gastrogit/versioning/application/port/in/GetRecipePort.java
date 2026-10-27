package com.gastrogit.versioning.application.port.in;

import com.gastrogit.versioning.application.port.in.CreateRecipePort.RecipeDetailView;
import java.util.UUID;

public interface GetRecipePort {

    RecipeDetailView getByOwnerAndSlug(String ownerHandle, String recipeSlug, UUID requesterId);
}
