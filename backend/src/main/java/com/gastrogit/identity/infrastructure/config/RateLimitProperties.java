package com.gastrogit.identity.infrastructure.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "gastrogit.security.rate-limit")
public record RateLimitProperties(
        Boolean enabled, Integer authRequestsPerMinute, Integer writeRequestsPerMinute, Integer maxTrackedKeys) {

    public RateLimitProperties {
        if (enabled == null) {
            enabled = Boolean.TRUE;
        }
        if (authRequestsPerMinute == null || authRequestsPerMinute <= 0) {
            authRequestsPerMinute = 15;
        }
        if (writeRequestsPerMinute == null || writeRequestsPerMinute <= 0) {
            writeRequestsPerMinute = 60;
        }
        if (maxTrackedKeys == null || maxTrackedKeys <= 0) {
            maxTrackedKeys = 10_000;
        }
    }
}
