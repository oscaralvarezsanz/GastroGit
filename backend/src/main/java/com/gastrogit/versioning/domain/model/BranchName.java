package com.gastrogit.versioning.domain.model;

import com.gastrogit.versioning.domain.exception.InvalidBranchException;
import java.util.Locale;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class BranchName {

    public static final int MAX_LENGTH = 50;

    private static final Pattern PATTERN = Pattern.compile("^[a-z0-9]+(-[a-z0-9]+)*(/[a-z0-9]+(-[a-z0-9]+)*)*$");

    public static final BranchName MAIN = BranchName.of("main");

    String value;

    public BranchName(String value) {
        if (value == null || value.isBlank()) {
            throw new InvalidBranchException("Branch name must not be null or blank");
        }
        String normalized = value.trim().toLowerCase(Locale.ROOT);
        if (normalized.length() > MAX_LENGTH) {
            throw new InvalidBranchException("Branch name must not exceed 50 characters");
        }
        if ("head".equals(normalized)) {
            throw new InvalidBranchException("Branch name 'head' is reserved");
        }
        if (!PATTERN.matcher(normalized).matches()) {
            throw new InvalidBranchException("Invalid branch name format: " + value);
        }
        this.value = normalized;
    }

    public static BranchName of(String value) {
        return new BranchName(value);
    }
}
