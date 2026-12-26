package com.gastrogit.media.infrastructure.in.error;

import com.gastrogit.media.domain.exception.InvalidMediaException;
import com.gastrogit.media.domain.exception.MediaAccessDeniedException;
import com.gastrogit.media.domain.exception.MediaAuthenticationException;
import com.gastrogit.media.domain.exception.MediaNotFoundException;
import com.gastrogit.media.domain.exception.MediaQuotaExceededException;
import com.gastrogit.media.domain.exception.MediaQuotaExceededException.Scope;
import com.gastrogit.media.domain.exception.MediaUnavailableException;
import jakarta.servlet.http.HttpServletRequest;
import java.net.URI;
import java.time.Instant;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ProblemDetail;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
@Order(Ordered.HIGHEST_PRECEDENCE)
public class MediaExceptionHandler {

    @ExceptionHandler(InvalidMediaException.class)
    public ResponseEntity<ProblemDetail> handleInvalidMedia(InvalidMediaException ex, HttpServletRequest request) {
        return buildResponse(
                HttpStatus.BAD_REQUEST, "Invalid Media", ex.getMessage(), "INVALID_MEDIA_CONTENT", request);
    }

    @ExceptionHandler(MediaAuthenticationException.class)
    public ResponseEntity<ProblemDetail> handleMediaAuthentication(
            MediaAuthenticationException ex, HttpServletRequest request) {
        return buildResponse(
                HttpStatus.UNAUTHORIZED, "Authentication Failed", ex.getMessage(), "AUTHENTICATION_FAILED", request);
    }

    @ExceptionHandler(MediaAccessDeniedException.class)
    public ResponseEntity<ProblemDetail> handleMediaAccessDenied(
            MediaAccessDeniedException ex, HttpServletRequest request) {
        return buildResponse(HttpStatus.FORBIDDEN, "Access Denied", ex.getMessage(), "MEDIA_ACCESS_DENIED", request);
    }

    @ExceptionHandler(MediaNotFoundException.class)
    public ResponseEntity<ProblemDetail> handleMediaNotFound(MediaNotFoundException ex, HttpServletRequest request) {
        return buildResponse(HttpStatus.NOT_FOUND, "Media Not Found", ex.getMessage(), "MEDIA_NOT_FOUND", request);
    }

    @ExceptionHandler(MediaQuotaExceededException.class)
    public ResponseEntity<ProblemDetail> handleMediaQuotaExceeded(
            MediaQuotaExceededException ex, HttpServletRequest request) {
        if (ex.getScope() == Scope.GLOBAL) {
            return buildResponse(
                    HttpStatus.INSUFFICIENT_STORAGE,
                    "Media Storage Quota Exceeded",
                    ex.getMessage(),
                    "MEDIA_STORAGE_QUOTA_EXCEEDED",
                    request);
        }
        return buildResponse(
                HttpStatus.CONTENT_TOO_LARGE,
                "Media Quota Exceeded",
                ex.getMessage(),
                "USER_MEDIA_QUOTA_EXCEEDED",
                request);
    }

    @ExceptionHandler(MediaUnavailableException.class)
    public ResponseEntity<ProblemDetail> handleMediaUnavailable(
            MediaUnavailableException ex, HttpServletRequest request) {
        return buildResponse(
                HttpStatus.SERVICE_UNAVAILABLE, "Media Unavailable", ex.getMessage(), "MEDIA_UNAVAILABLE", request);
    }

    private ResponseEntity<ProblemDetail> buildResponse(
            HttpStatus status, String title, String detail, String errorCode, HttpServletRequest request) {
        ProblemDetail problem = ProblemDetail.forStatusAndDetail(status, detail);
        problem.setTitle(title);
        problem.setType(URI.create("about:blank"));
        if (request != null) {
            problem.setInstance(URI.create(request.getRequestURI()));
        }
        problem.setProperty("errorCode", errorCode);
        problem.setProperty("timestamp", Instant.now());

        return ResponseEntity.status(status)
                .contentType(MediaType.APPLICATION_PROBLEM_JSON)
                .body(problem);
    }
}
