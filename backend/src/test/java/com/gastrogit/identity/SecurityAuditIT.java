package com.gastrogit.identity;

import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.greaterThanOrEqualTo;
import static org.hamcrest.Matchers.is;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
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
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration.class)
@TestPropertySource(properties = "gastrogit.security.rate-limit.enabled=true")
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class SecurityAuditIT {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private CarbonaraShowcaseSeeder seeder;

    @Autowired
    private JdbcClient jdbcClient;

    private String oscarToken;
    private String marioToken;
    private String oscarPrivateSlug;
    private String oscarPrivateCommitHash;

    @BeforeAll
    void setUp() throws Exception {
        cleanDatabase();
        seeder.seed();

        oscarToken = login("oscar", "CarbonaraSecret123!", "198.51.100.1");
        marioToken = registerAndGetToken("mario", "Chef Mario", "MarioSecret123!", "198.51.100.2");

        // Create a PRIVATE recipe owned by oscar so we can audit private read denials
        String privateRecipeBody = """
                {
                    "name": "Secret Truffle Risotto",
                    "description": "Private family recipe",
                    "visibility": "PRIVATE",
                    "initialCommitMessage": "Initial private commit",
                    "initialSnapshot": {
                        "ingredients": [
                            {
                                "name": "Carnaroli rice",
                                "slug": "carnaroli-rice",
                                "quantity": {"amount": 320, "unit": "g"},
                                "anchor": true,
                                "optional": false
                            }
                        ],
                        "steps": [
                            {
                                "id": "step-1",
                                "stepNumber": 1,
                                "instruction": "Toast the rice gently.",
                                "durationSeconds": 180
                            }
                        ],
                        "metadata": {
                            "servings": 4,
                            "prepTimeMinutes": 10,
                            "cookTimeMinutes": 20,
                            "difficulty": "MEDIUM"
                        }
                    }
                }
                """;
        MvcResult result = mockMvc.perform(post("/api/v1/recipes")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarToken)
                        .header("X-Forwarded-For", "198.51.100.1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(privateRecipeBody))
                .andExpect(status().isCreated())
                .andReturn();
        String responseJson = result.getResponse().getContentAsString();
        oscarPrivateSlug = JsonPath.read(responseJson, "$.slug");
        oscarPrivateCommitHash = JsonPath.read(responseJson, "$.headCommit.commitHash");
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

    private String login(String handle, String password, String clientIp) throws Exception {
        String body = """
                {
                    "handle": "%s",
                    "password": "%s"
                }
                """.formatted(handle, password);
        MvcResult result = mockMvc.perform(post("/api/v1/auth/login")
                        .header("X-Forwarded-For", clientIp)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isOk())
                .andReturn();
        return JsonPath.read(result.getResponse().getContentAsString(), "$.accessToken");
    }

    private String registerAndGetToken(String handle, String displayName, String password, String clientIp)
            throws Exception {
        String body = """
                {
                    "handle": "%s",
                    "displayName": "%s",
                    "password": "%s"
                }
                """.formatted(handle, displayName, password);
        MvcResult result = mockMvc.perform(post("/api/v1/auth/register")
                        .header("X-Forwarded-For", clientIp)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isCreated())
                .andReturn();
        return JsonPath.read(result.getResponse().getContentAsString(), "$.accessToken");
    }

    @Test
    @DisplayName("1. Rate limiting: > 15 auth requests per minute returns 429 Problem Details with Retry-After")
    void rateLimitEnforcedOnAuthEndpoint() throws Exception {
        String badLogin = """
                {
                    "handle": "oscar",
                    "password": "WrongPassword123!"
                }
                """;
        String dedicatedIp = "198.51.100.99";

        for (int i = 0; i < 15; i++) {
            mockMvc.perform(post("/api/v1/auth/login")
                            .header("X-Forwarded-For", dedicatedIp)
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(badLogin))
                    .andExpect(status().isUnauthorized());
        }

        mockMvc.perform(post("/api/v1/auth/login")
                        .header("X-Forwarded-For", dedicatedIp)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(badLogin))
                .andExpect(status().isTooManyRequests())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(header().exists(HttpHeaders.RETRY_AFTER))
                .andExpect(jsonPath("$.status", is(429)))
                .andExpect(jsonPath("$.errorCode", is("RATE_LIMIT_EXCEEDED")))
                .andExpect(jsonPath("$.retryAfterSeconds", greaterThanOrEqualTo(1)));
    }

    @Test
    @DisplayName("2. Security headers & CORS preflight expose Retry-After and X-Request-Id")
    void securityHeadersAndCorsAreConfigured() throws Exception {
        mockMvc.perform(get("/api/v1/meta/client-policy"))
                .andExpect(status().isOk())
                .andExpect(header().string("X-Content-Type-Options", "nosniff"))
                .andExpect(header().string("X-Frame-Options", "DENY"))
                .andExpect(header().string("Referrer-Policy", "strict-origin-when-cross-origin"))
                .andExpect(header().string("Permissions-Policy", "camera=(), microphone=(), geolocation=()"))
                .andExpect(header().string("Content-Security-Policy", "default-src 'none'; frame-ancestors 'none'"));

        mockMvc.perform(options("/api/v1/auth/login")
                        .header(HttpHeaders.ORIGIN, "http://localhost:3000")
                        .header(HttpHeaders.ACCESS_CONTROL_REQUEST_METHOD, "POST"))
                .andExpect(status().isOk())
                .andExpect(header().string(HttpHeaders.ACCESS_CONTROL_ALLOW_ORIGIN, "http://localhost:3000"))
                .andExpect(header().string(HttpHeaders.ACCESS_CONTROL_EXPOSE_HEADERS, containsString("Retry-After")))
                .andExpect(header().string(HttpHeaders.ACCESS_CONTROL_EXPOSE_HEADERS, containsString("X-Request-Id")));
    }

    @Test
    @DisplayName("3. Anonymous caller rejected with 401 AUTHENTICATION_FAILED on all protected endpoints")
    void anonymousCallerRejectedOnAllProtectedEndpoints() throws Exception {
        assertUnauthorized(mockMvc.perform(get("/api/v1/users/me")));
        assertUnauthorized(mockMvc.perform(delete("/api/v1/users/me")));
        assertUnauthorized(mockMvc.perform(get("/api/v1/users/me/export")));
        assertUnauthorized(mockMvc.perform(get("/api/v1/users/me/blocks")));
        assertUnauthorized(mockMvc.perform(put("/api/v1/users/me/blocks/oscar")));
        assertUnauthorized(mockMvc.perform(delete("/api/v1/users/me/blocks/oscar")));
        assertUnauthorized(mockMvc.perform(
                post("/api/v1/reports").contentType(MediaType.APPLICATION_JSON).content("{}")));
        assertUnauthorized(mockMvc.perform(
                post("/api/v1/recipes").contentType(MediaType.APPLICATION_JSON).content("{}")));
        assertUnauthorized(mockMvc.perform(get("/api/v1/recipes")));
        assertUnauthorized(mockMvc.perform(patch("/api/v1/recipes/oscar/carbonara/visibility")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"visibility\":\"PRIVATE\"}")));
        assertUnauthorized(mockMvc.perform(delete("/api/v1/recipes/oscar/carbonara")));
        assertUnauthorized(mockMvc.perform(post("/api/v1/recipes/oscar/carbonara/commits")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{}")));
        assertUnauthorized(mockMvc.perform(post("/api/v1/recipes/oscar/carbonara/branches")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{}")));
        assertUnauthorized(mockMvc.perform(
                delete("/api/v1/recipes/oscar/carbonara/branches").param("name", "test")));
    }

    @Test
    @DisplayName("4. Non-owner chef mario rejected with 403 ACCESS_DENIED on private reads and public mutations")
    void nonOwnerRejectedWithForbidden() throws Exception {
        String marioIp = "198.51.100.2";

        // Reading oscar's PRIVATE recipe, commit, branches, history
        assertForbidden(mockMvc.perform(get("/api/v1/recipes/oscar/" + oscarPrivateSlug)
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                .header("X-Forwarded-For", marioIp)));
        assertForbidden(
                mockMvc.perform(get("/api/v1/recipes/oscar/" + oscarPrivateSlug + "/commits/" + oscarPrivateCommitHash)
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                        .header("X-Forwarded-For", marioIp)));
        assertForbidden(mockMvc.perform(get("/api/v1/recipes/oscar/" + oscarPrivateSlug + "/branches")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                .header("X-Forwarded-For", marioIp)));
        assertForbidden(mockMvc.perform(get("/api/v1/recipes/oscar/" + oscarPrivateSlug + "/history")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                .header("X-Forwarded-For", marioIp)));

        // Mutating oscar's PUBLIC recipe (carbonara-clasica)
        assertForbidden(mockMvc.perform(patch("/api/v1/recipes/oscar/carbonara-clasica/visibility")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                .header("X-Forwarded-For", marioIp)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"visibility\":\"PRIVATE\"}")));
        assertForbidden(mockMvc.perform(delete("/api/v1/recipes/oscar/carbonara-clasica")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                .header("X-Forwarded-For", marioIp)));
        assertForbidden(mockMvc.perform(post("/api/v1/recipes/oscar/carbonara-clasica/commits")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                .header("X-Forwarded-For", marioIp)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {
                            "expectedHeadCommitId": "00000000-0000-0000-0000-000000000000",
                            "message": "Unauthorized edit",
                            "snapshot": {
                                "ingredients": [
                                    {
                                        "name": "Cream",
                                        "slug": "cream",
                                        "quantity": {"amount": 100, "unit": "ml"},
                                        "anchor": false,
                                        "optional": false
                                    }
                                ],
                                "steps": [
                                    {
                                        "id": "step-1",
                                        "stepNumber": 1,
                                        "instruction": "Pour cream.",
                                        "durationSeconds": 60
                                    }
                                ],
                                "metadata": {
                                    "servings": 2,
                                    "prepTimeMinutes": 5,
                                    "cookTimeMinutes": 5,
                                    "difficulty": "EASY"
                                }
                            }
                        }
                        """)));
        assertForbidden(mockMvc.perform(post("/api/v1/recipes/oscar/carbonara-clasica/branches")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                .header("X-Forwarded-For", marioIp)
                .contentType(MediaType.APPLICATION_JSON)
                .content("""
                        {
                            "name": "hacked-branch",
                            "sourceCommitId": "00000000-0000-0000-0000-000000000000"
                        }
                        """)));
        assertForbidden(mockMvc.perform(delete("/api/v1/recipes/oscar/carbonara-clasica/branches")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + marioToken)
                .header("X-Forwarded-For", marioIp)
                .param("name", "roman-classic")));
    }

    private static void assertUnauthorized(org.springframework.test.web.servlet.ResultActions actions)
            throws Exception {
        actions.andExpect(status().isUnauthorized())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(401)))
                .andExpect(jsonPath("$.errorCode", is("AUTHENTICATION_FAILED")));
    }

    private static void assertForbidden(org.springframework.test.web.servlet.ResultActions actions) throws Exception {
        actions.andExpect(status().isForbidden())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(403)))
                .andExpect(jsonPath("$.errorCode", is("ACCESS_DENIED")));
    }
}
