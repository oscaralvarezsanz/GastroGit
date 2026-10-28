package com.gastrogit.discovery.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class DiscoveryCursorTest {

    @Test
    @DisplayName("encode and decode round-trip successfully")
    void encodeAndDecodeRoundTrip() {
        Instant now = Instant.parse("2026-10-27T20:15:30.123456Z");
        UUID id = UUID.randomUUID();
        DiscoveryCursor cursor = new DiscoveryCursor(now, id);

        String encoded = cursor.encode();
        assertThat(encoded).isNotBlank();

        DiscoveryCursor decoded = DiscoveryCursor.decode(encoded);
        assertThat(decoded).isEqualTo(cursor);
        assertThat(decoded.createdAt()).isEqualTo(now);
        assertThat(decoded.id()).isEqualTo(id);
    }

    @Test
    @DisplayName("encode returns null when fields are null")
    void encodeReturnsNullWhenFieldsAreNull() {
        assertThat(new DiscoveryCursor(null, UUID.randomUUID()).encode()).isNull();
        assertThat(new DiscoveryCursor(Instant.now(), null).encode()).isNull();
    }

    @Test
    @DisplayName("decode returns null for null or blank string")
    void decodeReturnsNullForNullOrBlank() {
        assertThat(DiscoveryCursor.decode(null)).isNull();
        assertThat(DiscoveryCursor.decode("")).isNull();
        assertThat(DiscoveryCursor.decode("   ")).isNull();
    }

    @Test
    @DisplayName("decode throws IllegalArgumentException for malformed cursor")
    void decodeThrowsOnMalformedCursor() {
        assertThatThrownBy(() -> DiscoveryCursor.decode("invalidBase64!@#"))
                .isInstanceOf(IllegalArgumentException.class);

        // Valid base64 but missing separator
        String withoutHash = java.util.Base64.getUrlEncoder().encodeToString("no-separator".getBytes());
        assertThatThrownBy(() -> DiscoveryCursor.decode(withoutHash))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Invalid cursor format");

        // Invalid timestamp
        String invalidTimestamp =
                java.util.Base64.getUrlEncoder().encodeToString(("invalid-date#" + UUID.randomUUID()).getBytes());
        assertThatThrownBy(() -> DiscoveryCursor.decode(invalidTimestamp))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Invalid pagination cursor");
    }
}
