package com.gastrogit.kitchen.domain.exception;

public class InvalidIngredientException extends RuntimeException {

    public InvalidIngredientException(String message) {
        super(message);
    }

    public InvalidIngredientException(String message, Throwable cause) {
        super(message, cause);
    }
}
