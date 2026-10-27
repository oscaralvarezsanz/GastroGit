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
        return new com.gastrogit.versioning.domain.model.HistoryCursor(offset).encode();
    }

    public static Integer decodeOffsetCursor(String cursor) {
        var domainCursor = com.gastrogit.versioning.domain.model.HistoryCursor.decode(cursor);
        return domainCursor != null ? domainCursor.offset() : null;
    }
}
