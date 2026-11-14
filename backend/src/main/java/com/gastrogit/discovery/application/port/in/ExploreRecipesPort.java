package com.gastrogit.discovery.application.port.in;

import com.gastrogit.discovery.domain.model.DiscoveredRecipe;
import java.util.List;
import java.util.UUID;

public interface ExploreRecipesPort {

    default ExplorePage explore(String query, String cursor, int limit) {
        return explore(query, null, cursor, limit);
    }

    ExplorePage explore(String query, UUID requesterId, String cursor, int limit);

    record ExplorePage(List<DiscoveredRecipe> items, String nextCursor, boolean hasMore) {}
}
