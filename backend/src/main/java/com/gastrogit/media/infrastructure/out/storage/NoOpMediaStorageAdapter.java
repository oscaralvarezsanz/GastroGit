package com.gastrogit.media.infrastructure.out.storage;

import com.gastrogit.media.application.port.out.MediaStoragePort;
import com.gastrogit.media.domain.exception.MediaUnavailableException;
import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import java.time.Duration;
import java.util.Optional;

public class NoOpMediaStorageAdapter implements MediaStoragePort {

    private static final String DISABLED_MESSAGE = "Media storage is disabled";

    @Override
    public boolean isEnabled() {
        return false;
    }

    @Override
    public PresignedPut presignPut(String objectKey, String contentType, long sizeBytes, Duration ttl) {
        throw new MediaUnavailableException(DISABLED_MESSAGE);
    }

    @Override
    public SignedMediaUrl presignGet(String objectKey, CacheVisibility visibility) {
        throw new MediaUnavailableException(DISABLED_MESSAGE);
    }

    @Override
    public Optional<StoredObjectHead> headObject(String objectKey) {
        throw new MediaUnavailableException(DISABLED_MESSAGE);
    }

    @Override
    public Optional<byte[]> readHeaderBytes(String objectKey, int maxBytes) {
        throw new MediaUnavailableException(DISABLED_MESSAGE);
    }

    @Override
    public void deleteObject(String objectKey) {
        throw new MediaUnavailableException(DISABLED_MESSAGE);
    }
}
