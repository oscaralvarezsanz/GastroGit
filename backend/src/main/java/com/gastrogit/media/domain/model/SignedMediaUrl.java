package com.gastrogit.media.domain.model;

import java.time.Instant;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class SignedMediaUrl {
    String url;
    Instant expiresAt;

    public SignedMediaUrl(String url, Instant expiresAt) {
        this.url = url;
        this.expiresAt = expiresAt;
    }
}
