package com.gastrogit.versioning.domain.model;

import java.nio.charset.StandardCharsets;
import java.util.Base64;

/**
 * Pure domain representation of an opaque Base64URL pagination cursor for commit history.
 */
public record HistoryCursor(int offset) {

    public HistoryCursor {
        if (offset < 0) {
            throw new IllegalArgumentException("Offset must be non-negative");
        }
    }

    public String encode() {
        String payload = Integer.toString(offset);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(payload.getBytes(StandardCharsets.UTF_8));
    }

    public static HistoryCursor decode(String cursor) {
        if (cursor == null || cursor.isBlank()) {
            return null;
        }
        try {
            byte[] bytes = Base64.getUrlDecoder().decode(cursor);
            String raw = new String(bytes, StandardCharsets.UTF_8);
            int offset = Integer.parseInt(raw);
            return new HistoryCursor(offset);
        } catch (IllegalArgumentException e) {
            throw e;
        } catch (Exception e) {
            throw new IllegalArgumentException("Invalid history cursor: " + cursor, e);
        }
    }
}
