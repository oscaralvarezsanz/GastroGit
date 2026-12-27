package com.gastrogit.discovery.application.service;

import com.gastrogit.discovery.application.port.in.ExploreRecipesPort;
import com.gastrogit.discovery.application.port.out.RecipeSearchRepository;
import com.gastrogit.discovery.domain.model.DiscoveredRecipe;
import com.gastrogit.discovery.domain.model.DiscoveryCursor;
import com.gastrogit.media.application.port.in.ResolveMediaUrlPort;
import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import java.time.Instant;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class ExploreRecipesApplicationService implements ExploreRecipesPort {

    private final RecipeSearchRepository recipeSearchRepository;
    private final ResolveMediaUrlPort resolveMediaUrlPort;

    public ExploreRecipesApplicationService(
            RecipeSearchRepository recipeSearchRepository, ResolveMediaUrlPort resolveMediaUrlPort) {
        this.recipeSearchRepository = recipeSearchRepository;
        this.resolveMediaUrlPort = resolveMediaUrlPort;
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

        Set<UUID> mediaIds = collectMediaIds(items);
        Map<UUID, SignedMediaUrl> signedMediaUrls = mediaIds.isEmpty()
                ? Map.of()
                : resolveMediaUrlPort.resolveReadableUrls(mediaIds, CacheVisibility.PUBLIC);

        return new ExplorePage(items, nextCursor, hasMore, signedMediaUrls);
    }

    private Set<UUID> collectMediaIds(List<DiscoveredRecipe> items) {
        Set<UUID> mediaIds = new LinkedHashSet<>();
        for (DiscoveredRecipe item : items) {
            if (item.getCoverPhoto() != null && item.getCoverPhoto().getMediaId() != null) {
                mediaIds.add(item.getCoverPhoto().getMediaId());
            }
            if (item.getOwnerAvatarMediaId() != null) {
                mediaIds.add(item.getOwnerAvatarMediaId());
            }
        }
        return mediaIds;
    }
}
