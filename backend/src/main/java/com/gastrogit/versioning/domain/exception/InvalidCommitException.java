package com.gastrogit.versioning.domain.exception;

public class InvalidCommitException extends RuntimeException {

    public InvalidCommitException(String message) {
        super(message);
    }

    public InvalidCommitException(String message, Throwable cause) {
        super(message, cause);
    }
}
