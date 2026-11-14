package com.gastrogit.identity.infrastructure.in.error;

import com.gastrogit.identity.domain.exception.AuthenticationFailedException;
import com.gastrogit.identity.domain.exception.DuplicateHandleException;
import com.gastrogit.identity.domain.exception.InvalidUserException;
import com.gastrogit.identity.domain.exception.TokenCompromisedException;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.simple.SimpleMeterRegistry;
import jakarta.servlet.http.HttpServletRequest;
import java.net.URI;
import java.time.Instant;
import java.util.List;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ProblemDetail;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice(basePackages = "com.gastrogit.identity")
public class IdentityExceptionHandler {

    private final MeterRegistry meterRegistry;

    public IdentityExceptionHandler() {
        this.meterRegistry = new SimpleMeterRegistry();
    }

    @Autowired
    public IdentityExceptionHandler(ObjectProvider<MeterRegistry> meterRegistryProvider) {
        this.meterRegistry = meterRegistryProvider.getIfAvailable(SimpleMeterRegistry::new);
    }

    public record FieldErrorItem(String field, String message) {}

    @ExceptionHandler(InvalidUserException.class)
    public ResponseEntity<ProblemDetail> handleInvalidUser(InvalidUserException ex, HttpServletRequest request) {
        return buildResponse(HttpStatus.BAD_REQUEST, "Validation Error", ex.getMessage(), "VALIDATION_ERROR", request);
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ProblemDetail> handleMethodArgumentNotValid(
            MethodArgumentNotValidException ex, HttpServletRequest request) {
        List<FieldErrorItem> fieldErrors = ex.getBindingResult().getFieldErrors().stream()
                .map(this::toFieldErrorItem)
                .toList();

        ProblemDetail problem = ProblemDetail.forStatusAndDetail(HttpStatus.BAD_REQUEST, "Request validation failed");
        problem.setTitle("Validation Error");
        problem.setType(URI.create("about:blank"));
        if (request != null) {
            problem.setInstance(URI.create(request.getRequestURI()));
        }
        problem.setProperty("errorCode", "VALIDATION_ERROR");
        problem.setProperty("timestamp", Instant.now());
        problem.setProperty("fieldErrors", fieldErrors);

        return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .contentType(MediaType.APPLICATION_PROBLEM_JSON)
                .body(problem);
    }

    @ExceptionHandler(AuthenticationFailedException.class)
    public ResponseEntity<ProblemDetail> handleAuthenticationFailed(
            AuthenticationFailedException ex, HttpServletRequest request) {
        return buildResponse(
                HttpStatus.UNAUTHORIZED, "Authentication Failed", ex.getMessage(), "AUTHENTICATION_FAILED", request);
    }

    @ExceptionHandler(TokenCompromisedException.class)
    public ResponseEntity<ProblemDetail> handleTokenCompromised(
            TokenCompromisedException ex, HttpServletRequest request) {
        meterRegistry.counter("gastrogit.auth.token_compromised").increment();
        return buildResponse(
                HttpStatus.UNAUTHORIZED, "Token Compromised", ex.getMessage(), "TOKEN_COMPROMISED", request);
    }

    @ExceptionHandler(UserNotFoundException.class)
    public ResponseEntity<ProblemDetail> handleUserNotFound(UserNotFoundException ex, HttpServletRequest request) {
        return buildResponse(
                HttpStatus.NOT_FOUND, "Resource Not Found", ex.getMessage(), "RESOURCE_NOT_FOUND", request);
    }

    @ExceptionHandler(DuplicateHandleException.class)
    public ResponseEntity<ProblemDetail> handleDuplicateHandle(
            DuplicateHandleException ex, HttpServletRequest request) {
        return buildResponse(HttpStatus.CONFLICT, "Resource Conflict", ex.getMessage(), "RESOURCE_CONFLICT", request);
    }

    private FieldErrorItem toFieldErrorItem(FieldError error) {
        String message = error.getDefaultMessage() != null ? error.getDefaultMessage() : "Invalid value";
        return new FieldErrorItem(error.getField(), message);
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
