package com.gastrogit.discovery.application.port.out;

import com.gastrogit.discovery.domain.model.DiscoveredRecipe;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

public interface RecipeSearchRepository {

    List<DiscoveredRecipe> searchPublicRecipes(String query, Instant cursorCreatedAt, UUID cursorId, int limit);
}
