package com.gastrogit.identity.domain.exception;

public class DuplicateHandleException extends RuntimeException {

    public DuplicateHandleException(String message) {
        super(message);
    }

    public DuplicateHandleException(String message, Throwable cause) {
        super(message, cause);
    }
}
