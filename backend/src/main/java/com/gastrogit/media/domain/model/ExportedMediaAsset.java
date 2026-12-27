package com.gastrogit.media.domain.model;

import java.time.Instant;
import java.util.UUID;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class ExportedMediaAsset {
    UUID id;
    MediaPurpose purpose;
    String contentType;
    long sizeBytes;
    String sha256;
    Instant createdAt;
    String downloadUrl;
    Instant downloadUrlExpiresAt;
}
