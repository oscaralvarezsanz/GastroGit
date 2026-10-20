package com.gastrogit.kitchen.domain.exception;

public class InvalidCookingStepException extends RuntimeException {

    public InvalidCookingStepException(String message) {
        super(message);
    }

    public InvalidCookingStepException(String message, Throwable cause) {
        super(message, cause);
    }
}
