package com.gastrogit.versioning.domain.exception;

public class DuplicateRecipeException extends RuntimeException {

    public DuplicateRecipeException(String message) {
        super(message);
    }

    public DuplicateRecipeException(String message, Throwable cause) {
        super(message, cause);
    }
}
