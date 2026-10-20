package com.gastrogit.kitchen.domain.exception;

public class InvalidRecipeSnapshotException extends RuntimeException {

    public InvalidRecipeSnapshotException(String message) {
        super(message);
    }

    public InvalidRecipeSnapshotException(String message, Throwable cause) {
        super(message, cause);
    }
}
