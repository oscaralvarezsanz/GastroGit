package com.gastrogit.versioning.domain.exception;

public class RecipeAccessDeniedException extends RuntimeException {

    public RecipeAccessDeniedException(String message) {
        super(message);
    }

    public RecipeAccessDeniedException(String message, Throwable cause) {
        super(message, cause);
    }
}
