package com.gastrogit.identity.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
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

class UserTest {

    private static final UUID USER_ID = UUID.fromString("00000000-0000-0000-0000-000000000001");
    private static final UserHandle HANDLE = UserHandle.of("oscar");
    private static final String PASSWORD_HASH = "$2a$12$e8YkYcK3xK4P.l4iQ/tX0O8Gf7Wc4r5oQ5xO6zO7yO8zO9aO0bO1c";
    private static final Instant NOW = Instant.parse("2026-10-24T12:00:00Z");

    @Nested
    @DisplayName("Creation & Invariants")
    class CreationAndInvariants {

        @Test
        @DisplayName("Valid user is created with all fields")
        void validUser() {
            User user = new User(USER_ID, HANDLE, "Oscar Álvarez", "oscar@example.com", PASSWORD_HASH, NOW);

            assertThat(user.getId()).isEqualTo(USER_ID);
            assertThat(user.getHandle()).isEqualTo(HANDLE);
            assertThat(user.getDisplayName()).isEqualTo("Oscar Álvarez");
            assertThat(user.getEmail()).isEqualTo("oscar@example.com");
            assertThat(user.getPasswordHash()).isEqualTo(PASSWORD_HASH);
            assertThat(user.getCreatedAt()).isEqualTo(NOW);
        }

        @Test
        @DisplayName("Defaults displayName to handle when displayName is null")
        void defaultsDisplayNameWhenNull() {
            User user = new User(USER_ID, HANDLE, null, null, PASSWORD_HASH, NOW);
            assertThat(user.getDisplayName()).isEqualTo("oscar");
        }

        @ParameterizedTest
        @ValueSource(strings = {"", "   ", "\t", "\n"})
        @DisplayName("Defaults displayName to handle when displayName is blank")
        void defaultsDisplayNameWhenBlank(String blankName) {
            User user = new User(USER_ID, HANDLE, blankName, null, PASSWORD_HASH, NOW);
            assertThat(user.getDisplayName()).isEqualTo("oscar");
        }

        @Test
        @DisplayName("Trims and collapses internal whitespace in displayName")
        void trimsAndCollapsesDisplayName() {
            User user = new User(USER_ID, HANDLE, "  Oscar   Álvarez   Chef  ", null, PASSWORD_HASH, NOW);
            assertThat(user.getDisplayName()).isEqualTo("Oscar Álvarez Chef");
        }

        @Test
        @DisplayName("Rejects displayName exceeding 80 characters")
        void rejectsTooLongDisplayName() {
            String longName = "a".repeat(81);
            assertThatThrownBy(() -> new User(USER_ID, HANDLE, longName, null, PASSWORD_HASH, NOW))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("Display name must not exceed 80 characters");
        }

        @Test
        @DisplayName("Trims and lowercases email")
        void normalisesEmail() {
            User user = new User(USER_ID, HANDLE, null, "  Oscar@EXAMPLE.COM  ", PASSWORD_HASH, NOW);
            assertThat(user.getEmail()).isEqualTo("oscar@example.com");
        }

        @ParameterizedTest
        @ValueSource(strings = {"", "   ", "\t"})
        @DisplayName("Rejects blank email if provided")
        void rejectsBlankEmail(String blankEmail) {
            assertThatThrownBy(() -> new User(USER_ID, HANDLE, null, blankEmail, PASSWORD_HASH, NOW))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("Email must not be blank if provided");
        }

        @Test
        @DisplayName("Rejects null id")
        void rejectsNullId() {
            assertThatThrownBy(() -> new User(null, HANDLE, null, null, PASSWORD_HASH, NOW))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("User id must not be null");
        }

        @Test
        @DisplayName("Rejects null handle")
        void rejectsNullHandle() {
            assertThatThrownBy(() -> new User(USER_ID, null, null, null, PASSWORD_HASH, NOW))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("User handle must not be null");
        }

        @ParameterizedTest
        @NullAndEmptySource
        @ValueSource(strings = {"   ", "\t"})
        @DisplayName("Rejects null or blank passwordHash")
        void rejectsNullOrBlankPasswordHash(String hash) {
            assertThatThrownBy(() -> new User(USER_ID, HANDLE, null, null, hash, NOW))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("Password hash must not be null or blank");
        }

        @Test
        @DisplayName("Rejects null createdAt")
        void rejectsNullCreatedAt() {
            assertThatThrownBy(() -> new User(USER_ID, HANDLE, null, null, PASSWORD_HASH, null))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("User createdAt must not be null");
        }
    }

    @Nested
    @DisplayName("Password Validation")
    class PasswordValidation {

        @Test
        @DisplayName("Accepts passwords between 8 and 128 characters")
        void acceptsValidPasswords() {
            assertThatCode(() -> User.validateRawPassword("12345678")).doesNotThrowAnyException();
            assertThatCode(() -> User.validateRawPassword("a".repeat(128))).doesNotThrowAnyException();
        }

        @Test
        @DisplayName("Rejects null password")
        void rejectsNullPassword() {
            assertThatThrownBy(() -> User.validateRawPassword(null))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("Password must be between 8 and 128 characters");
        }

        @Test
        @DisplayName("Rejects password shorter than 8 characters")
        void rejectsTooShortPassword() {
            assertThatThrownBy(() -> User.validateRawPassword("1234567"))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("Password must be between 8 and 128 characters");
        }

        @Test
        @DisplayName("Rejects password longer than 128 characters")
        void rejectsTooLongPassword() {
            assertThatThrownBy(() -> User.validateRawPassword("a".repeat(129)))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("Password must be between 8 and 128 characters");
        }
    }
}
