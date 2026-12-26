package com.gastrogit.media.domain.exception;

public class MediaAuthenticationException extends RuntimeException {

    public MediaAuthenticationException(String message) {
        super(message);
    }

    public MediaAuthenticationException(String message, Throwable cause) {
        super(message, cause);
    }
}
