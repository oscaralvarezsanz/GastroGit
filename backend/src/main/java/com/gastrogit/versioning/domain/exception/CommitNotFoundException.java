package com.gastrogit.versioning.domain.exception;

public class CommitNotFoundException extends RuntimeException {

    public CommitNotFoundException(String message) {
        super(message);
    }

    public CommitNotFoundException(String message, Throwable cause) {
        super(message, cause);
    }
}
