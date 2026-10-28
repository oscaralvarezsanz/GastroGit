package com.gastrogit.discovery;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.gastrogit.TestcontainersConfiguration;
import com.gastrogit.discovery.infrastructure.config.CarbonaraShowcaseSeeder;
import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.MethodOrderer;
import org.junit.jupiter.api.Order;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestInstance;
import org.junit.jupiter.api.TestMethodOrder;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration.class)
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class ExploreRecipesIT {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private CarbonaraShowcaseSeeder seeder;

    @Autowired
    private JdbcClient jdbcClient;

    private static boolean initialized = false;

    @BeforeAll
    void cleanBefore() {
        jdbcClient
                .sql("TRUNCATE TABLE commits, branches, repositories, refresh_tokens, users CASCADE")
                .update();
    }

    @AfterAll
    void cleanAfter() {
        jdbcClient
                .sql("TRUNCATE TABLE commits, branches, repositories, refresh_tokens, users CASCADE")
                .update();
    }

    @BeforeEach
    void setUp() throws Exception {
        if (!initialized) {
            seeder.seed();

            // Authenticate as oscar to create a PRIVATE recipe
            String loginJson = """
                    {
                        "handle": "oscar",
                        "password": "CarbonaraSecret123!"
                    }
                    """;

            MvcResult loginResult = mockMvc.perform(post("/api/v1/auth/login")
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(loginJson))
                    .andExpect(status().isOk())
                    .andReturn();

            String token = JsonPath.read(loginResult.getResponse().getContentAsString(), "$.accessToken");

            // Create a PRIVATE recipe "Secret Family Sauce"
            String createPrivateRecipeJson = """
                    {
                        "name": "Secret Family Sauce",
                        "description": "Top secret recipe that should never be publicly discoverable",
                        "visibility": "PRIVATE",
                        "initialCommitMessage": "Initial private recipe",
                        "initialSnapshot": {
                            "ingredients": [
                                {
                                    "name": "San Marzano Tomatoes",
                                    "slug": "tomatoes",
                                    "quantity": { "amount": 500, "unit": "g" },
                                    "anchor": true
                                }
                            ],
                            "steps": [
                                {
                                    "id": "step-simmer",
                                    "stepNumber": 1,
                                    "instruction": "Simmer gently for 40 minutes"
                                }
                            ],
                            "metadata": {
                                "servings": 4,
                                "prepTimeMinutes": 5,
                                "cookTimeMinutes": 40,
                                "difficulty": "EASY"
                            }
                        }
                    }
                    """;

            mockMvc.perform(post("/api/v1/recipes")
                            .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(createPrivateRecipeJson))
                    .andExpect(status().isCreated());

            initialized = true;
        }
    }

    @Test
    @Order(1)
    @DisplayName("Public recipes appear in explore while PRIVATE recipes never appear")
    void exploreFilteringAndVisibility() throws Exception {
        mockMvc.perform(get("/api/v1/explore/recipes"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[*].name", hasItem("Carbonara Clásica")))
                .andExpect(jsonPath("$.items[*].name", hasItem("Cacio e Pepe")))
                .andExpect(jsonPath("$.items[*].name", not(hasItem("Secret Family Sauce"))))
                .andExpect(jsonPath("$.items[*].visibility", not(hasItem("PRIVATE"))));
    }

    @Test
    @Order(2)
    @DisplayName("Search query (?q=) performs case-insensitive filter on name, slug, and owner handle")
    void searchQueryFilters() throws Exception {
        // Query "carbonara" matches only "Carbonara Clásica"
        mockMvc.perform(get("/api/v1/explore/recipes").queryParam("q", "carbonara"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items", hasSize(1)))
                .andExpect(jsonPath("$.items[0].name", is("Carbonara Clásica")))
                .andExpect(jsonPath("$.items[0].slug", is("carbonara-clasica")));

        // Query "oscar" matches both public recipes by oscar, but NOT the private recipe
        mockMvc.perform(get("/api/v1/explore/recipes").queryParam("q", "oscar"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[*].name", hasItem("Carbonara Clásica")))
                .andExpect(jsonPath("$.items[*].name", hasItem("Cacio e Pepe")))
                .andExpect(jsonPath("$.items[*].name", not(hasItem("Secret Family Sauce"))));

        // Non-matching query returns empty list
        mockMvc.perform(get("/api/v1/explore/recipes").queryParam("q", "nonexistent-recipe"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items", hasSize(0)))
                .andExpect(jsonPath("$.hasMore", is(false)));
    }

    @Test
    @Order(3)
    @DisplayName("Cursor pagination over explore results yields distinct contiguous pages")
    void cursorPagination() throws Exception {
        // Page 1 with limit = 1
        MvcResult page1Result = mockMvc.perform(get("/api/v1/explore/recipes").queryParam("limit", "1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items", hasSize(1)))
                .andExpect(jsonPath("$.hasMore", is(true)))
                .andReturn();

        String page1Json = page1Result.getResponse().getContentAsString();
        String recipe1Id = JsonPath.read(page1Json, "$.items[0].id");
        String recipe1Name = JsonPath.read(page1Json, "$.items[0].name");
        String nextCursor = JsonPath.read(page1Json, "$.nextCursor");

        assertThat(nextCursor).isNotBlank();

        // Page 2 with limit = 1 and cursor from page 1
        MvcResult page2Result = mockMvc.perform(
                        get("/api/v1/explore/recipes").queryParam("limit", "1").queryParam("cursor", nextCursor))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items", hasSize(1)))
                .andReturn();

        String page2Json = page2Result.getResponse().getContentAsString();
        String recipe2Id = JsonPath.read(page2Json, "$.items[0].id");
        String recipe2Name = JsonPath.read(page2Json, "$.items[0].name");

        assertThat(recipe2Id).isNotEqualTo(recipe1Id);
        assertThat(recipe2Name).isNotEqualTo(recipe1Name);
    }
}
