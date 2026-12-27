package com.gastrogit.media.infrastructure.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "gastrogit.media")
public record MediaProperties(
        boolean enabled, long maxTotalBytes, long maxUserBytes, S3Properties s3, CleanupProperties cleanup) {

    public static final long DEFAULT_MAX_TOTAL_BYTES = 8_589_934_592L;
    public static final long DEFAULT_MAX_USER_BYTES = 52_428_800L;
    public static final long DEFAULT_OUTBOX_DELAY_MS = 30_000L;
    public static final long DEFAULT_PENDING_DELAY_MS = 3_600_000L;
    public static final long DEFAULT_GC_DELAY_MS = 21_600_000L;

    public MediaProperties {
        if (maxTotalBytes <= 0) {
            maxTotalBytes = DEFAULT_MAX_TOTAL_BYTES;
        }
        if (maxUserBytes <= 0) {
            maxUserBytes = DEFAULT_MAX_USER_BYTES;
        }
        if (s3 == null) {
            s3 = new S3Properties(null, "us-east-1", null, null, null, Boolean.TRUE, Boolean.FALSE);
        }
        if (cleanup == null) {
            cleanup = new CleanupProperties(
                    Boolean.TRUE, DEFAULT_OUTBOX_DELAY_MS, DEFAULT_PENDING_DELAY_MS, DEFAULT_GC_DELAY_MS);
        }
    }

    public record S3Properties(
            String endpoint,
            String region,
            String bucket,
            String accessKey,
            String secretKey,
            Boolean pathStyle,
            Boolean autoCreateBucket) {

        public S3Properties {
            if (region == null || region.isBlank()) {
                region = "us-east-1";
            }
            if (pathStyle == null) {
                pathStyle = Boolean.TRUE;
            }
            if (autoCreateBucket == null) {
                autoCreateBucket = Boolean.FALSE;
            }
        }
    }

    public record CleanupProperties(Boolean enabled, long outboxDelayMs, long pendingDelayMs, long gcDelayMs) {

        public CleanupProperties {
            if (enabled == null) {
                enabled = Boolean.TRUE;
            }
            if (outboxDelayMs <= 0) {
                outboxDelayMs = DEFAULT_OUTBOX_DELAY_MS;
            }
            if (pendingDelayMs <= 0) {
                pendingDelayMs = DEFAULT_PENDING_DELAY_MS;
            }
            if (gcDelayMs <= 0) {
                gcDelayMs = DEFAULT_GC_DELAY_MS;
            }
        }
    }
}
