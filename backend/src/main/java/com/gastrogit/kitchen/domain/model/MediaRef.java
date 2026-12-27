package com.gastrogit.kitchen.domain.model;

import com.gastrogit.kitchen.domain.exception.InvalidMediaRefException;
import java.util.UUID;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class MediaRef {

    public static final int MIN_DIMENSION = 1;
    public static final int MAX_DIMENSION = 4096;
    public static final int MAX_ALT_TEXT_LENGTH = 200;

    private static final Pattern SHA256_PATTERN = Pattern.compile("^[0-9a-f]{64}$");
    private static final Pattern WHITESPACE = Pattern.compile("\\s+");

    UUID mediaId;
    String sha256;
    Integer width;
    Integer height;
    String altText;

    public MediaRef(UUID mediaId, String sha256, Integer width, Integer height, String altText) {
        if (mediaId == null) {
            throw new InvalidMediaRefException("Media id must not be null");
        }
        if (sha256 != null && !SHA256_PATTERN.matcher(sha256).matches()) {
            throw new InvalidMediaRefException("Media sha256 must be 64 lowercase hex characters");
        }
        if (width != null && (width < MIN_DIMENSION || width > MAX_DIMENSION)) {
            throw new InvalidMediaRefException(
                    "Media width must be between " + MIN_DIMENSION + " and " + MAX_DIMENSION + ", got: " + width);
        }
        if (height != null && (height < MIN_DIMENSION || height > MAX_DIMENSION)) {
            throw new InvalidMediaRefException(
                    "Media height must be between " + MIN_DIMENSION + " and " + MAX_DIMENSION + ", got: " + height);
        }

        String resolvedAltText = null;
        if (altText != null) {
            String normAltText = WHITESPACE.matcher(altText.trim()).replaceAll(" ");
            if (!normAltText.isEmpty()) {
                if (normAltText.contains("|")) {
                    throw new InvalidMediaRefException("Media altText must not contain '|'");
                }
                if (normAltText.length() > MAX_ALT_TEXT_LENGTH) {
                    throw new InvalidMediaRefException(
                            "Media altText must not exceed " + MAX_ALT_TEXT_LENGTH + " characters");
                }
                resolvedAltText = normAltText;
            }
        }

        this.mediaId = mediaId;
        this.sha256 = sha256;
        this.width = width;
        this.height = height;
        this.altText = resolvedAltText;
    }

    public static MediaRef forReference(UUID mediaId, String altText) {
        return new MediaRef(mediaId, null, null, null, altText);
    }

    public MediaRef withAuthoritativeMetadata(String sha256, Integer width, Integer height) {
        return toBuilder().sha256(sha256).width(width).height(height).build();
    }

    public String toCanonicalString() {
        if (sha256 == null) {
            throw new InvalidMediaRefException("Cannot canonicalize unhydrated MediaRef without sha256");
        }
        return mediaId + "|" + sha256 + "|" + (altText != null ? altText : "");
    }
}
