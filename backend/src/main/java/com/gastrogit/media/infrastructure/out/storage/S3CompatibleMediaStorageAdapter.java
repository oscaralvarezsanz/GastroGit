package com.gastrogit.media.infrastructure.out.storage;

import com.gastrogit.media.application.port.out.MediaStoragePort;
import com.gastrogit.media.domain.exception.MediaUnavailableException;
import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import java.io.IOException;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import software.amazon.awssdk.core.ResponseInputStream;
import software.amazon.awssdk.core.exception.SdkException;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.DeleteObjectRequest;
import software.amazon.awssdk.services.s3.model.GetObjectRequest;
import software.amazon.awssdk.services.s3.model.GetObjectResponse;
import software.amazon.awssdk.services.s3.model.HeadObjectRequest;
import software.amazon.awssdk.services.s3.model.HeadObjectResponse;
import software.amazon.awssdk.services.s3.model.NoSuchKeyException;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;
import software.amazon.awssdk.services.s3.model.S3Exception;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;
import software.amazon.awssdk.services.s3.presigner.model.GetObjectPresignRequest;
import software.amazon.awssdk.services.s3.presigner.model.PresignedGetObjectRequest;
import software.amazon.awssdk.services.s3.presigner.model.PresignedPutObjectRequest;
import software.amazon.awssdk.services.s3.presigner.model.PutObjectPresignRequest;

public class S3CompatibleMediaStorageAdapter implements MediaStoragePort {

    public static final int DEFAULT_MAX_CACHE_ENTRIES = 1000;

    private static final long HOUR_SECONDS = 3600L;
    private static final long TWO_HOURS_SECONDS = 7200L;
    private static final String PUBLIC_CACHE_CONTROL = "public, max-age=3600";
    private static final String PRIVATE_CACHE_CONTROL = "private, max-age=3600";

    private final S3Client s3Client;
    private final S3Presigner s3Presigner;
    private final String bucket;
    private final Clock clock;
    private final Map<CacheKey, SignedMediaUrl> urlCache;

    public S3CompatibleMediaStorageAdapter(S3Client s3Client, S3Presigner s3Presigner, String bucket, Clock clock) {
        this(s3Client, s3Presigner, bucket, clock, DEFAULT_MAX_CACHE_ENTRIES);
    }

    public S3CompatibleMediaStorageAdapter(
            S3Client s3Client, S3Presigner s3Presigner, String bucket, Clock clock, int maxCacheEntries) {
        if (maxCacheEntries < 1) {
            throw new IllegalArgumentException("maxCacheEntries must be at least 1");
        }
        this.s3Client = Objects.requireNonNull(s3Client, "s3Client must not be null");
        this.s3Presigner = Objects.requireNonNull(s3Presigner, "s3Presigner must not be null");
        this.bucket = Objects.requireNonNull(bucket, "bucket must not be null");
        this.clock = Objects.requireNonNull(clock, "clock must not be null");
        this.urlCache = new LinkedHashMap<>(16, 0.75f, true) {
            @Override
            protected boolean removeEldestEntry(Map.Entry<CacheKey, SignedMediaUrl> eldest) {
                return size() > maxCacheEntries;
            }
        };
    }

    @Override
    public boolean isEnabled() {
        return true;
    }

    @Override
    public PresignedPut presignPut(String objectKey, String contentType, long sizeBytes, Duration ttl) {
        try {
            PutObjectRequest putRequest = PutObjectRequest.builder()
                    .bucket(bucket)
                    .key(objectKey)
                    .contentType(contentType)
                    .contentLength(sizeBytes)
                    .build();
            PutObjectPresignRequest presignRequest = PutObjectPresignRequest.builder()
                    .signatureDuration(ttl)
                    .putObjectRequest(putRequest)
                    .build();
            PresignedPutObjectRequest presigned = s3Presigner.presignPutObject(presignRequest);
            Instant expiresAt = presigned.expiration() != null
                    ? presigned.expiration()
                    : clock.instant().plus(ttl);
            Map<String, String> requiredHeaders =
                    Map.of("Content-Type", contentType, "Content-Length", String.valueOf(sizeBytes));
            return new PresignedPut(presigned.url().toString(), requiredHeaders, expiresAt);
        } catch (SdkException ex) {
            throw new MediaUnavailableException("Failed to create presigned upload URL", ex);
        }
    }

    @Override
    public SignedMediaUrl presignGet(String objectKey, CacheVisibility visibility) {
        Objects.requireNonNull(visibility, "visibility must not be null");
        Instant now = clock.instant();
        long bucketHourEpochSecond = (now.getEpochSecond() / HOUR_SECONDS) * HOUR_SECONDS;
        CacheKey cacheKey = new CacheKey(objectKey, bucketHourEpochSecond, visibility);

        synchronized (urlCache) {
            SignedMediaUrl cached = urlCache.get(cacheKey);
            if (cached != null) {
                return cached;
            }
            Instant expiresAt = Instant.ofEpochSecond(bucketHourEpochSecond + TWO_HOURS_SECONDS);
            Duration signatureDuration = Duration.between(now, expiresAt);
            String cacheControl = visibility == CacheVisibility.PUBLIC ? PUBLIC_CACHE_CONTROL : PRIVATE_CACHE_CONTROL;
            try {
                GetObjectRequest getRequest = GetObjectRequest.builder()
                        .bucket(bucket)
                        .key(objectKey)
                        .responseCacheControl(cacheControl)
                        .build();
                GetObjectPresignRequest presignRequest = GetObjectPresignRequest.builder()
                        .signatureDuration(signatureDuration)
                        .getObjectRequest(getRequest)
                        .build();
                PresignedGetObjectRequest presigned = s3Presigner.presignGetObject(presignRequest);
                SignedMediaUrl signedUrl = new SignedMediaUrl(presigned.url().toString(), expiresAt);
                urlCache.put(cacheKey, signedUrl);
                return signedUrl;
            } catch (SdkException ex) {
                throw new MediaUnavailableException("Failed to create presigned download URL", ex);
            }
        }
    }

    @Override
    public Optional<StoredObjectHead> headObject(String objectKey) {
        try {
            HeadObjectResponse response = s3Client.headObject(
                    HeadObjectRequest.builder().bucket(bucket).key(objectKey).build());
            return Optional.of(new StoredObjectHead(response.contentLength(), response.contentType()));
        } catch (NoSuchKeyException ex) {
            return Optional.empty();
        } catch (S3Exception ex) {
            if (ex.statusCode() == 404) {
                return Optional.empty();
            }
            throw new MediaUnavailableException("Failed to inspect media object", ex);
        } catch (SdkException ex) {
            throw new MediaUnavailableException("Media storage unavailable", ex);
        }
    }

    @Override
    public Optional<byte[]> readHeaderBytes(String objectKey, int maxBytes) {
        if (maxBytes <= 0) {
            return Optional.of(new byte[0]);
        }
        GetObjectRequest getRequest = GetObjectRequest.builder()
                .bucket(bucket)
                .key(objectKey)
                .range("bytes=0-" + (maxBytes - 1))
                .build();
        try (ResponseInputStream<GetObjectResponse> stream = s3Client.getObject(getRequest)) {
            return Optional.of(stream.readNBytes(maxBytes));
        } catch (NoSuchKeyException ex) {
            return Optional.empty();
        } catch (S3Exception ex) {
            if (ex.statusCode() == 404 || ex.statusCode() == 416) {
                return Optional.empty();
            }
            throw new MediaUnavailableException("Failed to read media object header", ex);
        } catch (SdkException | IOException ex) {
            throw new MediaUnavailableException("Media storage unavailable", ex);
        }
    }

    @Override
    public void deleteObject(String objectKey) {
        try {
            s3Client.deleteObject(
                    DeleteObjectRequest.builder().bucket(bucket).key(objectKey).build());
        } catch (NoSuchKeyException ex) {
            // Idempotent delete: missing object is already gone
        } catch (S3Exception ex) {
            if (ex.statusCode() == 404) {
                return;
            }
            throw new MediaUnavailableException("Failed to delete media object", ex);
        } catch (SdkException ex) {
            throw new MediaUnavailableException("Media storage unavailable", ex);
        }
    }

    private record CacheKey(String objectKey, long bucketHourEpochSecond, CacheVisibility visibility) {}
}
