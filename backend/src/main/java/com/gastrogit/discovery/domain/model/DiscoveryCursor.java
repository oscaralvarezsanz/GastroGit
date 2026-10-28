package com.gastrogit.discovery.domain.model;

import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Base64;
import java.util.UUID;

/**
 * Pure domain representation of an opaque Base64URL pagination cursor for recipe discovery.
 */
public record DiscoveryCursor(Instant createdAt, UUID id) {

    public String encode() {
        if (createdAt == null || id == null) {
            return null;
        }
        String payload = createdAt.toString() + "#" + id;
        return Base64.getUrlEncoder().withoutPadding().encodeToString(payload.getBytes(StandardCharsets.UTF_8));
    }

    public static DiscoveryCursor decode(String cursor) {
        if (cursor == null || cursor.isBlank()) {
            return null;
        }
        try {
            byte[] bytes = Base64.getUrlDecoder().decode(cursor);
            String raw = new String(bytes, StandardCharsets.UTF_8);
            int separatorIdx = raw.indexOf('#');
            if (separatorIdx <= 0 || separatorIdx == raw.length() - 1) {
                throw new IllegalArgumentException("Invalid cursor format");
            }
            Instant createdAt = Instant.parse(raw.substring(0, separatorIdx));
            UUID id = UUID.fromString(raw.substring(separatorIdx + 1));
            return new DiscoveryCursor(createdAt, id);
        } catch (IllegalArgumentException e) {
            throw e;
        } catch (Exception e) {
            throw new IllegalArgumentException("Invalid pagination cursor: " + cursor, e);
        }
    }
}
