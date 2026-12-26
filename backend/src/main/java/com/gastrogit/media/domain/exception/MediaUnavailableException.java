package com.gastrogit.media.domain.exception;

public class MediaUnavailableException extends RuntimeException {

    public MediaUnavailableException(String message) {
        super(message);
    }

    public MediaUnavailableException(String message, Throwable cause) {
        super(message, cause);
    }
}
