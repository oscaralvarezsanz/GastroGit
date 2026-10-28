package com.gastrogit.discovery.infrastructure.in.web;

import com.gastrogit.api.generated.model.WebRecipePageResponse;
import com.gastrogit.api.generated.model.WebRecipeSummaryResponse;
import com.gastrogit.api.generated.model.WebRecipeVisibility;
import com.gastrogit.discovery.application.port.in.ExploreRecipesPort.ExplorePage;
import com.gastrogit.discovery.domain.model.DiscoveredRecipe;
import java.time.ZoneOffset;
import java.util.List;
import org.springframework.stereotype.Component;

@Component
public class ExploreWebMapper {

    public WebRecipePageResponse toResponse(ExplorePage page) {
        if (page == null) {
            return null;
        }
        WebRecipePageResponse response = new WebRecipePageResponse();
        List<WebRecipeSummaryResponse> items = page.items() != null
                ? page.items().stream().map(this::toSummaryResponse).toList()
                : List.of();
        response.setItems(items);
        response.setNextCursor(page.nextCursor());
        response.setHasMore(page.hasMore());
        return response;
    }

    public WebRecipeSummaryResponse toSummaryResponse(DiscoveredRecipe recipe) {
        if (recipe == null) {
            return null;
        }
        WebRecipeSummaryResponse summary = new WebRecipeSummaryResponse();
        summary.setId(recipe.getId());
        summary.setOwnerId(recipe.getOwnerId());
        summary.setOwnerHandle(recipe.getOwnerHandle());
        summary.setName(recipe.getName());
        summary.setSlug(recipe.getSlug());
        summary.setDescription(recipe.getDescription());
        summary.setVisibility(WebRecipeVisibility.PUBLIC);
        summary.setDefaultBranchId(recipe.getDefaultBranchId());
        if (recipe.getCreatedAt() != null) {
            summary.setCreatedAt(recipe.getCreatedAt().atOffset(ZoneOffset.UTC));
        }
        return summary;
    }
}
