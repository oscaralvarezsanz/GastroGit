package com.gastrogit.discovery.infrastructure.in.web;

import com.gastrogit.api.generated.model.WebMediaRef;
import com.gastrogit.api.generated.model.WebRecipePageResponse;
import com.gastrogit.api.generated.model.WebRecipeSummaryResponse;
import com.gastrogit.api.generated.model.WebRecipeVisibility;
import com.gastrogit.discovery.application.port.in.ExploreRecipesPort.ExplorePage;
import com.gastrogit.discovery.domain.model.DiscoveredRecipe;
import com.gastrogit.kitchen.domain.model.MediaRef;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import java.net.URI;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.stereotype.Component;

@Component
public class ExploreWebMapper {

    public WebRecipePageResponse toResponse(ExplorePage page) {
        if (page == null) {
            return null;
        }
        WebRecipePageResponse response = new WebRecipePageResponse();
        Map<UUID, SignedMediaUrl> signedMediaUrls = page.signedMediaUrls();
        List<WebRecipeSummaryResponse> items = page.items() != null
                ? page.items().stream()
                        .map(recipe -> toSummaryResponse(recipe, signedMediaUrls))
                        .toList()
                : List.of();
        response.setItems(items);
        response.setNextCursor(page.nextCursor());
        response.setHasMore(page.hasMore());
        return response;
    }

    public WebRecipeSummaryResponse toSummaryResponse(DiscoveredRecipe recipe) {
        return toSummaryResponse(recipe, Map.of());
    }

    public WebRecipeSummaryResponse toSummaryResponse(
            DiscoveredRecipe recipe, Map<UUID, SignedMediaUrl> signedMediaUrls) {
        if (recipe == null) {
            return null;
        }
        WebRecipeSummaryResponse summary = new WebRecipeSummaryResponse();
        summary.setId(recipe.getId());
        summary.setOwnerId(recipe.getOwnerId());
        summary.setOwnerHandle(recipe.getOwnerHandle());
        summary.setOwnerAvatar(toAvatarMediaRef(recipe.getOwnerAvatarMediaId(), signedMediaUrls));
        summary.setName(recipe.getName());
        summary.setSlug(recipe.getSlug());
        summary.setDescription(recipe.getDescription());
        summary.setVisibility(WebRecipeVisibility.PUBLIC);
        summary.setDefaultBranchId(recipe.getDefaultBranchId());
        summary.setCoverPhoto(toMediaRefResponse(recipe.getCoverPhoto(), signedMediaUrls));
        if (recipe.getCreatedAt() != null) {
            summary.setCreatedAt(recipe.getCreatedAt().atOffset(ZoneOffset.UTC));
        }
        return summary;
    }

    private WebMediaRef toMediaRefResponse(MediaRef ref, Map<UUID, SignedMediaUrl> signedMediaUrls) {
        if (ref == null) {
            return null;
        }
        WebMediaRef web = new WebMediaRef(ref.getMediaId())
                .sha256(ref.getSha256())
                .width(ref.getWidth())
                .height(ref.getHeight())
                .altText(ref.getAltText());
        SignedMediaUrl signed = signedMediaUrls != null ? signedMediaUrls.get(ref.getMediaId()) : null;
        if (signed != null && signed.getUrl() != null) {
            web.setUrl(URI.create(signed.getUrl()));
            if (signed.getExpiresAt() != null) {
                web.setExpiresAt(signed.getExpiresAt().atOffset(ZoneOffset.UTC));
            }
        }
        return web;
    }

    private WebMediaRef toAvatarMediaRef(UUID avatarMediaId, Map<UUID, SignedMediaUrl> signedMediaUrls) {
        if (avatarMediaId == null || signedMediaUrls == null) {
            return null;
        }
        SignedMediaUrl signed = signedMediaUrls.get(avatarMediaId);
        if (signed == null || signed.getUrl() == null) {
            return null;
        }
        WebMediaRef web = new WebMediaRef(avatarMediaId).url(URI.create(signed.getUrl()));
        if (signed.getExpiresAt() != null) {
            web.setExpiresAt(signed.getExpiresAt().atOffset(ZoneOffset.UTC));
        }
        return web;
    }
}
