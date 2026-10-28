package com.gastrogit.discovery.application.port.in;

import com.gastrogit.discovery.domain.model.DiscoveredRecipe;
import java.util.List;

public interface ExploreRecipesPort {

    ExplorePage explore(String query, String cursor, int limit);

    record ExplorePage(List<DiscoveredRecipe> items, String nextCursor, boolean hasMore) {}
}
