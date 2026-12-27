package com.gastrogit.identity.domain.model;

import com.gastrogit.identity.domain.exception.InvalidUserException;
import java.time.Instant;
import java.util.Locale;
import java.util.UUID;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class User {

    public static final int MAX_DISPLAY_NAME_LENGTH = 80;
    public static final int MIN_PASSWORD_LENGTH = 8;
    public static final int MAX_PASSWORD_LENGTH = 128;

    private static final Pattern WHITESPACE = Pattern.compile("\\s+");

    UUID id;
    UserHandle handle;
    String displayName;
    String email;
    String passwordHash;
    Instant createdAt;
    UUID avatarMediaId;

    public User(UUID id, UserHandle handle, String displayName, String email, String passwordHash, Instant createdAt) {
        this(id, handle, displayName, email, passwordHash, createdAt, null);
    }

    public User(
            UUID id,
            UserHandle handle,
            String displayName,
            String email,
            String passwordHash,
            Instant createdAt,
            UUID avatarMediaId) {
        if (id == null) {
            throw new InvalidUserException("User id must not be null");
        }
        if (handle == null) {
            throw new InvalidUserException("User handle must not be null");
        }
        if (passwordHash == null || passwordHash.isBlank()) {
            throw new InvalidUserException("Password hash must not be null or blank");
        }
        if (createdAt == null) {
            throw new InvalidUserException("User createdAt must not be null");
        }

        String resolvedDisplayName;
        if (displayName == null || displayName.isBlank()) {
            resolvedDisplayName = handle.getValue();
        } else {
            resolvedDisplayName = WHITESPACE.matcher(displayName.trim()).replaceAll(" ");
            if (resolvedDisplayName.length() > MAX_DISPLAY_NAME_LENGTH) {
                throw new InvalidUserException(
                        "Display name must not exceed " + MAX_DISPLAY_NAME_LENGTH + " characters");
            }
        }

        String resolvedEmail = null;
        if (email != null) {
            if (email.isBlank()) {
                throw new InvalidUserException("Email must not be blank if provided");
            }
            resolvedEmail = email.trim().toLowerCase(Locale.ROOT);
        }

        this.id = id;
        this.handle = handle;
        this.displayName = resolvedDisplayName;
        this.email = resolvedEmail;
        this.passwordHash = passwordHash;
        this.createdAt = createdAt;
        this.avatarMediaId = avatarMediaId;
    }

    public static void validateRawPassword(String rawPassword) {
        if (rawPassword == null
                || rawPassword.length() < MIN_PASSWORD_LENGTH
                || rawPassword.length() > MAX_PASSWORD_LENGTH) {
            throw new InvalidUserException("Password must be between 8 and 128 characters");
        }
    }
}
