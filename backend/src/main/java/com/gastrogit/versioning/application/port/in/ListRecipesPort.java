package com.gastrogit.versioning.application.port.in;

import com.gastrogit.kitchen.domain.model.MediaRef;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.versioning.domain.model.Recipe;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public interface ListRecipesPort {

    RecipePage listMyRecipes(UUID ownerId, String cursor, int limit);

    RecipePage listUserRecipes(String ownerHandle, UUID requesterId, String cursor, int limit);

    record RecipeSummaryView(
            Recipe recipe,
            String ownerHandle,
            MediaRef coverPhoto,
            UUID ownerAvatarMediaId,
            Map<UUID, SignedMediaUrl> signedMediaUrls) {

        public RecipeSummaryView {
            signedMediaUrls = signedMediaUrls != null ? Map.copyOf(signedMediaUrls) : Map.of();
        }

        public RecipeSummaryView(Recipe recipe, String ownerHandle) {
            this(recipe, ownerHandle, null, null, Map.of());
        }
    }

    record RecipePage(List<RecipeSummaryView> items, String nextCursor, boolean hasMore) {}
}
