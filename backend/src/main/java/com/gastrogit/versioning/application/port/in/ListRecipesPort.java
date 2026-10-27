package com.gastrogit.versioning.application.port.in;

import com.gastrogit.versioning.domain.model.Recipe;
import java.util.List;
import java.util.UUID;

public interface ListRecipesPort {

    RecipePage listMyRecipes(UUID ownerId, String cursor, int limit);

    RecipePage listUserRecipes(String ownerHandle, UUID requesterId, String cursor, int limit);

    record RecipeSummaryView(Recipe recipe, String ownerHandle) {}

    record RecipePage(List<RecipeSummaryView> items, String nextCursor, boolean hasMore) {}
}
