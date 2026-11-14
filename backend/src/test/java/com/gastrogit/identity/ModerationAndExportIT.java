package com.gastrogit.identity;

import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.gastrogit.TestcontainersConfiguration;
import com.gastrogit.discovery.infrastructure.config.CarbonaraShowcaseSeeder;
import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestInstance;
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
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class ModerationAndExportIT {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private CarbonaraShowcaseSeeder seeder;

    @Autowired
    private JdbcClient jdbcClient;

    private String oscarToken;
    private String marioToken;

    @BeforeAll
    void setUp() throws Exception {
        cleanDatabase();
        seeder.seed();

        oscarToken = login("oscar", "CarbonaraSecret123!");
        marioToken = registerAndGetToken("mario", "Chef Mario", "MarioSecret123!");
    }

    @AfterAll
    void tearDown() {
        cleanDatabase();
    }

    private void cleanDatabase() {
        jdbcClient
                .sql(
                        "TRUNCATE TABLE content_reports, user_blocks, commits, branches, repositories, refresh_tokens, users CASCADE")
                .update();
    }

    private String login(String handle, String password) throws Exception {
        String body = """
                {
                    "handle": "%s",
                    "password": "%s"
                }
                """.formatted(handle, password);
        MvcResult result = mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isOk())
                .andReturn();
        return JsonPath.read(result.getResponse().getContentAsString(), "$.accessToken");
    }

    private String registerAndGetToken(String handle, String displayName, String password) throws Exception {
        String body = """
                {
                    "handle": "%s",
                    "displayName": "%s",
                    "password": "%s"
                }
                """.formatted(handle, displayName, password);
        MvcResult result = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isCreated())
                .andReturn();
        return JsonPath.read(result.getResponse().getContentAsString(), "$.accessToken");
    }

    @Test
    @DisplayName("GET /api/v1/meta/client-policy is public and returns version policy")
    void clientPolicyIsPublic() throws Exception {
        mockMvc.perform(get("/api/v1/meta/client-policy"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.apiVersion", is("1.0.0")))
                .andExpect(jsonPath("$.minSupportedAppVersion", is("0.0.1")))
                .andExpect(jsonPath("$.latestAppVersion", is("1.0.0")));
    }

    @Test
    @DisplayName("POST /api/v1/reports creates report and validates OTHER details and recipe visibility")
    void reportRecipeLifecycle() throws Exception {
        String validReport = """
                {
                    "ownerHandle": "oscar",
                    "recipeSlug": "carbonara-clasica",
                    "reason": "INAPPROPRIATE",
                    "details": "Misleading ingredients"
                }
                """;
        mockMvc.perform(post("/api/v1/reports")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(validReport))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.ownerHandle", is("oscar")))
                .andExpect(jsonPath("$.recipeSlug", is("carbonara-clasica")))
                .andExpect(jsonPath("$.reason", is("INAPPROPRIATE")))
                .andExpect(jsonPath("$.status", is("OPEN")));

        String missingOtherDetails = """
                {
                    "ownerHandle": "oscar",
                    "recipeSlug": "carbonara-clasica",
                    "reason": "OTHER",
                    "details": "   "
                }
                """;
        mockMvc.perform(post("/api/v1/reports")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(missingOtherDetails))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errorCode", is("VALIDATION_ERROR")));

        String missingRecipe = """
                {
                    "ownerHandle": "oscar",
                    "recipeSlug": "does-not-exist",
                    "reason": "SPAM"
                }
                """;
        mockMvc.perform(post("/api/v1/reports")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(missingRecipe))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.errorCode", is("RESOURCE_NOT_FOUND")));
    }

    @Test
    @DisplayName("Blocking a chef hides their recipes from explore feed and unblocking restores them")
    void blockChefFiltersExploreFeed() throws Exception {
        mockMvc.perform(put("/api/v1/users/me/blocks/oscar").header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken))
                .andExpect(status().isNoContent());

        mockMvc.perform(get("/api/v1/users/me/blocks").header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].handle", is("oscar")));

        mockMvc.perform(get("/api/v1/explore/recipes").header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[*].ownerHandle", not(hasItem("oscar"))));

        mockMvc.perform(get("/api/v1/explore/recipes"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[*].ownerHandle", hasItem("oscar")));

        mockMvc.perform(delete("/api/v1/users/me/blocks/oscar")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken))
                .andExpect(status().isNoContent());

        mockMvc.perform(get("/api/v1/explore/recipes").header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[*].ownerHandle", hasItem("oscar")));
    }

    @Test
    @DisplayName("GET /api/v1/users/me/export returns complete GDPR archive for authenticated user")
    void exportMyDataReturnsCompleteArchive() throws Exception {
        mockMvc.perform(get("/api/v1/users/me/export").header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.user.handle", is("oscar")))
                .andExpect(jsonPath("$.recipes[*].slug", hasItem("carbonara-clasica")))
                .andExpect(jsonPath("$.recipes[0].branches[*].name", hasItem("main")))
                .andExpect(jsonPath("$.recipes[0].commits").isArray());
    }
}
