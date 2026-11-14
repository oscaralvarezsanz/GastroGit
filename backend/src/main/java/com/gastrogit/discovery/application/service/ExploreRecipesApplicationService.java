package com.gastrogit.discovery.application.service;

import com.gastrogit.discovery.application.port.in.ExploreRecipesPort;
import com.gastrogit.discovery.application.port.out.RecipeSearchRepository;
import com.gastrogit.discovery.domain.model.DiscoveredRecipe;
import com.gastrogit.discovery.domain.model.DiscoveryCursor;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class ExploreRecipesApplicationService implements ExploreRecipesPort {

    private final RecipeSearchRepository recipeSearchRepository;

    public ExploreRecipesApplicationService(RecipeSearchRepository recipeSearchRepository) {
        this.recipeSearchRepository = recipeSearchRepository;
    }

    @Override
    public ExplorePage explore(String query, UUID requesterId, String cursor, int limit) {
        int resolvedLimit = (limit <= 0) ? 20 : Math.min(limit, 100);

        Instant cursorCreatedAt = null;
        UUID cursorId = null;
        if (cursor != null && !cursor.isBlank()) {
            DiscoveryCursor decoded = DiscoveryCursor.decode(cursor);
            if (decoded != null) {
                cursorCreatedAt = decoded.createdAt();
                cursorId = decoded.id();
            }
        }

        List<DiscoveredRecipe> results = recipeSearchRepository.searchPublicRecipes(
                query, requesterId, cursorCreatedAt, cursorId, resolvedLimit + 1);

        boolean hasMore = results.size() > resolvedLimit;
        List<DiscoveredRecipe> items = hasMore ? results.subList(0, resolvedLimit) : results;

        String nextCursor = null;
        if (hasMore && !items.isEmpty()) {
            DiscoveredRecipe lastItem = items.get(items.size() - 1);
            nextCursor = new DiscoveryCursor(lastItem.getCreatedAt(), lastItem.getId()).encode();
        }

        return new ExplorePage(items, nextCursor, hasMore);
    }
}
