package com.gastrogit.identity.domain.model;

import com.gastrogit.identity.domain.exception.InvalidUserException;
import java.time.Instant;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class AuthTokens {

    User user;
    String accessToken;
    long accessTokenExpiresInSeconds;
    String refreshToken;
    Instant refreshTokenExpiresAt;

    public AuthTokens(
            User user,
            String accessToken,
            long accessTokenExpiresInSeconds,
            String refreshToken,
            Instant refreshTokenExpiresAt) {
        if (user == null) {
            throw new InvalidUserException("User must not be null in AuthTokens");
        }
        if (accessToken == null || accessToken.isBlank()) {
            throw new InvalidUserException("Access token must not be null or blank");
        }
        if (refreshToken == null || refreshToken.isBlank()) {
            throw new InvalidUserException("Refresh token must not be null or blank");
        }
        if (refreshTokenExpiresAt == null) {
            throw new InvalidUserException("Refresh token expiration must not be null");
        }

        this.user = user;
        this.accessToken = accessToken;
        this.accessTokenExpiresInSeconds = accessTokenExpiresInSeconds;
        this.refreshToken = refreshToken;
        this.refreshTokenExpiresAt = refreshTokenExpiresAt;
    }
}
