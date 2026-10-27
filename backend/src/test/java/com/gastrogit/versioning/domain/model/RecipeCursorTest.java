package com.gastrogit.versioning.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Base64;
import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class RecipeCursorTest {

    @Test
    @DisplayName("roundtrips Instant and UUID accurately")
    void roundtripValidCursor() {
        Instant now = Instant.parse("2026-10-24T12:30:00.123456Z");
        UUID id = UUID.fromString("11111111-2222-3333-4444-555555555555");
        RecipeCursor cursor = new RecipeCursor(now, id);

        String encoded = cursor.encode();
        assertThat(encoded).isNotNull().isNotBlank();

        RecipeCursor decoded = RecipeCursor.decode(encoded);
        assertThat(decoded).isNotNull();
        assertThat(decoded.createdAt()).isEqualTo(now);
        assertThat(decoded.id()).isEqualTo(id);
        assertThat(decoded).isEqualTo(cursor);
    }

    @Test
    @DisplayName("returns null when encoding cursor with null createdAt or id")
    void encodeWithNullFieldReturnsNull() {
        RecipeCursor nullCreatedAt = new RecipeCursor(null, UUID.randomUUID());
        RecipeCursor nullId = new RecipeCursor(Instant.now(), null);

        assertThat(nullCreatedAt.encode()).isNull();
        assertThat(nullId.encode()).isNull();
    }

    @Test
    @DisplayName("returns null when decoding null, empty, or blank string")
    void decodeBlankReturnsNull() {
        assertThat(RecipeCursor.decode(null)).isNull();
        assertThat(RecipeCursor.decode("")).isNull();
        assertThat(RecipeCursor.decode("   ")).isNull();
    }

    @Test
    @DisplayName("throws IllegalArgumentException when decoding non-Base64 cursor")
    void decodeInvalidBase64Throws() {
        assertThatThrownBy(() -> RecipeCursor.decode("not-a-valid-base64!"))
                .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    @DisplayName("throws IllegalArgumentException when decoding Base64 without separator")
    void decodeWithoutSeparatorThrows() {
        String noSeparator =
                Base64.getUrlEncoder().withoutPadding().encodeToString("justAString".getBytes(StandardCharsets.UTF_8));
        assertThatThrownBy(() -> RecipeCursor.decode(noSeparator)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    @DisplayName("throws IllegalArgumentException when separator is at the beginning or end")
    void decodeWithSeparatorAtBoundaryThrows() {
        UUID id = UUID.randomUUID();
        String leadingHash =
                Base64.getUrlEncoder().withoutPadding().encodeToString(("#" + id).getBytes(StandardCharsets.UTF_8));
        assertThatThrownBy(() -> RecipeCursor.decode(leadingHash)).isInstanceOf(IllegalArgumentException.class);

        Instant now = Instant.now();
        String trailingHash =
                Base64.getUrlEncoder().withoutPadding().encodeToString((now + "#").getBytes(StandardCharsets.UTF_8));
        assertThatThrownBy(() -> RecipeCursor.decode(trailingHash)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    @DisplayName("throws IllegalArgumentException when createdAt or id is malformed")
    void decodeWithMalformedDataThrows() {
        String invalidDate = Base64.getUrlEncoder()
                .withoutPadding()
                .encodeToString(("not-a-date#" + UUID.randomUUID()).getBytes(StandardCharsets.UTF_8));
        assertThatThrownBy(() -> RecipeCursor.decode(invalidDate)).isInstanceOf(IllegalArgumentException.class);

        String invalidUuid = Base64.getUrlEncoder()
                .withoutPadding()
                .encodeToString((Instant.now() + "#not-a-uuid").getBytes(StandardCharsets.UTF_8));
        assertThatThrownBy(() -> RecipeCursor.decode(invalidUuid)).isInstanceOf(IllegalArgumentException.class);
    }
}
