package com.gastrogit.media.domain.model;

import java.time.Instant;
import java.util.UUID;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class MediaDeletionOutboxEntry {
    UUID id;
    String objectKey;
    String reason;
    int attempts;
    Instant nextAttemptAt;
    String lastError;
    Instant createdAt;
}
