package com.gastrogit.identity.infrastructure.in.web;

import com.gastrogit.api.generated.model.WebRefreshRequest;
import java.time.Duration;
import org.springframework.http.ResponseCookie;
import org.springframework.stereotype.Component;

@Component
public class RefreshTokenCookieHelper {

    public static final String COOKIE_NAME = "gastrogit_refresh_token";
    public static final String COOKIE_PATH = "/api/v1/auth";
    public static final Duration COOKIE_MAX_AGE = Duration.ofDays(30);

    public ResponseCookie createCookie(String rawRefreshToken, boolean secure) {
        return createCookie(rawRefreshToken, secure, "Strict");
    }

    public ResponseCookie createCookie(String rawRefreshToken, boolean secure, String sameSite) {
        return ResponseCookie.from(COOKIE_NAME, rawRefreshToken)
                .httpOnly(true)
                .secure(secure)
                .path(COOKIE_PATH)
                .maxAge(COOKIE_MAX_AGE)
                .sameSite(normalizeSameSite(sameSite))
                .build();
    }

    public ResponseCookie createClearCookie(boolean secure) {
        return createClearCookie(secure, "Strict");
    }

    public ResponseCookie createClearCookie(boolean secure, String sameSite) {
        return ResponseCookie.from(COOKIE_NAME, "")
                .httpOnly(true)
                .secure(secure)
                .path(COOKIE_PATH)
                .maxAge(Duration.ZERO)
                .sameSite(normalizeSameSite(sameSite))
                .build();
    }

    private static String normalizeSameSite(String sameSite) {
        return sameSite != null && !sameSite.isBlank() ? sameSite.trim() : "Strict";
    }

    public String resolveRefreshToken(String cookieToken, WebRefreshRequest body) {
        if (body != null
                && body.getRefreshToken() != null
                && !body.getRefreshToken().isBlank()) {
            return body.getRefreshToken().trim();
        }
        if (cookieToken != null && !cookieToken.isBlank()) {
            return cookieToken.trim();
        }
        return null;
    }
}
