package com.gastrogit.versioning.application.port.in;

import java.util.UUID;

public interface DeleteRecipePort {

    void deleteRecipe(String ownerHandle, String recipeSlug, UUID requesterId);
}
