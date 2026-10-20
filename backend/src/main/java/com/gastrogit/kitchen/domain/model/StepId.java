package com.gastrogit.kitchen.domain.model;

import com.gastrogit.kitchen.domain.exception.InvalidCookingStepException;
import java.util.Locale;
import java.util.UUID;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class StepId {

    public static final int MAX_LENGTH = 64;
    private static final Pattern PATTERN = Pattern.compile("^[a-z0-9]+(-[a-z0-9]+)*$");

    String value;

    public StepId(String value) {
        if (value == null || value.isBlank()) {
            throw new InvalidCookingStepException("StepId must not be null or blank");
        }
        String normalized = value.trim().toLowerCase(Locale.ROOT);
        if (normalized.length() > MAX_LENGTH) {
            throw new InvalidCookingStepException("StepId must not exceed 64 characters");
        }
        if (!PATTERN.matcher(normalized).matches()) {
            throw new InvalidCookingStepException(
                    "StepId must contain only lowercase alphanumeric characters and single hyphens: " + value);
        }
        this.value = normalized;
    }

    public static StepId of(String value) {
        return new StepId(value);
    }

    public static StepId generate() {
        return new StepId(UUID.randomUUID().toString());
    }
}
