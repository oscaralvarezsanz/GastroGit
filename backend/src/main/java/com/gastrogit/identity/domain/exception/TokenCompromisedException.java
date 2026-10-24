package com.gastrogit.identity.domain.exception;

public class TokenCompromisedException extends RuntimeException {

    public TokenCompromisedException(String message) {
        super(message);
    }

    public TokenCompromisedException(String message, Throwable cause) {
        super(message, cause);
    }
}
