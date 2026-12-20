package com.gastrogit.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.notNullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.gastrogit.TestcontainersConfiguration;
import com.jayway.jsonpath.JsonPath;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.BeforeAll;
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
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class IdentityAuthFlowIT {

    private static String oscarAccessToken;
    private static String oscarRefreshToken1;
    private static String oscarRefreshToken2;

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private JdbcClient jdbcClient;

    @BeforeAll
    void cleanDatabase() {
        jdbcClient
                .sql(
                        "TRUNCATE TABLE content_reports, user_blocks, commits, branches, repositories, refresh_tokens, users CASCADE")
                .update();
    }

    @Test
    @Order(1)
    @DisplayName("1. Sign-up: POST /api/v1/auth/register issues RS256 JWT, cookie, and rejects duplicate handle")
    void testSignUpFlow() throws Exception {
        String registerJson = """
                {
                    "handle": "oscar",
                    "displayName": "Oscar Álvarez",
                    "password": "CarbonaraSecret123!"
                }
                """;

        MvcResult result = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registerJson))
                .andExpect(status().isCreated())
                .andExpect(header().exists(HttpHeaders.SET_COOKIE))
                .andExpect(header().string(HttpHeaders.SET_COOKIE, containsString("gastrogit_refresh_token=")))
                .andExpect(header().string(HttpHeaders.SET_COOKIE, containsString("Path=/api/v1/auth")))
                .andExpect(header().string(HttpHeaders.SET_COOKIE, containsString("HttpOnly")))
                .andExpect(header().string(HttpHeaders.SET_COOKIE, containsString("SameSite=Strict")))
                .andExpect(jsonPath("$.accessToken", notNullValue()))
                .andExpect(jsonPath("$.expiresIn", is(900)))
                .andExpect(jsonPath("$.refreshToken", notNullValue()))
                .andExpect(jsonPath("$.user.handle", is("oscar")))
                .andExpect(jsonPath("$.user.displayName", is("Oscar Álvarez")))
                .andExpect(jsonPath("$.user.id", notNullValue()))
                .andExpect(jsonPath("$.user.createdAt", notNullValue()))
                .andReturn();

        String body = result.getResponse().getContentAsString();
        oscarAccessToken = JsonPath.read(body, "$.accessToken");
        oscarRefreshToken1 = JsonPath.read(body, "$.refreshToken");

        assertThat(oscarAccessToken.split("\\.")).hasSize(3);
        assertThat(oscarRefreshToken1).isNotBlank();

        // Duplicate handle (case-insensitive check: "OSCAR")
        String duplicateHandleJson = """
                {
                    "handle": "OSCAR",
                    "displayName": "Oscar Duplicate",
                    "password": "CarbonaraSecret123!"
                }
                """;

        mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(duplicateHandleJson))
                .andExpect(status().isConflict())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(409)))
                .andExpect(jsonPath("$.errorCode", is("RESOURCE_CONFLICT")));
    }

    @Test
    @Order(2)
    @DisplayName("2. Authenticated profile: GET /api/v1/users/me returns 200 OK with Bearer token, 401 without")
    void testAuthenticatedProfileFlow() throws Exception {
        // Unauthenticated access fails
        mockMvc.perform(get("/api/v1/users/me"))
                .andExpect(status().isUnauthorized())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(401)))
                .andExpect(jsonPath("$.errorCode", is("AUTHENTICATION_FAILED")));

        // Authenticated access succeeds
        mockMvc.perform(get("/api/v1/users/me").header(HttpHeaders.AUTHORIZATION, "Bearer " + oscarAccessToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.handle", is("oscar")))
                .andExpect(jsonPath("$.displayName", is("Oscar Álvarez")))
                .andExpect(jsonPath("$.id", notNullValue()))
                .andExpect(jsonPath("$.createdAt", notNullValue()));

        // Public profile lookup GET /api/v1/users/{handle}
        mockMvc.perform(get("/api/v1/users/oscar"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.handle", is("oscar")))
                .andExpect(jsonPath("$.displayName", is("Oscar Álvarez")));
    }

    @Test
    @Order(3)
    @DisplayName("3. Refresh rotation & reuse detection: POST /api/v1/auth/refresh rotates token, reuse revokes family")
    void testRefreshRotationAndReuseDetectionFlow() throws Exception {
        // Valid refresh using request body
        String refreshJson = "{\"refreshToken\": \"" + oscarRefreshToken1 + "\"}";

        MvcResult refreshResult = mockMvc.perform(post("/api/v1/auth/refresh")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(refreshJson))
                .andExpect(status().isOk())
                .andExpect(header().exists(HttpHeaders.SET_COOKIE))
                .andExpect(jsonPath("$.accessToken", notNullValue()))
                .andExpect(jsonPath("$.refreshToken", notNullValue()))
                .andReturn();

        String body = refreshResult.getResponse().getContentAsString();
        oscarRefreshToken2 = JsonPath.read(body, "$.refreshToken");
        String newAccessToken = JsonPath.read(body, "$.accessToken");

        assertThat(oscarRefreshToken2).isNotEqualTo(oscarRefreshToken1);
        assertThat(newAccessToken).isNotBlank();

        // Re-submitting the already rotated oscarRefreshToken1 triggers reuse detection
        mockMvc.perform(post("/api/v1/auth/refresh")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(refreshJson))
                .andExpect(status().isUnauthorized())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(401)))
                .andExpect(jsonPath("$.errorCode", is("TOKEN_COMPROMISED")));

        // oscarRefreshToken2 in the same family must now also be revoked
        String refresh2Json = "{\"refreshToken\": \"" + oscarRefreshToken2 + "\"}";
        mockMvc.perform(post("/api/v1/auth/refresh")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(refresh2Json))
                .andExpect(status().isUnauthorized())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(401)))
                .andExpect(jsonPath("$.errorCode", is("TOKEN_COMPROMISED")));
    }

    @Test
    @Order(4)
    @DisplayName("4. Sign-out: POST /api/v1/auth/logout revokes refresh token and clears cookie")
    void testSignOutFlow() throws Exception {
        // Sign in to obtain fresh tokens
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
                .andExpect(jsonPath("$.accessToken", notNullValue()))
                .andExpect(jsonPath("$.refreshToken", notNullValue()))
                .andReturn();

        String loginRefreshToken = JsonPath.read(loginResult.getResponse().getContentAsString(), "$.refreshToken");

        // Log out passing cookie
        mockMvc.perform(post("/api/v1/auth/logout").cookie(new Cookie("gastrogit_refresh_token", loginRefreshToken)))
                .andExpect(status().isNoContent())
                .andExpect(header().string(HttpHeaders.SET_COOKIE, containsString("Max-Age=0")));

        // Attempting to refresh with logged-out token fails (revoked -> TOKEN_COMPROMISED)
        mockMvc.perform(post("/api/v1/auth/refresh").cookie(new Cookie("gastrogit_refresh_token", loginRefreshToken)))
                .andExpect(status().isUnauthorized())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(401)))
                .andExpect(jsonPath("$.errorCode", is("TOKEN_COMPROMISED")));

        // Attempting to refresh with unknown token fails with AUTHENTICATION_FAILED
        mockMvc.perform(post("/api/v1/auth/refresh")
                        .cookie(new Cookie("gastrogit_refresh_token", "nonexistent_token_12345678901234567890")))
                .andExpect(status().isUnauthorized())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(401)))
                .andExpect(jsonPath("$.errorCode", is("AUTHENTICATION_FAILED")));
    }

    @Test
    @Order(5)
    @DisplayName("5. Account deletion: DELETE /api/v1/users/me hard-deletes user and subsequent lookups 404")
    void testAccountDeletionFlow() throws Exception {
        // Register temporary user
        String deleteUserJson = """
                {
                    "handle": "chef-to-delete",
                    "displayName": "Chef To Delete",
                    "password": "CarbonaraSecret123!"
                }
                """;

        MvcResult registerResult = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(deleteUserJson))
                .andExpect(status().isCreated())
                .andReturn();

        String deleteToken = JsonPath.read(registerResult.getResponse().getContentAsString(), "$.accessToken");

        // Profile lookup before delete succeeds
        mockMvc.perform(get("/api/v1/users/chef-to-delete"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.handle", is("chef-to-delete")));

        // Delete account
        mockMvc.perform(delete("/api/v1/users/me").header(HttpHeaders.AUTHORIZATION, "Bearer " + deleteToken))
                .andExpect(status().isNoContent())
                .andExpect(header().string(HttpHeaders.SET_COOKIE, containsString("Max-Age=0")));

        // Public lookup now returns 404
        mockMvc.perform(get("/api/v1/users/chef-to-delete"))
                .andExpect(status().isNotFound())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(404)))
                .andExpect(jsonPath("$.errorCode", is("RESOURCE_NOT_FOUND")));

        // Accessing /users/me with token of deleted user returns 404
        mockMvc.perform(get("/api/v1/users/me").header(HttpHeaders.AUTHORIZATION, "Bearer " + deleteToken))
                .andExpect(status().isNotFound())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.status", is(404)))
                .andExpect(jsonPath("$.errorCode", is("RESOURCE_NOT_FOUND")));
    }
}
