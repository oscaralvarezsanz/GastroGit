package com.gastrogit.identity.domain.model;

import com.gastrogit.identity.domain.exception.InvalidUserException;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class UserHandle {

    public static final int MIN_LENGTH = 3;
    public static final int MAX_LENGTH = 30;

    public static final Pattern HANDLE_PATTERN = Pattern.compile("^[a-z0-9]+(-[a-z0-9]+)*$");

    public static final Set<String> RESERVED_HANDLES = Set.of(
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
            "users");

    String value;

    public UserHandle(String value) {
        if (value == null || value.isBlank()) {
            throw new InvalidUserException("User handle must not be null or blank");
        }
        String normalized = value.trim().toLowerCase(Locale.ROOT);
        if (RESERVED_HANDLES.contains(normalized)) {
            throw new InvalidUserException("User handle is reserved: " + normalized);
        }
        if (normalized.length() < MIN_LENGTH || normalized.length() > MAX_LENGTH) {
            throw new InvalidUserException("User handle must be between 3 and 30 characters");
        }
        if (!HANDLE_PATTERN.matcher(normalized).matches()) {
            throw new InvalidUserException("Invalid user handle format: " + value);
        }
        this.value = normalized;
    }

    public static UserHandle of(String value) {
        return new UserHandle(value);
    }
}
