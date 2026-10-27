package com.gastrogit.versioning;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.matchesPattern;
import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.notNullValue;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.gastrogit.TestcontainersConfiguration;
import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.MethodOrderer;
import org.junit.jupiter.api.Order;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestMethodOrder;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration.class)
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class RecipesApiIT {

    private static String oscarToken;
    private static String marioToken;

    @Autowired
    private MockMvc mockMvc;

    private String registerOrAuthenticate(String handle, String displayName, String password) throws Exception {
        String registerJson = """
                {
                    "handle": "%s",
                    "displayName": "%s",
                    "password": "%s"
                }
                """.formatted(handle, displayName, password);

        MvcResult result = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registerJson))
                .andReturn();

        if (result.getResponse().getStatus() == 201) {
            return JsonPath.read(result.getResponse().getContentAsString(), "$.accessToken");
        }

        String loginJson = """
                {
                    "handle": "%s",
                    "password": "%s"
                }
                """.formatted(handle, password);

        MvcResult loginResult = mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(loginJson))
                .andExpect(status().isOk())
                .andReturn();

        return JsonPath.read(loginResult.getResponse().getContentAsString(), "$.accessToken");
    }

    private String createCarbonaraSnapshotJson() {
        return """
                {
                    "ingredients": [
                        {
                            "name": "Guanciale",
                            "slug": "guanciale",
                            "quantity": { "amount": 150, "unit": "g" },
                            "anchor": true,
                            "optional": false
                        },
                        {
                            "name": "Spaghetti",
                            "slug": "spaghetti",
                            "quantity": { "amount": 320, "unit": "g" },
                            "anchor": false,
                            "optional": false
                        },
                        {
                            "name": "Tuorli d'uovo",
                            "slug": "tuorli-duovo",
                            "quantity": { "amount": 4, "unit": "unit" },
                            "anchor": false,
                            "optional": false
                        },
                        {
                            "name": "Pecorino Romano",
                            "slug": "pecorino-romano",
                            "quantity": { "amount": 50, "unit": "g" },
                            "anchor": false,
                            "optional": false
                        },
                        {
                            "name": "Pepe nero",
                            "slug": "pepe-nero",
                            "quantity": { "unit": "to_taste" },
                            "anchor": false,
                            "optional": false
                        }
                    ],
                    "steps": [
                        {
                            "id": "step-1",
                            "stepNumber": 1,
                            "instruction": "Tagliare il guanciale a listarelle.",
                            "durationSeconds": 300
                        },
                        {
                            "id": "step-2",
                            "stepNumber": 2,
                            "instruction": "Rassodare i tuorli con il pecorino.",
                            "durationSeconds": 180
                        },
                        {
                            "id": "step-3",
                            "stepNumber": 3,
                            "instruction": "Cuocere la pasta e mantecare a fuoco spento.",
                            "durationSeconds": 600,
                            "temperature": {
                                "degrees": 65,
                                "unit": "C"
                            }
                        }
                    ],
                    "metadata": {
                        "servings": 4,
                        "prepTimeMinutes": 15,
                        "cookTimeMinutes": 15,
                        "difficulty": "MEDIUM",
                        "notes": "Tradizionale ricetta romana senza panna"
                    }
                }
                """;
    }

    private String createRecipeJson(String name, String visibility, String description, String commitMessage) {
        return """
                {
                    "name": "%s",
                    "visibility": "%s",
                    "description": "%s",
                    "initialCommitMessage": "%s",
                    "initialSnapshot": %s
                }
                """.formatted(name, visibility, description, commitMessage, createCarbonaraSnapshotJson());
    }

    @Test
    @Order(1)
    @DisplayName("1. POST /api/v1/recipes creates recipe, root commit, and main branch")
    void testCreateRecipe() throws Exception {
        oscarToken = registerOrAuthenticate("oscar", "Oscar Álvarez", "CarbonaraSecret123!");

        String recipeJson =
                createRecipeJson("Carbonara Clásica", "PUBLIC", "Auténtica pasta carbonara romana.", "Initial recipe");

        MvcResult result = mockMvc.perform(post("/api/v1/recipes")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(recipeJson))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.slug", is("carbonara-clasica")))
                .andExpect(jsonPath("$.defaultBranchName", is("main")))
                .andExpect(jsonPath("$.visibility", is("PUBLIC")))
                .andExpect(jsonPath("$.ownerHandle", is("oscar")))
                .andExpect(jsonPath("$.headCommit.commitHash", matchesPattern("^[0-9a-f]{64}$")))
                .andExpect(jsonPath("$.headCommit.message", is("Initial recipe")))
                .andReturn();

        String body = result.getResponse().getContentAsString();
        String commitHash = JsonPath.read(body, "$.headCommit.commitHash");
        assertThat(commitHash).hasSize(64);
    }

    @Test
    @Order(2)
    @DisplayName("2. Duplicate slug yields 409 Conflict with RESOURCE_CONFLICT")
    void testDuplicateSlugConflict() throws Exception {
        if (oscarToken == null) {
            oscarToken = registerOrAuthenticate("oscar", "Oscar Álvarez", "CarbonaraSecret123!");
        }

        String duplicateRecipeJson =
                createRecipeJson("Carbonara Clasica", "PUBLIC", "Duplicate carbonara attempt", "Initial recipe");

        mockMvc.perform(post("/api/v1/recipes")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(duplicateRecipeJson))
                .andExpect(status().isConflict())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(409)))
                .andExpect(jsonPath("$.errorCode", is("RESOURCE_CONFLICT")));
    }

    @Test
    @Order(3)
    @DisplayName("3. Get & Visibility: Anonymous, owner switch to PRIVATE, forbidden checks")
    void testGetAndVisibilityFlow() throws Exception {
        if (oscarToken == null) {
            oscarToken = registerOrAuthenticate("oscar", "Oscar Álvarez", "CarbonaraSecret123!");
        }

        // Anonymous GET returns 200 OK
        mockMvc.perform(get("/api/v1/recipes/oscar/carbonara-clasica"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.slug", is("carbonara-clasica")))
                .andExpect(jsonPath("$.visibility", is("PUBLIC")));

        // Register chef mario
        marioToken = registerOrAuthenticate("mario", "Mario Rossi", "MammaMia123!");

        // Owner Oscar switches visibility to PRIVATE
        String patchJson = """
                {
                    "visibility": "PRIVATE"
                }
                """;
        mockMvc.perform(patch("/api/v1/recipes/oscar/carbonara-clasica/visibility")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(patchJson))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.slug", is("carbonara-clasica")))
                .andExpect(jsonPath("$.visibility", is("PRIVATE")));

        // Anonymous GET returns 403 Forbidden with ACCESS_DENIED
        mockMvc.perform(get("/api/v1/recipes/oscar/carbonara-clasica"))
                .andExpect(status().isForbidden())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(403)))
                .andExpect(jsonPath("$.errorCode", is("ACCESS_DENIED")));

        // Mario calls GET returns 403 Forbidden with ACCESS_DENIED
        mockMvc.perform(get("/api/v1/recipes/oscar/carbonara-clasica")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken))
                .andExpect(status().isForbidden())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(403)))
                .andExpect(jsonPath("$.errorCode", is("ACCESS_DENIED")));

        // Oscar calls GET returns 200 OK
        mockMvc.perform(get("/api/v1/recipes/oscar/carbonara-clasica")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.slug", is("carbonara-clasica")))
                .andExpect(jsonPath("$.visibility", is("PRIVATE")));
    }

    @Test
    @Order(4)
    @DisplayName("4. Cursor pagination: listMyRecipes and listUserRecipes visibility filtering")
    void testCursorPaginationFlow() throws Exception {
        if (oscarToken == null) {
            oscarToken = registerOrAuthenticate("oscar", "Oscar Álvarez", "CarbonaraSecret123!");
        }
        if (marioToken == null) {
            marioToken = registerOrAuthenticate("mario", "Mario Rossi", "MammaMia123!");
        }

        // Oscar creates 2 more recipes: "Pasta alla Gricia" (PUBLIC) and "Bucatini all'Amatriciana" (PUBLIC)
        String griciaJson =
                createRecipeJson("Pasta alla Gricia", "PUBLIC", "Pasta alla gricia tradizionale", "Initial recipe");
        mockMvc.perform(post("/api/v1/recipes")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(griciaJson))
                .andExpect(status().isCreated());

        String amatricianaJson = createRecipeJson(
                "Bucatini all'Amatriciana",
                "PUBLIC",
                "Bucatini all'amatriciana con pomodoro e guanciale",
                "Initial recipe");
        mockMvc.perform(post("/api/v1/recipes")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(amatricianaJson))
                .andExpect(status().isCreated());

        // Oscar calls GET /api/v1/recipes?limit=2
        MvcResult page1Result = mockMvc.perform(get("/api/v1/recipes")
                        .param("limit", "2")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items", hasSize(2)))
                .andExpect(jsonPath("$.hasMore", is(true)))
                .andExpect(jsonPath("$.nextCursor", notNullValue()))
                .andReturn();

        String page1Body = page1Result.getResponse().getContentAsString();
        String nextCursor = JsonPath.read(page1Body, "$.nextCursor");
        assertThat(nextCursor).isNotBlank();

        // Oscar calls GET /api/v1/recipes?cursor={nextCursor}&limit=2
        mockMvc.perform(get("/api/v1/recipes")
                        .param("cursor", nextCursor)
                        .param("limit", "2")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items", hasSize(1)))
                .andExpect(jsonPath("$.hasMore", is(false)))
                .andExpect(jsonPath("$.nextCursor", nullValue()));

        // Mario calls GET /api/v1/users/oscar/recipes -> returns only public recipes (2 items)
        mockMvc.perform(get("/api/v1/users/oscar/recipes").header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items", hasSize(2)))
                .andExpect(jsonPath("$.items[*].slug", not(hasItem("carbonara-clasica"))));

        // Oscar calls GET /api/v1/users/oscar/recipes -> returns all 3 recipes (public and private)
        mockMvc.perform(get("/api/v1/users/oscar/recipes").header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items", hasSize(3)))
                .andExpect(jsonPath("$.items[*].slug", hasItem("carbonara-clasica")));
    }

    @Test
    @Order(5)
    @DisplayName("5. Delete: non-owner forbidden, owner succeeds, subsequent lookup 404")
    void testDeleteRecipeFlow() throws Exception {
        if (oscarToken == null) {
            oscarToken = registerOrAuthenticate("oscar", "Oscar Álvarez", "CarbonaraSecret123!");
        }
        if (marioToken == null) {
            marioToken = registerOrAuthenticate("mario", "Mario Rossi", "MammaMia123!");
        }

        // Non-owner Mario attempts DELETE -> 403 Forbidden
        mockMvc.perform(delete("/api/v1/recipes/oscar/carbonara-clasica")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken))
                .andExpect(status().isForbidden())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(403)))
                .andExpect(jsonPath("$.errorCode", is("ACCESS_DENIED")));

        // Owner Oscar deletes -> 204 No Content
        mockMvc.perform(delete("/api/v1/recipes/oscar/carbonara-clasica")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken))
                .andExpect(status().isNoContent());

        // Oscar calls GET -> 404 Not Found with RESOURCE_NOT_FOUND
        mockMvc.perform(get("/api/v1/recipes/oscar/carbonara-clasica")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken))
                .andExpect(status().isNotFound())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(404)))
                .andExpect(jsonPath("$.errorCode", is("RESOURCE_NOT_FOUND")));
    }
}
