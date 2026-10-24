package com.gastrogit.identity.domain.model;

import com.gastrogit.identity.domain.exception.InvalidUserException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.Instant;
import java.util.HexFormat;
import java.util.UUID;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class RefreshToken {

    public static final Pattern TOKEN_HASH_PATTERN = Pattern.compile("^[0-9a-f]{64}$");

    UUID id;
    UUID userId;
    UUID familyId;
    String tokenHash;
    Instant expiresAt;
    Instant createdAt;
    Instant revokedAt;
    UUID replacedByTokenId;

    public RefreshToken(
            UUID id,
            UUID userId,
            UUID familyId,
            String tokenHash,
            Instant expiresAt,
            Instant createdAt,
            Instant revokedAt,
            UUID replacedByTokenId) {
        if (id == null) {
            throw new InvalidUserException("RefreshToken id must not be null");
        }
        if (userId == null) {
            throw new InvalidUserException("RefreshToken userId must not be null");
        }
        if (familyId == null) {
            throw new InvalidUserException("RefreshToken familyId must not be null");
        }
        if (tokenHash == null || !TOKEN_HASH_PATTERN.matcher(tokenHash).matches()) {
            throw new InvalidUserException(
                    "RefreshToken tokenHash must be a 64-character lowercase hex SHA-256 digest");
        }
        if (createdAt == null) {
            throw new InvalidUserException("RefreshToken createdAt must not be null");
        }
        if (expiresAt == null) {
            throw new InvalidUserException("RefreshToken expiresAt must not be null");
        }
        if (!expiresAt.isAfter(createdAt)) {
            throw new InvalidUserException("RefreshToken expiresAt must be after createdAt");
        }

        this.id = id;
        this.userId = userId;
        this.familyId = familyId;
        this.tokenHash = tokenHash;
        this.expiresAt = expiresAt;
        this.createdAt = createdAt;
        this.revokedAt = revokedAt;
        this.replacedByTokenId = replacedByTokenId;
    }

    public boolean isRevoked() {
        return revokedAt != null;
    }

    public boolean isExpiredAt(Instant now) {
        if (now == null) {
            throw new InvalidUserException("Instant 'now' must not be null");
        }
        return !now.isBefore(expiresAt);
    }

    public RefreshToken revoke(Instant now, UUID replacedByTokenId) {
        if (now == null) {
            throw new InvalidUserException("Instant 'now' must not be null when revoking");
        }
        return this.toBuilder()
                .revokedAt(now)
                .replacedByTokenId(replacedByTokenId)
                .build();
    }

    public static String hashRawToken(String rawToken) {
        if (rawToken == null || rawToken.isBlank()) {
            throw new InvalidUserException("Raw token must not be null or blank");
        }
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(rawToken.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(hash);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 algorithm not available", e);
        }
    }
}
