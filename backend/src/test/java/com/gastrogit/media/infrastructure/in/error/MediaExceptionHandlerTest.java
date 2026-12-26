package com.gastrogit.media.infrastructure.in.error;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.gastrogit.media.domain.exception.InvalidMediaException;
import com.gastrogit.media.domain.exception.MediaAccessDeniedException;
import com.gastrogit.media.domain.exception.MediaAuthenticationException;
import com.gastrogit.media.domain.exception.MediaNotFoundException;
import com.gastrogit.media.domain.exception.MediaQuotaExceededException;
import com.gastrogit.media.domain.exception.MediaQuotaExceededException.Scope;
import com.gastrogit.media.domain.exception.MediaUnavailableException;
import jakarta.servlet.http.HttpServletRequest;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.http.ProblemDetail;
import org.springframework.http.ResponseEntity;

class MediaExceptionHandlerTest {

    private final MediaExceptionHandler handler = new MediaExceptionHandler();
    private HttpServletRequest request;

    @BeforeEach
    void setUp() {
        request = mock(HttpServletRequest.class);
        when(request.getRequestURI()).thenReturn("/api/v1/media/uploads");
    }

    @Test
    void shouldMapInvalidMediaExceptionTo400ProblemDetail() {
        ResponseEntity<ProblemDetail> response =
                handler.handleInvalidMedia(new InvalidMediaException("Invalid magic bytes"), request);

        assertProblem(response, 400, "INVALID_MEDIA_CONTENT", "Invalid magic bytes");
    }

    @Test
    void shouldMapMediaAuthenticationExceptionTo401ProblemDetail() {
        ResponseEntity<ProblemDetail> response =
                handler.handleMediaAuthentication(new MediaAuthenticationException("Authentication required"), request);

        assertProblem(response, 401, "AUTHENTICATION_FAILED", "Authentication required");
    }

    @Test
    void shouldMapMediaAccessDeniedExceptionTo403ProblemDetail() {
        ResponseEntity<ProblemDetail> response =
                handler.handleMediaAccessDenied(new MediaAccessDeniedException("Forbidden"), request);

        assertProblem(response, 403, "MEDIA_ACCESS_DENIED", "Forbidden");
    }

    @Test
    void shouldMapMediaNotFoundExceptionTo404ProblemDetail() {
        ResponseEntity<ProblemDetail> response =
                handler.handleMediaNotFound(new MediaNotFoundException("Not found"), request);

        assertProblem(response, 404, "MEDIA_NOT_FOUND", "Not found");
    }

    @Test
    void shouldMapUserMediaQuotaExceededExceptionTo413ProblemDetail() {
        ResponseEntity<ProblemDetail> response = handler.handleMediaQuotaExceeded(
                new MediaQuotaExceededException(Scope.USER, "User quota exceeded"), request);

        assertProblem(response, 413, "USER_MEDIA_QUOTA_EXCEEDED", "User quota exceeded");
    }

    @Test
    void shouldMapGlobalMediaQuotaExceededExceptionTo507ProblemDetail() {
        ResponseEntity<ProblemDetail> response = handler.handleMediaQuotaExceeded(
                new MediaQuotaExceededException(Scope.GLOBAL, "Global quota exceeded"), request);

        assertProblem(response, 507, "MEDIA_STORAGE_QUOTA_EXCEEDED", "Global quota exceeded");
    }

    @Test
    void shouldMapMediaUnavailableExceptionTo503ProblemDetail() {
        ResponseEntity<ProblemDetail> response =
                handler.handleMediaUnavailable(new MediaUnavailableException("Storage disabled"), request);

        assertProblem(response, 503, "MEDIA_UNAVAILABLE", "Storage disabled");
    }

    private static void assertProblem(
            ResponseEntity<ProblemDetail> response,
            int expectedStatus,
            String expectedErrorCode,
            String expectedDetail) {
        assertThat(response.getStatusCode().value()).isEqualTo(expectedStatus);
        assertThat(response.getHeaders().getContentType()).isEqualTo(MediaType.APPLICATION_PROBLEM_JSON);
        assertThat(response.getBody()).isNotNull();
        assertThat(response.getBody().getDetail()).isEqualTo(expectedDetail);
        assertThat(response.getBody().getInstance().toString()).isEqualTo("/api/v1/media/uploads");
        assertThat(response.getBody().getProperties()).containsEntry("errorCode", expectedErrorCode);
    }
}
