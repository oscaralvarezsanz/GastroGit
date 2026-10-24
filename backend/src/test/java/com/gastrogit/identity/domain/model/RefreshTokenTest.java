package com.gastrogit.identity.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.identity.domain.exception.InvalidUserException;
import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class RefreshTokenTest {

    private static final UUID TOKEN_ID = UUID.fromString("00000000-0000-0000-0000-000000000010");
    private static final UUID USER_ID = UUID.fromString("00000000-0000-0000-0000-000000000001");
    private static final UUID FAMILY_ID = UUID.fromString("00000000-0000-0000-0000-000000000002");
    private static final String VALID_HASH = "a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90";
    private static final Instant CREATED_AT = Instant.parse("2026-10-24T12:00:00Z");
    private static final Instant EXPIRES_AT = Instant.parse("2026-11-23T12:00:00Z");

    @Nested
    @DisplayName("Creation & Invariants")
    class CreationAndInvariants {

        @Test
        @DisplayName("Valid refresh token is created with all fields")
        void validRefreshToken() {
            RefreshToken token =
                    new RefreshToken(TOKEN_ID, USER_ID, FAMILY_ID, VALID_HASH, EXPIRES_AT, CREATED_AT, null, null);

            assertThat(token.getId()).isEqualTo(TOKEN_ID);
            assertThat(token.getUserId()).isEqualTo(USER_ID);
            assertThat(token.getFamilyId()).isEqualTo(FAMILY_ID);
            assertThat(token.getTokenHash()).isEqualTo(VALID_HASH);
            assertThat(token.getExpiresAt()).isEqualTo(EXPIRES_AT);
            assertThat(token.getCreatedAt()).isEqualTo(CREATED_AT);
            assertThat(token.getRevokedAt()).isNull();
            assertThat(token.getReplacedByTokenId()).isNull();
            assertThat(token.isRevoked()).isFalse();
        }

        @Test
        @DisplayName("Rejects null id")
        void rejectsNullId() {
            assertThatThrownBy(() ->
                            new RefreshToken(null, USER_ID, FAMILY_ID, VALID_HASH, EXPIRES_AT, CREATED_AT, null, null))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("RefreshToken id must not be null");
        }

        @Test
        @DisplayName("Rejects null userId")
        void rejectsNullUserId() {
            assertThatThrownBy(() ->
                            new RefreshToken(TOKEN_ID, null, FAMILY_ID, VALID_HASH, EXPIRES_AT, CREATED_AT, null, null))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("RefreshToken userId must not be null");
        }

        @Test
        @DisplayName("Rejects null familyId")
        void rejectsNullFamilyId() {
            assertThatThrownBy(() ->
                            new RefreshToken(TOKEN_ID, USER_ID, null, VALID_HASH, EXPIRES_AT, CREATED_AT, null, null))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("RefreshToken familyId must not be null");
        }

        @ParameterizedTest
        @NullAndEmptySource
        @ValueSource(
                strings = {
                    "not-a-hex",
                    "A1B2C3D4E5F60718293A4B5C6D7E8F90A1B2C3D4E5F60718293A4B5C6D7E8F90",
                    "a1b2c3",
                    "a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f901"
                })
        @DisplayName("Rejects invalid token hash")
        void rejectsInvalidTokenHash(String invalidHash) {
            assertThatThrownBy(() -> new RefreshToken(
                            TOKEN_ID, USER_ID, FAMILY_ID, invalidHash, EXPIRES_AT, CREATED_AT, null, null))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("RefreshToken tokenHash must be a 64-character lowercase hex SHA-256 digest");
        }

        @Test
        @DisplayName("Rejects null createdAt")
        void rejectsNullCreatedAt() {
            assertThatThrownBy(() ->
                            new RefreshToken(TOKEN_ID, USER_ID, FAMILY_ID, VALID_HASH, EXPIRES_AT, null, null, null))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("RefreshToken createdAt must not be null");
        }

        @Test
        @DisplayName("Rejects null expiresAt")
        void rejectsNullExpiresAt() {
            assertThatThrownBy(() ->
                            new RefreshToken(TOKEN_ID, USER_ID, FAMILY_ID, VALID_HASH, null, CREATED_AT, null, null))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("RefreshToken expiresAt must not be null");
        }

        @Test
        @DisplayName("Rejects expiresAt not after createdAt")
        void rejectsExpiresAtNotAfterCreatedAt() {
            assertThatThrownBy(() -> new RefreshToken(
                            TOKEN_ID, USER_ID, FAMILY_ID, VALID_HASH, CREATED_AT, CREATED_AT, null, null))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("RefreshToken expiresAt must be after createdAt");
        }
    }

    @Nested
    @DisplayName("Lifecycle & Expiration")
    class LifecycleAndExpiration {

        @Test
        @DisplayName("Revoke updates revokedAt and replacedByTokenId")
        void revokesToken() {
            RefreshToken token =
                    new RefreshToken(TOKEN_ID, USER_ID, FAMILY_ID, VALID_HASH, EXPIRES_AT, CREATED_AT, null, null);

            Instant revokedTime = CREATED_AT.plusSeconds(3600);
            UUID replacedById = UUID.randomUUID();

            RefreshToken revoked = token.revoke(revokedTime, replacedById);

            assertThat(revoked.isRevoked()).isTrue();
            assertThat(revoked.getRevokedAt()).isEqualTo(revokedTime);
            assertThat(revoked.getReplacedByTokenId()).isEqualTo(replacedById);
        }

        @Test
        @DisplayName("isExpiredAt correctly checks against timestamp")
        void checksExpiration() {
            RefreshToken token =
                    new RefreshToken(TOKEN_ID, USER_ID, FAMILY_ID, VALID_HASH, EXPIRES_AT, CREATED_AT, null, null);

            assertThat(token.isExpiredAt(CREATED_AT.plusSeconds(100))).isFalse();
            assertThat(token.isExpiredAt(EXPIRES_AT.minusSeconds(1))).isFalse();
            assertThat(token.isExpiredAt(EXPIRES_AT)).isTrue();
            assertThat(token.isExpiredAt(EXPIRES_AT.plusSeconds(100))).isTrue();
        }
    }

    @Nested
    @DisplayName("Hash Raw Token")
    class HashRawToken {

        @Test
        @DisplayName("Produces deterministic 64-char lowercase hex SHA-256")
        void hashesRawTokenDeterministically() {
            String raw = "sample_raw_token_value_123456789";
            String hash1 = RefreshToken.hashRawToken(raw);
            String hash2 = RefreshToken.hashRawToken(raw);

            assertThat(hash1).isEqualTo(hash2);
            assertThat(hash1).matches("^[0-9a-f]{64}$");
        }

        @ParameterizedTest
        @NullAndEmptySource
        @ValueSource(strings = {"   ", "\t"})
        @DisplayName("Rejects null or blank raw token")
        void rejectsNullOrBlankRawToken(String blank) {
            assertThatThrownBy(() -> RefreshToken.hashRawToken(blank))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("Raw token must not be null or blank");
        }
    }
}
