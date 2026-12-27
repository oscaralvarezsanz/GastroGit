package com.gastrogit.versioning.infrastructure.in.error;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.gastrogit.identity.domain.exception.AuthenticationFailedException;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.kitchen.domain.exception.InvalidMediaRefException;
import com.gastrogit.versioning.domain.exception.BranchNotFoundException;
import com.gastrogit.versioning.domain.exception.CommitNotFoundException;
import com.gastrogit.versioning.domain.exception.RecipeNotFoundException;
import jakarta.servlet.http.HttpServletRequest;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ProblemDetail;
import org.springframework.http.ResponseEntity;

class VersioningExceptionHandlerTest {

    private final VersioningExceptionHandler handler = new VersioningExceptionHandler();

    @Test
    @DisplayName("Should handle AuthenticationFailedException with 401 and AUTHENTICATION_FAILED")
    void shouldHandleAuthenticationFailedException() {
        HttpServletRequest request = mock(HttpServletRequest.class);
        when(request.getRequestURI()).thenReturn("/api/v1/recipes");

        ResponseEntity<ProblemDetail> response =
                handler.handleAuthenticationFailed(new AuthenticationFailedException("Invalid token subject"), request);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.UNAUTHORIZED);
        assertThat(response.getHeaders().getContentType()).isEqualTo(MediaType.APPLICATION_PROBLEM_JSON);
        assertThat(response.getBody()).isNotNull();
        assertThat(response.getBody().getTitle()).isEqualTo("Authentication Failed");
        assertThat(response.getBody().getDetail()).isEqualTo("Invalid token subject");
        assertThat(response.getBody().getProperties()).containsEntry("errorCode", "AUTHENTICATION_FAILED");
        assertThat(response.getBody().getInstance().toString()).isEqualTo("/api/v1/recipes");
    }

    @Test
    @DisplayName("Should handle UserNotFoundException with 404 and RESOURCE_NOT_FOUND")
    void shouldHandleUserNotFoundException() {
        HttpServletRequest request = mock(HttpServletRequest.class);
        when(request.getRequestURI()).thenReturn("/api/v1/recipes");

        ResponseEntity<ProblemDetail> response =
                handler.handleNotFound(new UserNotFoundException("User not found: 123"), request);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.NOT_FOUND);
        assertThat(response.getHeaders().getContentType()).isEqualTo(MediaType.APPLICATION_PROBLEM_JSON);
        assertThat(response.getBody()).isNotNull();
        assertThat(response.getBody().getTitle()).isEqualTo("Resource Not Found");
        assertThat(response.getBody().getDetail()).isEqualTo("User not found: 123");
        assertThat(response.getBody().getProperties()).containsEntry("errorCode", "RESOURCE_NOT_FOUND");
    }

    @Test
    @DisplayName("Should handle RecipeNotFoundException with 404 and RESOURCE_NOT_FOUND")
    void shouldHandleRecipeNotFoundException() {
        HttpServletRequest request = mock(HttpServletRequest.class);
        when(request.getRequestURI()).thenReturn("/api/v1/recipes/owner/my-recipe");

        ResponseEntity<ProblemDetail> response =
                handler.handleNotFound(new RecipeNotFoundException("Recipe not found: owner/my-recipe"), request);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.NOT_FOUND);
        assertThat(response.getBody()).isNotNull();
        assertThat(response.getBody().getTitle()).isEqualTo("Resource Not Found");
        assertThat(response.getBody().getDetail()).isEqualTo("Recipe not found: owner/my-recipe");
        assertThat(response.getBody().getProperties()).containsEntry("errorCode", "RESOURCE_NOT_FOUND");
    }

    @Test
    @DisplayName("Should handle BranchNotFoundException and CommitNotFoundException with 404")
    void shouldHandleBranchAndCommitNotFound() {
        ResponseEntity<ProblemDetail> branchResponse =
                handler.handleNotFound(new BranchNotFoundException("Branch missing"), null);
        assertThat(branchResponse.getStatusCode()).isEqualTo(HttpStatus.NOT_FOUND);

        ResponseEntity<ProblemDetail> commitResponse =
                handler.handleNotFound(new CommitNotFoundException("Commit missing"), null);
        assertThat(commitResponse.getStatusCode()).isEqualTo(HttpStatus.NOT_FOUND);
    }

    @Test
    @DisplayName("Should handle InvalidMediaRefException with 400 and VALIDATION_ERROR")
    void shouldHandleInvalidMediaRefException() {
        HttpServletRequest request = mock(HttpServletRequest.class);
        when(request.getRequestURI()).thenReturn("/api/v1/recipes");

        ResponseEntity<ProblemDetail> response = handler.handleValidationException(
                new InvalidMediaRefException("Photo alt text must not contain '|'"), request);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.BAD_REQUEST);
        assertThat(response.getHeaders().getContentType()).isEqualTo(MediaType.APPLICATION_PROBLEM_JSON);
        assertThat(response.getBody()).isNotNull();
        assertThat(response.getBody().getTitle()).isEqualTo("Validation Error");
        assertThat(response.getBody().getDetail()).isEqualTo("Photo alt text must not contain '|'");
        assertThat(response.getBody().getProperties()).containsEntry("errorCode", "VALIDATION_ERROR");
        assertThat(response.getBody().getInstance().toString()).isEqualTo("/api/v1/recipes");
    }
}
