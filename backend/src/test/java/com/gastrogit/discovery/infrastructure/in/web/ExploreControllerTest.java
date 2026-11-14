package com.gastrogit.discovery.infrastructure.in.web;

import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.gastrogit.discovery.application.port.in.ExploreRecipesPort;
import com.gastrogit.discovery.application.port.in.ExploreRecipesPort.ExplorePage;
import com.gastrogit.discovery.domain.model.DiscoveredRecipe;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

@WebMvcTest(controllers = ExploreController.class)
@Import(ExploreWebMapper.class)
class ExploreControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private ExploreRecipesPort exploreRecipesPort;

    @Test
    @DisplayName("GET /api/v1/explore/recipes delegates to port and returns 200 with RecipePageResponse")
    void exploreRecipesSuccess() throws Exception {
        UUID recipeId = UUID.randomUUID();
        UUID ownerId = UUID.randomUUID();
        UUID branchId = UUID.randomUUID();
        Instant now = Instant.parse("2026-10-27T18:00:00Z");

        DiscoveredRecipe recipe = DiscoveredRecipe.builder()
                .id(recipeId)
                .ownerId(ownerId)
                .ownerHandle("oscar")
                .ownerDisplayName("Oscar Álvarez")
                .name("Carbonara Clásica")
                .slug("carbonara-clasica")
                .description("Auténtica pasta")
                .defaultBranchId(branchId)
                .createdAt(now)
                .build();

        ExplorePage page = new ExplorePage(List.of(recipe), "next-cursor", true);
        when(exploreRecipesPort.explore("carbonara", null, "prev-cursor", 10)).thenReturn(page);

        mockMvc.perform(get("/api/v1/explore/recipes")
                        .queryParam("q", "carbonara")
                        .queryParam("cursor", "prev-cursor")
                        .queryParam("limit", "10"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.hasMore").value(true))
                .andExpect(jsonPath("$.nextCursor").value("next-cursor"))
                .andExpect(jsonPath("$.items[0].id").value(recipeId.toString()))
                .andExpect(jsonPath("$.items[0].ownerHandle").value("oscar"))
                .andExpect(jsonPath("$.items[0].name").value("Carbonara Clásica"))
                .andExpect(jsonPath("$.items[0].visibility").value("PUBLIC"));

        verify(exploreRecipesPort).explore("carbonara", null, "prev-cursor", 10);
    }
}
