package com.gastrogit.versioning.domain.exception;

public class InvalidCommitGraphException extends RuntimeException {

    public InvalidCommitGraphException(String message) {
        super(message);
    }

    public InvalidCommitGraphException(String message, Throwable cause) {
        super(message, cause);
    }
}
