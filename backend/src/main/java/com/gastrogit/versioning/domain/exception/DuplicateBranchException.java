package com.gastrogit.versioning.domain.exception;

public class DuplicateBranchException extends RuntimeException {

    public DuplicateBranchException(String message) {
        super(message);
    }

    public DuplicateBranchException(String message, Throwable cause) {
        super(message, cause);
    }
}
