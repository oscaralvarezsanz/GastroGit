package com.gastrogit.media.infrastructure.out.storage;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.media.application.port.out.MediaStoragePort.PresignedPut;
import com.gastrogit.media.application.port.out.MediaStoragePort.StoredObjectHead;
import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import java.net.URI;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicReference;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.DeleteObjectRequest;
import software.amazon.awssdk.services.s3.model.HeadObjectRequest;
import software.amazon.awssdk.services.s3.model.NoSuchKeyException;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;
import software.amazon.awssdk.services.s3.presigner.model.GetObjectPresignRequest;
import software.amazon.awssdk.services.s3.presigner.model.PresignedGetObjectRequest;
import software.amazon.awssdk.services.s3.presigner.model.PresignedPutObjectRequest;
import software.amazon.awssdk.services.s3.presigner.model.PutObjectPresignRequest;

class S3CompatibleMediaStorageAdapterTest {

    private static final String BUCKET = "gastrogit-media-local";
    private static final String OBJECT_KEY = "recipes/user-1/photo-1.webp";

    private final S3Client s3Client = mock(S3Client.class);
    private final S3Presigner s3Presigner = mock(S3Presigner.class);
    private final AtomicReference<Instant> currentInstant =
            new AtomicReference<>(Instant.parse("2026-12-26T14:05:00Z"));
    private final Clock mutableClock = new Clock() {
        @Override
        public ZoneId getZone() {
            return ZoneOffset.UTC;
        }

        @Override
        public Clock withZone(ZoneId zone) {
            return this;
        }

        @Override
        public Instant instant() {
            return currentInstant.get();
        }
    };

    private S3CompatibleMediaStorageAdapter adapter;

    @BeforeEach
    void setUp() {
        currentInstant.set(Instant.parse("2026-12-26T14:05:00Z"));
        adapter = new S3CompatibleMediaStorageAdapter(s3Client, s3Presigner, BUCKET, mutableClock);
    }

    @Test
    void shouldReturnIdenticalCachedSignedGetUrlWithinSameUtcHourWindow() throws Exception {
        PresignedGetObjectRequest publicPresigned = mock(PresignedGetObjectRequest.class);
        when(publicPresigned.url())
                .thenReturn(URI.create("https://r2.example.com/" + OBJECT_KEY + "?sig=public1")
                        .toURL());
        PresignedGetObjectRequest privatePresigned = mock(PresignedGetObjectRequest.class);
        when(privatePresigned.url())
                .thenReturn(URI.create("https://r2.example.com/" + OBJECT_KEY + "?sig=private1")
                        .toURL());
        when(s3Presigner.presignGetObject(any(GetObjectPresignRequest.class)))
                .thenReturn(publicPresigned, privatePresigned);

        SignedMediaUrl firstPublic = adapter.presignGet(OBJECT_KEY, CacheVisibility.PUBLIC);
        currentInstant.set(Instant.parse("2026-12-26T14:55:00Z"));
        SignedMediaUrl secondPublic = adapter.presignGet(OBJECT_KEY, CacheVisibility.PUBLIC);
        SignedMediaUrl privateUrl = adapter.presignGet(OBJECT_KEY, CacheVisibility.PRIVATE);

        assertThat(secondPublic).isEqualTo(firstPublic);
        assertThat(firstPublic.getUrl()).isEqualTo("https://r2.example.com/" + OBJECT_KEY + "?sig=public1");
        assertThat(firstPublic.getExpiresAt()).isEqualTo(Instant.parse("2026-12-26T16:00:00Z"));
        assertThat(privateUrl.getExpiresAt()).isEqualTo(Instant.parse("2026-12-26T16:00:00Z"));

        ArgumentCaptor<GetObjectPresignRequest> captor = ArgumentCaptor.forClass(GetObjectPresignRequest.class);
        verify(s3Presigner, times(2)).presignGetObject(captor.capture());
        assertThat(captor.getAllValues().get(0).getObjectRequest().responseCacheControl())
                .isEqualTo("public, max-age=3600");
        assertThat(captor.getAllValues().get(1).getObjectRequest().responseCacheControl())
                .isEqualTo("private, max-age=3600");
    }

    @Test
    void shouldRotateSignedGetUrlAtNextUtcHourBoundary() throws Exception {
        PresignedGetObjectRequest firstPresigned = mock(PresignedGetObjectRequest.class);
        when(firstPresigned.url())
                .thenReturn(URI.create("https://r2.example.com/" + OBJECT_KEY + "?sig=hour14")
                        .toURL());
        PresignedGetObjectRequest secondPresigned = mock(PresignedGetObjectRequest.class);
        when(secondPresigned.url())
                .thenReturn(URI.create("https://r2.example.com/" + OBJECT_KEY + "?sig=hour15")
                        .toURL());
        when(s3Presigner.presignGetObject(any(GetObjectPresignRequest.class)))
                .thenReturn(firstPresigned, secondPresigned);

        SignedMediaUrl first = adapter.presignGet(OBJECT_KEY, CacheVisibility.PUBLIC);
        currentInstant.set(Instant.parse("2026-12-26T15:01:00Z"));
        SignedMediaUrl second = adapter.presignGet(OBJECT_KEY, CacheVisibility.PUBLIC);

        assertThat(first.getExpiresAt()).isEqualTo(Instant.parse("2026-12-26T16:00:00Z"));
        assertThat(second.getExpiresAt()).isEqualTo(Instant.parse("2026-12-26T17:00:00Z"));
        assertThat(second.getUrl()).isEqualTo("https://r2.example.com/" + OBJECT_KEY + "?sig=hour15");
        verify(s3Presigner, times(2)).presignGetObject(any(GetObjectPresignRequest.class));
    }

    @Test
    void shouldPresignPutWithExactContentTypeAndContentLength() throws Exception {
        Instant expiration = Instant.parse("2026-12-26T14:10:00Z");
        PresignedPutObjectRequest presignedPut = mock(PresignedPutObjectRequest.class);
        when(presignedPut.url())
                .thenReturn(URI.create("https://r2.example.com/" + OBJECT_KEY + "?upload=1")
                        .toURL());
        when(presignedPut.expiration()).thenReturn(expiration);
        when(s3Presigner.presignPutObject(any(PutObjectPresignRequest.class))).thenReturn(presignedPut);

        PresignedPut result = adapter.presignPut(OBJECT_KEY, "image/webp", 24576L, Duration.ofMinutes(5));

        assertThat(result.url()).isEqualTo("https://r2.example.com/" + OBJECT_KEY + "?upload=1");
        assertThat(result.expiresAt()).isEqualTo(expiration);
        assertThat(result.requiredHeaders())
                .containsEntry("Content-Type", "image/webp")
                .containsEntry("Content-Length", "24576");

        ArgumentCaptor<PutObjectPresignRequest> captor = ArgumentCaptor.forClass(PutObjectPresignRequest.class);
        verify(s3Presigner).presignPutObject(captor.capture());
        assertThat(captor.getValue().signatureDuration()).isEqualTo(Duration.ofMinutes(5));
        assertThat(captor.getValue().putObjectRequest().bucket()).isEqualTo(BUCKET);
        assertThat(captor.getValue().putObjectRequest().key()).isEqualTo(OBJECT_KEY);
        assertThat(captor.getValue().putObjectRequest().contentType()).isEqualTo("image/webp");
        assertThat(captor.getValue().putObjectRequest().contentLength()).isEqualTo(24576L);
    }

    @Test
    void shouldTreatMissingObjectOnDeleteAsIdempotentSuccess() {
        when(s3Client.deleteObject(any(DeleteObjectRequest.class)))
                .thenThrow(NoSuchKeyException.builder().message("Missing").build());

        assertThatCode(() -> adapter.deleteObject(OBJECT_KEY)).doesNotThrowAnyException();
        verify(s3Client).deleteObject(any(DeleteObjectRequest.class));
    }

    @Test
    void shouldReturnEmptyOptionalWhenHeadObjectThrowsNoSuchKey() {
        when(s3Client.headObject(any(HeadObjectRequest.class)))
                .thenThrow(NoSuchKeyException.builder().message("Missing").build());

        Optional<StoredObjectHead> result = adapter.headObject(OBJECT_KEY);

        assertThat(result).isEmpty();
    }
}
