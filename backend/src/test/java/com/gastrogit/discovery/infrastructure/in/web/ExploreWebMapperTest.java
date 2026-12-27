package com.gastrogit.discovery.infrastructure.in.web;

import static org.assertj.core.api.Assertions.assertThat;

import com.gastrogit.api.generated.model.WebRecipePageResponse;
import com.gastrogit.api.generated.model.WebRecipeSummaryResponse;
import com.gastrogit.api.generated.model.WebRecipeVisibility;
import com.gastrogit.discovery.application.port.in.ExploreRecipesPort.ExplorePage;
import com.gastrogit.discovery.domain.model.DiscoveredRecipe;
import com.gastrogit.kitchen.domain.model.MediaRef;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import java.net.URI;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;

class ExploreWebMapperTest {

    private final ExploreWebMapper mapper = new ExploreWebMapper();

    @Test
    void shouldMapCoverPhotoAndOwnerAvatarWithSignedUrls() {
        UUID recipeId = UUID.randomUUID();
        UUID ownerId = UUID.randomUUID();
        UUID branchId = UUID.randomUUID();
        UUID coverId = UUID.randomUUID();
        UUID avatarId = UUID.randomUUID();
        String coverSha = "a".repeat(64);
        Instant createdAt = Instant.parse("2026-12-26T18:00:00Z");
        Instant expiresAt = Instant.parse("2026-12-26T22:00:00Z");

        DiscoveredRecipe recipe = DiscoveredRecipe.builder()
                .id(recipeId)
                .ownerId(ownerId)
                .ownerHandle("oscar")
                .ownerDisplayName("Oscar Alvarez")
                .name("Carbonara Clasica")
                .slug("carbonara-clasica")
                .description("Authentic Roman pasta")
                .defaultBranchId(branchId)
                .coverPhoto(new MediaRef(coverId, coverSha, 1600, 900, "Plated carbonara"))
                .ownerAvatarMediaId(avatarId)
                .createdAt(createdAt)
                .build();

        Map<UUID, SignedMediaUrl> signedUrls = Map.of(
                coverId, new SignedMediaUrl("https://cdn.example.com/cover.webp", expiresAt),
                avatarId, new SignedMediaUrl("https://cdn.example.com/avatar.webp", expiresAt));
        ExplorePage page = new ExplorePage(List.of(recipe), "cursor-next", true, signedUrls);

        WebRecipePageResponse response = mapper.toResponse(page);

        assertThat(response).isNotNull();
        assertThat(response.getNextCursor()).isEqualTo("cursor-next");
        assertThat(response.getHasMore()).isTrue();
        assertThat(response.getItems()).hasSize(1);

        WebRecipeSummaryResponse item = response.getItems().get(0);
        assertThat(item.getId()).isEqualTo(recipeId);
        assertThat(item.getOwnerId()).isEqualTo(ownerId);
        assertThat(item.getOwnerHandle()).isEqualTo("oscar");
        assertThat(item.getVisibility()).isEqualTo(WebRecipeVisibility.PUBLIC);
        assertThat(item.getDefaultBranchId()).isEqualTo(branchId);
        assertThat(item.getCreatedAt()).isEqualTo(createdAt.atOffset(ZoneOffset.UTC));

        assertThat(item.getCoverPhoto()).isNotNull();
        assertThat(item.getCoverPhoto().getMediaId()).isEqualTo(coverId);
        assertThat(item.getCoverPhoto().getSha256()).isEqualTo(coverSha);
        assertThat(item.getCoverPhoto().getWidth()).isEqualTo(1600);
        assertThat(item.getCoverPhoto().getHeight()).isEqualTo(900);
        assertThat(item.getCoverPhoto().getAltText()).isEqualTo("Plated carbonara");
        assertThat(item.getCoverPhoto().getUrl()).isEqualTo(URI.create("https://cdn.example.com/cover.webp"));
        assertThat(item.getCoverPhoto().getExpiresAt()).isEqualTo(expiresAt.atOffset(ZoneOffset.UTC));

        assertThat(item.getOwnerAvatar()).isNotNull();
        assertThat(item.getOwnerAvatar().getMediaId()).isEqualTo(avatarId);
        assertThat(item.getOwnerAvatar().getUrl()).isEqualTo(URI.create("https://cdn.example.com/avatar.webp"));
        assertThat(item.getOwnerAvatar().getExpiresAt()).isEqualTo(expiresAt.atOffset(ZoneOffset.UTC));
    }

    @Test
    void shouldOmitSignedUrlGracefullyWhenMediaDeleted() {
        UUID coverId = UUID.randomUUID();
        UUID avatarId = UUID.randomUUID();
        String coverSha = "b".repeat(64);
        Instant createdAt = Instant.parse("2026-12-26T18:00:00Z");

        DiscoveredRecipe recipe = DiscoveredRecipe.builder()
                .id(UUID.randomUUID())
                .ownerId(UUID.randomUUID())
                .ownerHandle("oscar")
                .name("Cacio e Pepe")
                .slug("cacio-e-pepe")
                .defaultBranchId(UUID.randomUUID())
                .coverPhoto(new MediaRef(coverId, coverSha, 1200, 800, "Cacio e pepe"))
                .ownerAvatarMediaId(avatarId)
                .createdAt(createdAt)
                .build();

        ExplorePage page = new ExplorePage(List.of(recipe), null, false, Map.of());

        WebRecipePageResponse response = mapper.toResponse(page);

        assertThat(response.getItems()).hasSize(1);
        WebRecipeSummaryResponse item = response.getItems().get(0);
        assertThat(item.getCoverPhoto()).isNotNull();
        assertThat(item.getCoverPhoto().getMediaId()).isEqualTo(coverId);
        assertThat(item.getCoverPhoto().getSha256()).isEqualTo(coverSha);
        assertThat(item.getCoverPhoto().getWidth()).isEqualTo(1200);
        assertThat(item.getCoverPhoto().getHeight()).isEqualTo(800);
        assertThat(item.getCoverPhoto().getAltText()).isEqualTo("Cacio e pepe");
        assertThat(item.getCoverPhoto().getUrl()).isNull();
        assertThat(item.getCoverPhoto().getExpiresAt()).isNull();
        assertThat(item.getOwnerAvatar()).isNull();
    }

    @Test
    void shouldReturnNullCoverPhotoAndNullOwnerAvatarWhenRecipeHasNoMedia() {
        DiscoveredRecipe recipe = DiscoveredRecipe.builder()
                .id(UUID.randomUUID())
                .ownerId(UUID.randomUUID())
                .ownerHandle("oscar")
                .name("Plain Water")
                .slug("plain-water")
                .defaultBranchId(UUID.randomUUID())
                .coverPhoto(null)
                .ownerAvatarMediaId(null)
                .createdAt(Instant.parse("2026-12-26T18:00:00Z"))
                .build();

        WebRecipeSummaryResponse response = mapper.toSummaryResponse(recipe);

        assertThat(response).isNotNull();
        assertThat(response.getCoverPhoto()).isNull();
        assertThat(response.getOwnerAvatar()).isNull();
    }
}
