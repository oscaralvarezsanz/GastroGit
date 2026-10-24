package com.gastrogit.identity.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.identity.domain.exception.InvalidUserException;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class UserHandleTest {

    @Nested
    @DisplayName("Creation & Normalisation")
    class CreationAndNormalisation {

        @Test
        @DisplayName("Trims whitespace and lowercases with Locale.ROOT")
        void normalisesHandle() {
            UserHandle handle = UserHandle.of("  Oscar-Chef  ");
            assertThat(handle.getValue()).isEqualTo("oscar-chef");
        }

        @ParameterizedTest
        @ValueSource(strings = {"oscar", "oscar-123", "chef-luigi-99", "123", "a-b-c"})
        @DisplayName("Valid handles are accepted")
        void acceptsValidHandles(String value) {
            UserHandle handle = UserHandle.of(value);
            assertThat(handle.getValue()).isEqualTo(value);
        }
    }

    @Nested
    @DisplayName("Validation & Invariants")
    class ValidationAndInvariants {

        @ParameterizedTest
        @NullAndEmptySource
        @ValueSource(strings = {"   ", "\t", "\n"})
        @DisplayName("Rejects null or blank values")
        void rejectsNullOrBlank(String value) {
            assertThatThrownBy(() -> UserHandle.of(value))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("User handle must not be null or blank");
        }

        @ParameterizedTest
        @ValueSource(strings = {"a", "ab", "  ab  "})
        @DisplayName("Rejects handles shorter than 3 characters")
        void rejectsTooShort(String value) {
            assertThatThrownBy(() -> UserHandle.of(value))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("User handle must be between 3 and 30 characters");
        }

        @Test
        @DisplayName("Rejects handles longer than 30 characters")
        void rejectsTooLong() {
            String longHandle = "a".repeat(31);
            assertThatThrownBy(() -> UserHandle.of(longHandle))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessage("User handle must be between 3 and 30 characters");
        }

        @ParameterizedTest
        @ValueSource(
                strings = {
                    "admin",
                    "api",
                    "auth",
                    "explore",
                    "health",
                    "login",
                    "logout",
                    "me",
                    "null",
                    "profile",
                    "recipes",
                    "register",
                    "root",
                    "search",
                    "settings",
                    "signup",
                    "system",
                    "undefined",
                    "users",
                    "ADMIN",
                    "  Me  "
                })
        @DisplayName("Rejects reserved handles regardless of case/whitespace")
        void rejectsReservedHandles(String reserved) {
            assertThatThrownBy(() -> UserHandle.of(reserved))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessageContaining("User handle is reserved");
        }

        @ParameterizedTest
        @ValueSource(
                strings = {
                    "-oscar",
                    "oscar-",
                    "oscar--chef",
                    "oscar_chef",
                    "oscar.chef",
                    "oscar@chef",
                    "oscar chef",
                    "oscar#1"
                })
        @DisplayName("Rejects invalid format or special characters")
        void rejectsInvalidFormat(String invalid) {
            assertThatThrownBy(() -> UserHandle.of(invalid))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessageContaining("Invalid user handle format");
        }
    }
}
