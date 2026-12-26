package com.gastrogit.media.application.port.out;

import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import java.time.Duration;
import java.time.Instant;
import java.util.Map;
import java.util.Optional;

public interface MediaStoragePort {

    boolean isEnabled();

    PresignedPut presignPut(String objectKey, String contentType, long sizeBytes, Duration ttl);

    SignedMediaUrl presignGet(String objectKey, CacheVisibility visibility);

    Optional<StoredObjectHead> headObject(String objectKey);

    Optional<byte[]> readHeaderBytes(String objectKey, int maxBytes);

    void deleteObject(String objectKey);

    record PresignedPut(String url, Map<String, String> requiredHeaders, Instant expiresAt) {}

    record StoredObjectHead(long contentLength, String contentType) {}
}
