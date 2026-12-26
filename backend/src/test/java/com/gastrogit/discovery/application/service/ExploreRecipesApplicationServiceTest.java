package com.gastrogit.discovery.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.discovery.application.port.in.ExploreRecipesPort.ExplorePage;
import com.gastrogit.discovery.application.port.out.RecipeSearchRepository;
import com.gastrogit.discovery.domain.model.DiscoveredRecipe;
import com.gastrogit.discovery.domain.model.DiscoveryCursor;
import com.gastrogit.kitchen.domain.model.MediaRef;
import com.gastrogit.media.application.port.in.ResolveMediaUrlPort;
import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class ExploreRecipesApplicationServiceTest {

    private final RecipeSearchRepository repository = mock(RecipeSearchRepository.class);
    private final ResolveMediaUrlPort resolveMediaUrlPort = mock(ResolveMediaUrlPort.class);

    private final ExploreRecipesApplicationService service =
            new ExploreRecipesApplicationService(repository, resolveMediaUrlPort);

    @Test
    @DisplayName("explore with empty query and null cursor returns first page with hasMore = false")
    void exploreFirstPageWithoutMore() {
        UUID id = UUID.randomUUID();
        Instant now = Instant.now();
        DiscoveredRecipe recipe = DiscoveredRecipe.builder()
                .id(id)
                .name("Carbonara")
                .slug("carbonara")
                .ownerHandle("oscar")
                .createdAt(now)
                .build();

        when(repository.searchPublicRecipes(null, null, null, null, 21)).thenReturn(List.of(recipe));

        ExplorePage page = service.explore(null, null, 20);

        assertThat(page.items()).containsExactly(recipe);
        assertThat(page.hasMore()).isFalse();
        assertThat(page.nextCursor()).isNull();
        assertThat(page.signedMediaUrls()).isEmpty();
        verify(repository).searchPublicRecipes(null, null, null, null, 21);
        verify(resolveMediaUrlPort, never()).resolveReadableUrls(any(), any());
    }

    @Test
    @DisplayName("explore returns hasMore = true and nextCursor when results exceed limit")
    void exploreReturnsHasMoreAndNextCursor() {
        Instant t1 = Instant.parse("2026-10-27T12:00:00Z");
        Instant t2 = Instant.parse("2026-10-27T11:00:00Z");
        DiscoveredRecipe r1 = DiscoveredRecipe.builder()
                .id(UUID.randomUUID())
                .name("Recipe 1")
                .createdAt(t1)
                .build();
        DiscoveredRecipe r2 = DiscoveredRecipe.builder()
                .id(UUID.randomUUID())
                .name("Recipe 2")
                .createdAt(t2)
                .build();

        // Limit requested is 1, so service asks repository for limit + 1 = 2
        when(repository.searchPublicRecipes(eq("pasta"), eq(null), eq(null), eq(null), eq(2)))
                .thenReturn(List.of(r1, r2));

        ExplorePage page = service.explore("pasta", null, 1);

        assertThat(page.items()).containsExactly(r1);
        assertThat(page.hasMore()).isTrue();
        assertThat(page.nextCursor()).isNotNull();

        DiscoveryCursor decoded = DiscoveryCursor.decode(page.nextCursor());
        assertThat(decoded.createdAt()).isEqualTo(t1);
        assertThat(decoded.id()).isEqualTo(r1.getId());
    }

    @Test
    @DisplayName("explore decodes cursor and passes cursorCreatedAt and cursorId to repository")
    void exploreWithCursor() {
        Instant cursorTime = Instant.parse("2026-10-27T10:00:00Z");
        UUID cursorId = UUID.randomUUID();
        String encodedCursor = new DiscoveryCursor(cursorTime, cursorId).encode();

        when(repository.searchPublicRecipes(eq("carbonara"), eq(null), eq(cursorTime), eq(cursorId), anyInt()))
                .thenReturn(List.of());

        ExplorePage page = service.explore("carbonara", encodedCursor, 10);

        assertThat(page.items()).isEmpty();
        assertThat(page.hasMore()).isFalse();
        assertThat(page.nextCursor()).isNull();
        verify(repository).searchPublicRecipes("carbonara", null, cursorTime, cursorId, 11);
        verify(resolveMediaUrlPort, never()).resolveReadableUrls(any(), any());
    }

    @Test
    void shouldBatchResolveCoverPhotosAndOwnerAvatarsInSingleCall() {
        UUID coverId1 = UUID.randomUUID();
        UUID coverId2 = UUID.randomUUID();
        UUID avatarId1 = UUID.randomUUID();
        UUID avatarId2 = UUID.randomUUID();
        Instant expiresAt = Instant.parse("2026-12-26T22:00:00Z");

        DiscoveredRecipe first = DiscoveredRecipe.builder()
                .id(UUID.randomUUID())
                .ownerId(UUID.randomUUID())
                .ownerHandle("oscar")
                .name("Carbonara Clasica")
                .slug("carbonara-clasica")
                .coverPhoto(new MediaRef(coverId1, "a".repeat(64), 1600, 900, "Carbonara plate"))
                .ownerAvatarMediaId(avatarId1)
                .createdAt(Instant.parse("2026-12-26T18:00:00Z"))
                .build();
        DiscoveredRecipe second = DiscoveredRecipe.builder()
                .id(UUID.randomUUID())
                .ownerId(UUID.randomUUID())
                .ownerHandle("maria")
                .name("Cacio e Pepe")
                .slug("cacio-e-pepe")
                .coverPhoto(new MediaRef(coverId2, "b".repeat(64), 1200, 800, "Cacio e pepe bowl"))
                .ownerAvatarMediaId(avatarId2)
                .createdAt(Instant.parse("2026-12-26T17:00:00Z"))
                .build();
        // Extra item returned by limit + 1 query must NOT be included in batch media resolution
        UUID excludedCoverId = UUID.randomUUID();
        DiscoveredRecipe thirdExcluded = DiscoveredRecipe.builder()
                .id(UUID.randomUUID())
                .ownerId(UUID.randomUUID())
                .ownerHandle("luigi")
                .name("Amatriciana")
                .slug("amatriciana")
                .coverPhoto(new MediaRef(excludedCoverId, "c".repeat(64), 800, 600, "Amatriciana"))
                .createdAt(Instant.parse("2026-12-26T16:00:00Z"))
                .build();

        Set<UUID> expectedIds = Set.of(coverId1, avatarId1, coverId2, avatarId2);
        Map<UUID, SignedMediaUrl> signedUrls = Map.of(
                coverId1, new SignedMediaUrl("https://cdn.example.com/cover-1.webp", expiresAt),
                avatarId1, new SignedMediaUrl("https://cdn.example.com/avatar-1.webp", expiresAt),
                coverId2, new SignedMediaUrl("https://cdn.example.com/cover-2.webp", expiresAt),
                avatarId2, new SignedMediaUrl("https://cdn.example.com/avatar-2.webp", expiresAt));

        when(repository.searchPublicRecipes(null, null, null, null, 3))
                .thenReturn(List.of(first, second, thirdExcluded));
        when(resolveMediaUrlPort.resolveReadableUrls(expectedIds, CacheVisibility.PUBLIC))
                .thenReturn(signedUrls);

        ExplorePage page = service.explore(null, null, 2);

        assertThat(page.items()).containsExactly(first, second);
        assertThat(page.hasMore()).isTrue();
        assertThat(page.signedMediaUrls()).isEqualTo(signedUrls);
        verify(resolveMediaUrlPort).resolveReadableUrls(expectedIds, CacheVisibility.PUBLIC);
    }

    @Test
    void shouldSkipMediaResolutionWhenNoRecipesHavePhotosOrAvatars() {
        DiscoveredRecipe recipeWithoutMedia = DiscoveredRecipe.builder()
                .id(UUID.randomUUID())
                .ownerId(UUID.randomUUID())
                .ownerHandle("oscar")
                .name("Simple Broth")
                .slug("simple-broth")
                .coverPhoto(null)
                .ownerAvatarMediaId(null)
                .createdAt(Instant.parse("2026-12-26T18:00:00Z"))
                .build();

        when(repository.searchPublicRecipes(null, null, null, null, 21)).thenReturn(List.of(recipeWithoutMedia));

        ExplorePage page = service.explore(null, null, 20);

        assertThat(page.items()).containsExactly(recipeWithoutMedia);
        assertThat(page.signedMediaUrls()).isEmpty();
        verify(resolveMediaUrlPort, never()).resolveReadableUrls(any(), any());
    }
}
