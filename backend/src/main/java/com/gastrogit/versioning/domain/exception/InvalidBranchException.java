package com.gastrogit.versioning.domain.exception;

public class InvalidBranchException extends RuntimeException {

    public InvalidBranchException(String message) {
        super(message);
    }

    public InvalidBranchException(String message, Throwable cause) {
        super(message, cause);
    }
}
