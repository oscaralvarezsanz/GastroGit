package com.gastrogit.media.domain.model;

import com.gastrogit.media.domain.exception.InvalidMediaException;
import java.time.Instant;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class MediaAsset {

    public static final Set<String> ALLOWED_CONTENT_TYPES = Set.of("image/webp", "image/jpeg", "image/png");
    public static final long MAX_RECIPE_PHOTO_BYTES = 2_097_152L;
    public static final long MAX_AVATAR_BYTES = 524_288L;
    public static final int MAX_RECIPE_PHOTO_DIMENSION = 2048;
    public static final int MAX_AVATAR_DIMENSION = 1024;

    private static final Pattern SHA256_PATTERN = Pattern.compile("\\A[0-9a-f]{64}\\z");

    UUID id;
    UUID ownerUserId;
    MediaPurpose purpose;
    MediaStatus status;
    String objectKey;
    String contentType;
    long sizeBytes;
    String sha256;
    Integer width;
    Integer height;
    Instant createdAt;
    Instant confirmedAt;

    public MediaAsset(
            UUID id,
            UUID ownerUserId,
            MediaPurpose purpose,
            MediaStatus status,
            String objectKey,
            String contentType,
            long sizeBytes,
            String sha256,
            Integer width,
            Integer height,
            Instant createdAt,
            Instant confirmedAt) {
        if (id == null) {
            throw new InvalidMediaException("Media id must not be null");
        }
        if (ownerUserId == null) {
            throw new InvalidMediaException("Media ownerUserId must not be null");
        }
        if (purpose == null) {
            throw new InvalidMediaException("Media purpose must not be null");
        }
        if (status == null) {
            throw new InvalidMediaException("Media status must not be null");
        }
        validateContentType(contentType);
        if (objectKey == null || objectKey.isBlank()) {
            throw new InvalidMediaException("Media objectKey must not be blank");
        }
        validateSizeBytes(purpose, sizeBytes);
        validateSha256(sha256);
        validateDimension(purpose, "width", width);
        validateDimension(purpose, "height", height);
        if (createdAt == null) {
            throw new InvalidMediaException("Media createdAt must not be null");
        }

        this.id = id;
        this.ownerUserId = ownerUserId;
        this.purpose = purpose;
        this.status = status;
        this.objectKey = objectKey;
        this.contentType = contentType;
        this.sizeBytes = sizeBytes;
        this.sha256 = sha256;
        this.width = width;
        this.height = height;
        this.createdAt = createdAt;
        this.confirmedAt = confirmedAt;
    }

    public static MediaAsset createPending(
            UUID id,
            UUID ownerUserId,
            MediaPurpose purpose,
            String contentType,
            long sizeBytes,
            String sha256,
            Integer width,
            Integer height,
            Instant createdAt) {
        String objectKey = buildObjectKey(purpose, ownerUserId, id, contentType);
        return new MediaAsset(
                id,
                ownerUserId,
                purpose,
                MediaStatus.PENDING,
                objectKey,
                contentType,
                sizeBytes,
                sha256,
                width,
                height,
                createdAt,
                null);
    }

    public static String buildObjectKey(MediaPurpose purpose, UUID ownerUserId, UUID mediaId, String contentType) {
        if (purpose == null) {
            throw new InvalidMediaException("Media purpose must not be null");
        }
        if (ownerUserId == null) {
            throw new InvalidMediaException("Media ownerUserId must not be null");
        }
        if (mediaId == null) {
            throw new InvalidMediaException("Media id must not be null");
        }
        String prefix = purpose == MediaPurpose.AVATAR ? "avatars" : "recipes";
        String extension = extensionForContentType(contentType);
        return prefix + "/" + ownerUserId + "/" + mediaId + "." + extension;
    }

    public static void validateContentType(String contentType) {
        if (contentType == null || !ALLOWED_CONTENT_TYPES.contains(contentType)) {
            throw new InvalidMediaException("Unsupported media content type: " + contentType);
        }
    }

    public static long maxBytesFor(MediaPurpose purpose) {
        return purpose == MediaPurpose.AVATAR ? MAX_AVATAR_BYTES : MAX_RECIPE_PHOTO_BYTES;
    }

    public static int maxDimensionFor(MediaPurpose purpose) {
        return purpose == MediaPurpose.AVATAR ? MAX_AVATAR_DIMENSION : MAX_RECIPE_PHOTO_DIMENSION;
    }

    private static String extensionForContentType(String contentType) {
        validateContentType(contentType);
        return switch (contentType) {
            case "image/webp" -> "webp";
            case "image/jpeg" -> "jpg";
            case "image/png" -> "png";
            default -> throw new InvalidMediaException("Unsupported media content type: " + contentType);
        };
    }

    private static void validateSizeBytes(MediaPurpose purpose, long sizeBytes) {
        long maxBytes = maxBytesFor(purpose);
        if (sizeBytes < 1 || sizeBytes > maxBytes) {
            throw new InvalidMediaException(
                    "Media sizeBytes for " + purpose + " must be between 1 and " + maxBytes + ", got: " + sizeBytes);
        }
    }

    private static void validateSha256(String sha256) {
        if (sha256 == null || !SHA256_PATTERN.matcher(sha256).matches()) {
            throw new InvalidMediaException("Media sha256 must be 64 lowercase hex characters");
        }
    }

    private static void validateDimension(MediaPurpose purpose, String field, Integer value) {
        if (value == null) {
            return;
        }
        int maxDimension = maxDimensionFor(purpose);
        if (value < 1 || value > maxDimension) {
            throw new InvalidMediaException("Media " + field + " for " + purpose + " must be between 1 and "
                    + maxDimension + ", got: " + value);
        }
    }

    public MediaAsset markReady(Instant confirmedAt) {
        if (status == MediaStatus.DELETED) {
            throw new InvalidMediaException("Cannot mark deleted media asset as READY: " + id);
        }
        if (confirmedAt == null) {
            throw new InvalidMediaException("Media confirmedAt must not be null");
        }
        if (status == MediaStatus.READY) {
            return this;
        }
        return toBuilder().status(MediaStatus.READY).confirmedAt(confirmedAt).build();
    }

    public MediaAsset markDeleted() {
        if (status == MediaStatus.DELETED) {
            return this;
        }
        return toBuilder().status(MediaStatus.DELETED).build();
    }

    public boolean isOwnedBy(UUID userId) {
        return userId != null && ownerUserId.equals(userId);
    }

    public boolean isReady() {
        return status == MediaStatus.READY;
    }

    public boolean isPending() {
        return status == MediaStatus.PENDING;
    }

    public boolean isDeleted() {
        return status == MediaStatus.DELETED;
    }
}
