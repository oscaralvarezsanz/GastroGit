package com.gastrogit;

import static org.hamcrest.Matchers.emptyOrNullString;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.gastrogit.identity.infrastructure.in.error.IdentityExceptionHandler;
import com.gastrogit.identity.infrastructure.in.error.IdentityTestController;
import com.gastrogit.versioning.infrastructure.in.error.VersioningExceptionHandler;
import com.gastrogit.versioning.infrastructure.in.error.VersioningTestController;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

class ErrorHandlingContractTest {

    private static final String PROBLEM_JSON = "application/problem+json";

    @Nested
    @DisplayName("Identity Exception Handler (ADR-016)")
    class IdentityHandlerTests {

        private MockMvc mockMvc;

        @BeforeEach
        void setUp() {
            mockMvc = MockMvcBuilders.standaloneSetup(new IdentityTestController())
                    .setControllerAdvice(new IdentityExceptionHandler())
                    .build();
        }

        @Test
        @DisplayName("InvalidUserException -> 400 VALIDATION_ERROR")
        void invalidUserException() throws Exception {
            mockMvc.perform(get("/test/identity/throw?type=invalid-user"))
                    .andExpect(status().isBadRequest())
                    .andExpect(content().contentType(PROBLEM_JSON))
                    .andExpect(jsonPath("$.status", is(400)))
                    .andExpect(jsonPath("$.errorCode", is("VALIDATION_ERROR")))
                    .andExpect(jsonPath("$.detail", is("Invalid user handle format")))
                    .andExpect(jsonPath("$.instance", is("/test/identity/throw")))
                    .andExpect(jsonPath("$.timestamp", not(emptyOrNullString())));
        }

        @Test
        @DisplayName("MethodArgumentNotValidException -> 400 VALIDATION_ERROR with fieldErrors")
        void methodArgumentNotValidException() throws Exception {
            mockMvc.perform(post("/test/identity/validate")
                            .contentType(MediaType.APPLICATION_JSON)
                            .content("{\"handle\": \"\"}"))
                    .andExpect(status().isBadRequest())
                    .andExpect(content().contentType(PROBLEM_JSON))
                    .andExpect(jsonPath("$.status", is(400)))
                    .andExpect(jsonPath("$.errorCode", is("VALIDATION_ERROR")))
                    .andExpect(jsonPath("$.fieldErrors", hasSize(1)))
                    .andExpect(jsonPath("$.fieldErrors[0].field", is("handle")))
                    .andExpect(jsonPath("$.timestamp", not(emptyOrNullString())));
        }

        @Test
        @DisplayName("AuthenticationFailedException -> 401 AUTHENTICATION_FAILED")
        void authenticationFailedException() throws Exception {
            mockMvc.perform(get("/test/identity/throw?type=auth-failed"))
                    .andExpect(status().isUnauthorized())
                    .andExpect(content().contentType(PROBLEM_JSON))
                    .andExpect(jsonPath("$.status", is(401)))
                    .andExpect(jsonPath("$.errorCode", is("AUTHENTICATION_FAILED")))
                    .andExpect(jsonPath("$.detail", is("Invalid handle or password")))
                    .andExpect(jsonPath("$.timestamp", not(emptyOrNullString())));
        }

        @Test
        @DisplayName("TokenCompromisedException -> 401 TOKEN_COMPROMISED")
        void tokenCompromisedException() throws Exception {
            mockMvc.perform(get("/test/identity/throw?type=token-compromised"))
                    .andExpect(status().isUnauthorized())
                    .andExpect(content().contentType(PROBLEM_JSON))
                    .andExpect(jsonPath("$.status", is(401)))
                    .andExpect(jsonPath("$.errorCode", is("TOKEN_COMPROMISED")))
                    .andExpect(jsonPath("$.detail", is("Refresh token reuse detected")))
                    .andExpect(jsonPath("$.timestamp", not(emptyOrNullString())));
        }

        @Test
        @DisplayName("UserNotFoundException -> 404 RESOURCE_NOT_FOUND")
        void userNotFoundException() throws Exception {
            mockMvc.perform(get("/test/identity/throw?type=user-not-found"))
                    .andExpect(status().isNotFound())
                    .andExpect(content().contentType(PROBLEM_JSON))
                    .andExpect(jsonPath("$.status", is(404)))
                    .andExpect(jsonPath("$.errorCode", is("RESOURCE_NOT_FOUND")))
                    .andExpect(jsonPath("$.detail", is("User 'oscar' not found")))
                    .andExpect(jsonPath("$.timestamp", not(emptyOrNullString())));
        }

        @Test
        @DisplayName("DuplicateHandleException -> 409 RESOURCE_CONFLICT")
        void duplicateHandleException() throws Exception {
            mockMvc.perform(get("/test/identity/throw?type=duplicate-handle"))
                    .andExpect(status().isConflict())
                    .andExpect(content().contentType(PROBLEM_JSON))
                    .andExpect(jsonPath("$.status", is(409)))
                    .andExpect(jsonPath("$.errorCode", is("RESOURCE_CONFLICT")))
                    .andExpect(jsonPath("$.detail", is("Handle 'oscar' already exists")))
                    .andExpect(jsonPath("$.timestamp", not(emptyOrNullString())));
        }
    }

    @Nested
    @DisplayName("Versioning Exception Handler (ADR-016)")
    class VersioningHandlerTests {

        private MockMvc mockMvc;

        @BeforeEach
        void setUp() {
            mockMvc = MockMvcBuilders.standaloneSetup(new VersioningTestController())
                    .setControllerAdvice(new VersioningExceptionHandler())
                    .build();
        }

        @Test
        @DisplayName("Domain validation exceptions -> 400 VALIDATION_ERROR")
        void validationExceptions() throws Exception {
            String[] types = {
                "invalid-quantity",
                "invalid-ingredient",
                "invalid-cooking-step",
                "invalid-media-ref",
                "invalid-recipe-snapshot",
                "invalid-recipe",
                "invalid-commit",
                "invalid-branch",
                "invalid-commit-graph",
                "illegal-argument"
            };

            for (String type : types) {
                mockMvc.perform(get("/test/versioning/throw?type=" + type))
                        .andExpect(status().isBadRequest())
                        .andExpect(content().contentType(PROBLEM_JSON))
                        .andExpect(jsonPath("$.status", is(400)))
                        .andExpect(jsonPath("$.errorCode", is("VALIDATION_ERROR")))
                        .andExpect(jsonPath("$.timestamp", not(emptyOrNullString())));
            }
        }

        @Test
        @DisplayName("MethodArgumentNotValidException -> 400 VALIDATION_ERROR with fieldErrors")
        void methodArgumentNotValidException() throws Exception {
            mockMvc.perform(post("/test/versioning/validate")
                            .contentType(MediaType.APPLICATION_JSON)
                            .content("{\"handle\": \"\"}"))
                    .andExpect(status().isBadRequest())
                    .andExpect(content().contentType(PROBLEM_JSON))
                    .andExpect(jsonPath("$.status", is(400)))
                    .andExpect(jsonPath("$.errorCode", is("VALIDATION_ERROR")))
                    .andExpect(jsonPath("$.fieldErrors", hasSize(1)))
                    .andExpect(jsonPath("$.fieldErrors[0].field", is("handle")))
                    .andExpect(jsonPath("$.timestamp", not(emptyOrNullString())));
        }

        @Test
        @DisplayName("RecipeAccessDeniedException -> 403 ACCESS_DENIED")
        void accessDeniedException() throws Exception {
            mockMvc.perform(get("/test/versioning/throw?type=access-denied"))
                    .andExpect(status().isForbidden())
                    .andExpect(content().contentType(PROBLEM_JSON))
                    .andExpect(jsonPath("$.status", is(403)))
                    .andExpect(jsonPath("$.errorCode", is("ACCESS_DENIED")))
                    .andExpect(jsonPath("$.detail", is("Private recipe access denied")))
                    .andExpect(jsonPath("$.timestamp", not(emptyOrNullString())));
        }

        @Test
        @DisplayName("Not found exceptions -> 404 RESOURCE_NOT_FOUND")
        void notFoundExceptions() throws Exception {
            String[] types = {"recipe-not-found", "branch-not-found", "commit-not-found"};
            for (String type : types) {
                mockMvc.perform(get("/test/versioning/throw?type=" + type))
                        .andExpect(status().isNotFound())
                        .andExpect(content().contentType(PROBLEM_JSON))
                        .andExpect(jsonPath("$.status", is(404)))
                        .andExpect(jsonPath("$.errorCode", is("RESOURCE_NOT_FOUND")))
                        .andExpect(jsonPath("$.timestamp", not(emptyOrNullString())));
            }
        }

        @Test
        @DisplayName("NonFastForwardException -> 409 NON_FAST_FORWARD")
        void nonFastForwardException() throws Exception {
            mockMvc.perform(get("/test/versioning/throw?type=non-fast-forward"))
                    .andExpect(status().isConflict())
                    .andExpect(content().contentType(PROBLEM_JSON))
                    .andExpect(jsonPath("$.status", is(409)))
                    .andExpect(jsonPath("$.errorCode", is("NON_FAST_FORWARD")))
                    .andExpect(jsonPath("$.detail", is("Branch head has moved concurrently; push rejected")))
                    .andExpect(jsonPath("$.timestamp", not(emptyOrNullString())));
        }

        @Test
        @DisplayName("Conflict exceptions -> 409 RESOURCE_CONFLICT")
        void resourceConflictExceptions() throws Exception {
            String[] types = {"duplicate-recipe", "duplicate-branch"};
            for (String type : types) {
                mockMvc.perform(get("/test/versioning/throw?type=" + type))
                        .andExpect(status().isConflict())
                        .andExpect(content().contentType(PROBLEM_JSON))
                        .andExpect(jsonPath("$.status", is(409)))
                        .andExpect(jsonPath("$.errorCode", is("RESOURCE_CONFLICT")))
                        .andExpect(jsonPath("$.timestamp", not(emptyOrNullString())));
            }
        }
    }
}
