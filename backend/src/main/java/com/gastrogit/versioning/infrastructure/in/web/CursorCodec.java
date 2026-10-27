package com.gastrogit.versioning.infrastructure.in.web;

import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Base64;
import java.util.UUID;

/**
 * Encodes and decodes opaque Base64URL pagination cursors for recipe lists and commit history.
 */
public final class CursorCodec {

    private CursorCodec() {}

    public record RecipeCursor(Instant createdAt, UUID id) {}

    public static String encodeRecipeCursor(Instant createdAt, UUID id) {
        return new com.gastrogit.versioning.domain.model.RecipeCursor(createdAt, id).encode();
    }

    public static RecipeCursor decodeRecipeCursor(String cursor) {
        var domainCursor = com.gastrogit.versioning.domain.model.RecipeCursor.decode(cursor);
        if (domainCursor == null) {
            return null;
        }
        return new RecipeCursor(domainCursor.createdAt(), domainCursor.id());
    }

    public static String encodeOffsetCursor(int offset) {
        if (offset < 0) {
            throw new IllegalArgumentException("Offset must be non-negative");
        }
        String payload = Integer.toString(offset);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(payload.getBytes(StandardCharsets.UTF_8));
    }

    public static Integer decodeOffsetCursor(String cursor) {
        if (cursor == null || cursor.isBlank()) {
            return null;
        }
        try {
            byte[] bytes = Base64.getUrlDecoder().decode(cursor);
            String raw = new String(bytes, StandardCharsets.UTF_8);
            int offset = Integer.parseInt(raw);
            if (offset < 0) {
                throw new IllegalArgumentException("Offset must be non-negative");
            }
            return offset;
        } catch (IllegalArgumentException e) {
            throw e;
        } catch (Exception e) {
            throw new IllegalArgumentException("Invalid offset cursor: " + cursor, e);
        }
    }
}
