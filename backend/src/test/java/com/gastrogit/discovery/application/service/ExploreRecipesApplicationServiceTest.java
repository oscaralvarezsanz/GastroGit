package com.gastrogit.discovery.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.discovery.application.port.in.ExploreRecipesPort.ExplorePage;
import com.gastrogit.discovery.application.port.out.RecipeSearchRepository;
import com.gastrogit.discovery.domain.model.DiscoveredRecipe;
import com.gastrogit.discovery.domain.model.DiscoveryCursor;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class ExploreRecipesApplicationServiceTest {

    @Mock
    private RecipeSearchRepository repository;

    private ExploreRecipesApplicationService service;

    @BeforeEach
    void setUp() {
        service = new ExploreRecipesApplicationService(repository);
    }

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
        verify(repository).searchPublicRecipes(null, null, null, null, 21);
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
    }
}
