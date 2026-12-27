package com.gastrogit.media.domain.model;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class UploadGrant {
    UUID mediaId;
    MediaStatus status;
    boolean alreadyExists;
    String uploadUrl;
    Map<String, String> requiredHeaders;
    String url;
    Instant expiresAt;

    public UploadGrant(
            UUID mediaId,
            MediaStatus status,
            boolean alreadyExists,
            String uploadUrl,
            Map<String, String> requiredHeaders,
            String url,
            Instant expiresAt) {
        this.mediaId = mediaId;
        this.status = status;
        this.alreadyExists = alreadyExists;
        this.uploadUrl = uploadUrl;
        this.requiredHeaders = requiredHeaders != null ? Map.copyOf(requiredHeaders) : null;
        this.url = url;
        this.expiresAt = expiresAt;
    }
}
