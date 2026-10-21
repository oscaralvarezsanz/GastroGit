package com.gastrogit.versioning.domain.exception;

public class NonFastForwardException extends RuntimeException {

    public NonFastForwardException(String message) {
        super(message);
    }

    public NonFastForwardException(String message, Throwable cause) {
        super(message, cause);
    }
}
