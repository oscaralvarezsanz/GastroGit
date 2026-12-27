package com.gastrogit.media.domain.exception;

public class MediaQuotaExceededException extends RuntimeException {

    public enum Scope {
        GLOBAL,
        USER
    }

    private final Scope scope;

    public MediaQuotaExceededException(Scope scope, String message) {
        super(message);
        this.scope = scope;
    }

    public Scope getScope() {
        return scope;
    }

    public String errorCode() {
        return scope == Scope.GLOBAL ? "MEDIA_STORAGE_QUOTA_EXCEEDED" : "USER_MEDIA_QUOTA_EXCEEDED";
    }
}
