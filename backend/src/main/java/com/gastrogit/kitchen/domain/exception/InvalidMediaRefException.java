package com.gastrogit.kitchen.domain.exception;

public class InvalidMediaRefException extends RuntimeException {

    public InvalidMediaRefException(String message) {
        super(message);
    }

    public InvalidMediaRefException(String message, Throwable cause) {
        super(message, cause);
    }
}
