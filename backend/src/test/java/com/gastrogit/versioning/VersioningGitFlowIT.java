package com.gastrogit.versioning;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.notNullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.gastrogit.TestcontainersConfiguration;
import com.jayway.jsonpath.JsonPath;
import java.util.UUID;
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
class VersioningGitFlowIT {

    private static final String OWNER_HANDLE = "oscar-gitflow";
    private static final String MARIO_HANDLE = "mario-gitflow";
    private static final String RECIPE_SLUG = "carbonara-gitflow";

    private static String oscarToken;
    private static String marioToken;
    private static UUID c1Id;
    private static String c1Hash;
    private static UUID c2Id;
    private static String c2Hash;
    private static UUID c3Id;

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

    private String carbonaraSnapshotJson(int guancialeGrams, boolean extraPepper) {
        String step3 = extraPepper ? """
                {
                    "id": "step-3",
                    "stepNumber": 3,
                    "instruction": "Toast extra black pepper in a dry pan, toss pasta, and mantecare.",
                    "durationSeconds": 600,
                    "temperature": {
                        "degrees": 65,
                        "unit": "C"
                    }
                }
                """ : """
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
                """;

        return """
                {
                    "ingredients": [
                        {
                            "name": "Guanciale",
                            "slug": "guanciale",
                            "quantity": { "amount": %d, "unit": "g" },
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
                        %s
                    ],
                    "metadata": {
                        "servings": 4,
                        "prepTimeMinutes": 15,
                        "cookTimeMinutes": 15,
                        "difficulty": "MEDIUM",
                        "notes": "Tradizionale ricetta romana"
                    }
                }
                """.formatted(guancialeGrams, step3);
    }

    @Test
    @Order(1)
    @DisplayName("1. Register users and create recipe with root commit c1 on main")
    void test1_createRecipeAndRootCommit() throws Exception {
        oscarToken = registerOrAuthenticate(OWNER_HANDLE, "Oscar GitFlow", "Password123!");
        marioToken = registerOrAuthenticate(MARIO_HANDLE, "Mario Chef", "Password123!");

        String recipeJson = """
                {
                    "name": "Carbonara GitFlow",
                    "visibility": "PUBLIC",
                    "description": "GitFlow test recipe",
                    "initialCommitMessage": "Initial commit (c1)",
                    "initialSnapshot": %s
                }
                """.formatted(carbonaraSnapshotJson(150, false));

        MvcResult result = mockMvc.perform(post("/api/v1/recipes")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(recipeJson))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.slug", is(RECIPE_SLUG)))
                .andExpect(jsonPath("$.defaultBranchName", is("main")))
                .andExpect(jsonPath("$.headCommit.id", notNullValue()))
                .andExpect(jsonPath("$.headCommit.commitHash", notNullValue()))
                .andReturn();

        String responseBody = result.getResponse().getContentAsString();
        c1Id = UUID.fromString(JsonPath.read(responseBody, "$.headCommit.id"));
        c1Hash = JsonPath.read(responseBody, "$.headCommit.commitHash");

        assertThat(c1Id).isNotNull();
        assertThat(c1Hash).hasSize(64);
    }

    @Test
    @Order(2)
    @DisplayName("2. Create child commit c2 on main: increases guanciale to 200g, fast-forwards main")
    void test2_createCommitOnMain() throws Exception {
        String commitJson = """
                {
                    "expectedHeadCommitId": "%s",
                    "message": "Increase guanciale to 200g (c2)",
                    "snapshot": %s
                }
                """.formatted(c1Id, carbonaraSnapshotJson(200, false));

        MvcResult result = mockMvc.perform(post(
                                "/api/v1/recipes/{ownerHandle}/{recipeSlug}/branches/{branchName}/commits",
                                OWNER_HANDLE,
                                RECIPE_SLUG,
                                "main")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(commitJson))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.parentId", is(c1Id.toString())))
                .andExpect(jsonPath("$.message", is("Increase guanciale to 200g (c2)")))
                .andExpect(jsonPath("$.commitHash", notNullValue()))
                .andReturn();

        String responseBody = result.getResponse().getContentAsString();
        c2Id = UUID.fromString(JsonPath.read(responseBody, "$.id"));
        c2Hash = JsonPath.read(responseBody, "$.commitHash");

        assertThat(c2Id).isNotEqualTo(c1Id);
        assertThat(c2Hash).isNotEqualTo(c1Hash).hasSize(64);

        // Verify recipe head is now c2
        mockMvc.perform(get("/api/v1/recipes/{ownerHandle}/{recipeSlug}", OWNER_HANDLE, RECIPE_SLUG))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.headCommit.id", is(c2Id.toString())))
                .andExpect(jsonPath("$.headCommit.commitHash", is(c2Hash)));
    }

    @Test
    @Order(3)
    @DisplayName("3. Reject commit with stale expectedHeadCommitId (409 NON_FAST_FORWARD)")
    void test3_rejectStaleCommit() throws Exception {
        // Stale expectedHeadCommitId: c1Id instead of c2Id
        String staleCommitJson = """
                {
                    "expectedHeadCommitId": "%s",
                    "message": "Concurrent conflicting change",
                    "snapshot": %s
                }
                """.formatted(c1Id, carbonaraSnapshotJson(220, false));

        mockMvc.perform(post(
                                "/api/v1/recipes/{ownerHandle}/{recipeSlug}/branches/{branchName}/commits",
                                OWNER_HANDLE,
                                RECIPE_SLUG,
                                "main")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(staleCommitJson))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.errorCode", is("NON_FAST_FORWARD")));
    }

    @Test
    @Order(4)
    @DisplayName("4. Create branch exp/more-pepper from c1 and commit c3 on it")
    void test4_createBranchAndCommitOnNewBranch() throws Exception {
        String branchJson = """
                {
                    "name": "exp/more-pepper",
                    "sourceCommitId": "%s"
                }
                """.formatted(c1Id);

        mockMvc.perform(post("/api/v1/recipes/{ownerHandle}/{recipeSlug}/branches", OWNER_HANDLE, RECIPE_SLUG)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(branchJson))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.name", is("exp/more-pepper")))
                .andExpect(jsonPath("$.headCommitId", is(c1Id.toString())));

        // Commit c3 on exp/more-pepper via canonical endpoint with branchName in body
        String commitJson = """
                {
                    "branchName": "exp/more-pepper",
                    "expectedHeadCommitId": "%s",
                    "message": "Toast black pepper (c3)",
                    "snapshot": %s
                }
                """.formatted(c1Id, carbonaraSnapshotJson(150, true));

        MvcResult result = mockMvc.perform(
                        post("/api/v1/recipes/{ownerHandle}/{recipeSlug}/commits", OWNER_HANDLE, RECIPE_SLUG)
                                .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                                .contentType(MediaType.APPLICATION_JSON)
                                .content(commitJson))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.parentId", is(c1Id.toString())))
                .andExpect(jsonPath("$.message", is("Toast black pepper (c3)")))
                .andReturn();

        c3Id = UUID.fromString(JsonPath.read(result.getResponse().getContentAsString(), "$.id"));
        assertThat(c3Id).isNotEqualTo(c1Id).isNotEqualTo(c2Id);
    }

    @Test
    @Order(5)
    @DisplayName("5. Content-addressed commit reuse: branch with identical parent & snapshot reuses c2")
    void test5_contentAddressedCommitReuse() throws Exception {
        // Create exp/guanciale-test from c1
        String branchJson = """
                {
                    "name": "exp/guanciale-test",
                    "sourceCommitId": "%s"
                }
                """.formatted(c1Id);

        mockMvc.perform(post("/api/v1/recipes/{ownerHandle}/{recipeSlug}/branches", OWNER_HANDLE, RECIPE_SLUG)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(branchJson))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.name", is("exp/guanciale-test")))
                .andExpect(jsonPath("$.headCommitId", is(c1Id.toString())));

        // Commit exact same snapshot as c2 (parent is c1, guanciale 200g, no extra pepper)
        // Message is different, but content addressing is defined by (parentId + mergeParentId + snapshotHash)
        String reuseCommitJson = """
                {
                    "branchName": "exp/guanciale-test",
                    "expectedHeadCommitId": "%s",
                    "message": "Alternative experiment with 200g guanciale",
                    "snapshot": %s
                }
                """.formatted(c1Id, carbonaraSnapshotJson(200, false));

        MvcResult result = mockMvc.perform(
                        post("/api/v1/recipes/{ownerHandle}/{recipeSlug}/commits", OWNER_HANDLE, RECIPE_SLUG)
                                .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                                .contentType(MediaType.APPLICATION_JSON)
                                .content(reuseCommitJson))
                .andExpect(status().isCreated())
                // Must reuse c2's ID and Hash!
                .andExpect(jsonPath("$.id", is(c2Id.toString())))
                .andExpect(jsonPath("$.commitHash", is(c2Hash)))
                .andReturn();

        // Verify exp/guanciale-test branch head is advanced to c2Id
        mockMvc.perform(get("/api/v1/recipes/{ownerHandle}/{recipeSlug}/branches", OWNER_HANDLE, RECIPE_SLUG))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[?(@.name == 'exp/guanciale-test')].headCommitId", hasItem(c2Id.toString())));
    }

    @Test
    @Order(6)
    @DisplayName("6. GET commit by 64-char hex hash and by UUID reference")
    void test6_getCommitByHashAndId() throws Exception {
        // By hash
        mockMvc.perform(get(
                        "/api/v1/recipes/{ownerHandle}/{recipeSlug}/commits/{commitRef}",
                        OWNER_HANDLE,
                        RECIPE_SLUG,
                        c2Hash))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id", is(c2Id.toString())))
                .andExpect(jsonPath("$.commitHash", is(c2Hash)))
                .andExpect(jsonPath("$.snapshot.ingredients[?(@.slug == 'guanciale')].quantity.amount", hasItem(200)));

        // By UUID
        mockMvc.perform(get(
                        "/api/v1/recipes/{ownerHandle}/{recipeSlug}/commits/{commitRef}",
                        OWNER_HANDLE,
                        RECIPE_SLUG,
                        c2Id.toString()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id", is(c2Id.toString())))
                .andExpect(jsonPath("$.commitHash", is(c2Hash)));
    }

    @Test
    @Order(7)
    @DisplayName("7. GET recipe history: firstParentOnly returns [c2, c1] and all branches")
    void test7_getRecipeHistory() throws Exception {
        mockMvc.perform(get("/api/v1/recipes/{ownerHandle}/{recipeSlug}/history", OWNER_HANDLE, RECIPE_SLUG)
                        .param("branch", "main")
                        .param("firstParentOnly", "true")
                        .param("limit", "10"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.commits", hasSize(2)))
                .andExpect(jsonPath("$.commits[0].id", is(c2Id.toString())))
                .andExpect(jsonPath("$.commits[1].id", is(c1Id.toString())))
                .andExpect(jsonPath("$.branches[?(@.name == 'main')]", notNullValue()))
                .andExpect(jsonPath("$.branches[?(@.name == 'exp/more-pepper')]", notNullValue()))
                .andExpect(jsonPath("$.branches[?(@.name == 'exp/guanciale-test')]", notNullValue()))
                .andExpect(jsonPath("$.hasMore", is(false)));
    }

    @Test
    @Order(8)
    @DisplayName("8. Branch list and delete: guard default branch, allow deleting feature branch")
    void test8_branchListAndDelete() throws Exception {
        // Attempt to delete default branch 'main' -> 400 VALIDATION_ERROR
        mockMvc.perform(delete("/api/v1/recipes/{ownerHandle}/{recipeSlug}/branches", OWNER_HANDLE, RECIPE_SLUG)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .param("name", "main"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errorCode", is("VALIDATION_ERROR")));

        // Delete exp/guanciale-test -> 204 No Content
        mockMvc.perform(delete("/api/v1/recipes/{ownerHandle}/{recipeSlug}/branches", OWNER_HANDLE, RECIPE_SLUG)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .param("name", "exp/guanciale-test"))
                .andExpect(status().isNoContent());

        // Verify exp/guanciale-test is gone
        mockMvc.perform(get("/api/v1/recipes/{ownerHandle}/{recipeSlug}/branches", OWNER_HANDLE, RECIPE_SLUG))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[?(@.name == 'exp/guanciale-test')]", hasSize(0)))
                .andExpect(jsonPath("$[?(@.name == 'main')]", hasSize(1)))
                .andExpect(jsonPath("$[?(@.name == 'exp/more-pepper')]", hasSize(1)));
    }

    @Test
    @Order(9)
    @DisplayName("9. Unauthorized access control: non-owner Mario cannot mutate branches or commits")
    void test9_unauthorizedMutationsRejected() throws Exception {
        // Mario tries to commit on Oscar's recipe -> 403
        String commitJson = """
                {
                    "expectedHeadCommitId": "%s",
                    "message": "Mario unauthorized commit",
                    "snapshot": %s
                }
                """.formatted(c2Id, carbonaraSnapshotJson(300, false));

        mockMvc.perform(post(
                                "/api/v1/recipes/{ownerHandle}/{recipeSlug}/branches/{branchName}/commits",
                                OWNER_HANDLE,
                                RECIPE_SLUG,
                                "main")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(commitJson))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.errorCode", is("ACCESS_DENIED")));

        // Mario tries to create branch on Oscar's recipe -> 403
        String branchJson = """
                {
                    "name": "mario-hack",
                    "sourceCommitId": "%s"
                }
                """.formatted(c2Id);

        mockMvc.perform(post("/api/v1/recipes/{ownerHandle}/{recipeSlug}/branches", OWNER_HANDLE, RECIPE_SLUG)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(branchJson))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.errorCode", is("ACCESS_DENIED")));

        // Mario tries to delete branch on Oscar's recipe -> 403
        mockMvc.perform(delete("/api/v1/recipes/{ownerHandle}/{recipeSlug}/branches", OWNER_HANDLE, RECIPE_SLUG)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                        .param("name", "exp/more-pepper"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.errorCode", is("ACCESS_DENIED")));
    }
}
