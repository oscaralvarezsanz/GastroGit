package com.gastrogit.identity.domain.model;

import com.gastrogit.identity.domain.exception.InvalidUserException;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class ClientPolicy {

    private static final Pattern SEMVER_PATTERN = Pattern.compile("^\\d+\\.\\d+\\.\\d+$");

    String apiVersion;
    String minSupportedAppVersion;
    String latestAppVersion;

    public ClientPolicy(String apiVersion, String minSupportedAppVersion, String latestAppVersion) {
        this.apiVersion = requireSemver(apiVersion, "apiVersion");
        this.minSupportedAppVersion = requireSemver(minSupportedAppVersion, "minSupportedAppVersion");
        this.latestAppVersion = requireSemver(latestAppVersion, "latestAppVersion");
    }

    private static String requireSemver(String value, String fieldName) {
        if (value == null || !SEMVER_PATTERN.matcher(value.trim()).matches()) {
            throw new InvalidUserException(fieldName + " must be a valid semantic version (X.Y.Z)");
        }
        return value.trim();
    }
}
