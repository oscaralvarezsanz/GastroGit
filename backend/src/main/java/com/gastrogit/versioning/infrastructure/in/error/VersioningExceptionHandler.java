package com.gastrogit.versioning.infrastructure.in.error;

import com.gastrogit.identity.domain.exception.AuthenticationFailedException;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.kitchen.domain.exception.InvalidCookingStepException;
import com.gastrogit.kitchen.domain.exception.InvalidIngredientException;
import com.gastrogit.kitchen.domain.exception.InvalidMediaRefException;
import com.gastrogit.kitchen.domain.exception.InvalidQuantityException;
import com.gastrogit.kitchen.domain.exception.InvalidRecipeSnapshotException;
import com.gastrogit.versioning.domain.exception.BranchNotFoundException;
import com.gastrogit.versioning.domain.exception.CommitNotFoundException;
import com.gastrogit.versioning.domain.exception.DuplicateBranchException;
import com.gastrogit.versioning.domain.exception.DuplicateRecipeException;
import com.gastrogit.versioning.domain.exception.InvalidBranchException;
import com.gastrogit.versioning.domain.exception.InvalidCommitException;
import com.gastrogit.versioning.domain.exception.InvalidCommitGraphException;
import com.gastrogit.versioning.domain.exception.InvalidRecipeException;
import com.gastrogit.versioning.domain.exception.NonFastForwardException;
import com.gastrogit.versioning.domain.exception.RecipeAccessDeniedException;
import com.gastrogit.versioning.domain.exception.RecipeNotFoundException;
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

@RestControllerAdvice(basePackages = {"com.gastrogit.versioning", "com.gastrogit.discovery"})
public class VersioningExceptionHandler {

    private final MeterRegistry meterRegistry;

    public VersioningExceptionHandler() {
        this.meterRegistry = new SimpleMeterRegistry();
    }

    @Autowired
    public VersioningExceptionHandler(ObjectProvider<MeterRegistry> meterRegistryProvider) {
        this.meterRegistry = meterRegistryProvider.getIfAvailable(SimpleMeterRegistry::new);
    }

    public record FieldErrorItem(String field, String message) {}

    @ExceptionHandler({
        InvalidQuantityException.class,
        InvalidIngredientException.class,
        InvalidCookingStepException.class,
        InvalidMediaRefException.class,
        InvalidRecipeSnapshotException.class,
        InvalidRecipeException.class,
        InvalidCommitException.class,
        InvalidBranchException.class,
        InvalidCommitGraphException.class,
        IllegalArgumentException.class
    })
    public ResponseEntity<ProblemDetail> handleValidationException(Exception ex, HttpServletRequest request) {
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

    @ExceptionHandler(RecipeAccessDeniedException.class)
    public ResponseEntity<ProblemDetail> handleAccessDenied(
            RecipeAccessDeniedException ex, HttpServletRequest request) {
        return buildResponse(HttpStatus.FORBIDDEN, "Access Denied", ex.getMessage(), "ACCESS_DENIED", request);
    }

    @ExceptionHandler(AuthenticationFailedException.class)
    public ResponseEntity<ProblemDetail> handleAuthenticationFailed(
            AuthenticationFailedException ex, HttpServletRequest request) {
        return buildResponse(
                HttpStatus.UNAUTHORIZED, "Authentication Failed", ex.getMessage(), "AUTHENTICATION_FAILED", request);
    }

    @ExceptionHandler({
        RecipeNotFoundException.class,
        BranchNotFoundException.class,
        CommitNotFoundException.class,
        UserNotFoundException.class
    })
    public ResponseEntity<ProblemDetail> handleNotFound(RuntimeException ex, HttpServletRequest request) {
        return buildResponse(
                HttpStatus.NOT_FOUND, "Resource Not Found", ex.getMessage(), "RESOURCE_NOT_FOUND", request);
    }

    @ExceptionHandler(NonFastForwardException.class)
    public ResponseEntity<ProblemDetail> handleNonFastForward(NonFastForwardException ex, HttpServletRequest request) {
        meterRegistry.counter("gastrogit.commits.non_fast_forward").increment();
        return buildResponse(HttpStatus.CONFLICT, "Non Fast Forward", ex.getMessage(), "NON_FAST_FORWARD", request);
    }

    @ExceptionHandler({DuplicateRecipeException.class, DuplicateBranchException.class})
    public ResponseEntity<ProblemDetail> handleResourceConflict(RuntimeException ex, HttpServletRequest request) {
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
