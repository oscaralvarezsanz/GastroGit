package com.gastrogit.media.domain.exception;

public class MediaAccessDeniedException extends RuntimeException {

    public MediaAccessDeniedException(String message) {
        super(message);
    }

    public MediaAccessDeniedException(String message, Throwable cause) {
        super(message, cause);
    }
}
