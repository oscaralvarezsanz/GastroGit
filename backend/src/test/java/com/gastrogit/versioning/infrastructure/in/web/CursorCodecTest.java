package com.gastrogit.versioning.infrastructure.in.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;

class CursorCodecTest {

    @Nested
    @DisplayName("Recipe Cursor (createdAt, id)")
    class RecipeCursorTests {

        @Test
        @DisplayName("roundtrips Instant and UUID accurately")
        void roundtripValidCursor() {
            Instant now = Instant.parse("2026-10-24T12:30:00.123456Z");
            UUID id = UUID.fromString("11111111-2222-3333-4444-555555555555");

            String encoded = CursorCodec.encodeRecipeCursor(now, id);
            assertThat(encoded).isNotNull().isNotBlank();

            CursorCodec.RecipeCursor decoded = CursorCodec.decodeRecipeCursor(encoded);
            assertThat(decoded).isNotNull();
            assertThat(decoded.createdAt()).isEqualTo(now);
            assertThat(decoded.id()).isEqualTo(id);
        }

        @Test
        @DisplayName("returns null when encoding null parameters")
        void encodeNullReturnsNull() {
            assertThat(CursorCodec.encodeRecipeCursor(null, UUID.randomUUID())).isNull();
            assertThat(CursorCodec.encodeRecipeCursor(Instant.now(), null)).isNull();
        }

        @Test
        @DisplayName("returns null when decoding null or blank cursor")
        void decodeBlankReturnsNull() {
            assertThat(CursorCodec.decodeRecipeCursor(null)).isNull();
            assertThat(CursorCodec.decodeRecipeCursor("")).isNull();
            assertThat(CursorCodec.decodeRecipeCursor("   ")).isNull();
        }

        @Test
        @DisplayName("rejects malformed or non-Base64 cursor")
        void decodeMalformedThrows() {
            assertThatThrownBy(() -> CursorCodec.decodeRecipeCursor("not-a-valid-base64!"))
                    .isInstanceOf(IllegalArgumentException.class);

            // Base64 without '#' separator
            String noSeparator = java.util.Base64.getUrlEncoder()
                    .encodeToString("justAString".getBytes(java.nio.charset.StandardCharsets.UTF_8));
            assertThatThrownBy(() -> CursorCodec.decodeRecipeCursor(noSeparator))
                    .isInstanceOf(IllegalArgumentException.class);
        }
    }

    @Nested
    @DisplayName("Offset Cursor (int offset)")
    class OffsetCursorTests {

        @Test
        @DisplayName("roundtrips non-negative offset accurately")
        void roundtripOffset() {
            int offset = 42;
            String encoded = CursorCodec.encodeOffsetCursor(offset);
            assertThat(encoded).isNotNull();

            Integer decoded = CursorCodec.decodeOffsetCursor(encoded);
            assertThat(decoded).isEqualTo(offset);
        }

        @Test
        @DisplayName("rejects negative offset on encode and decode")
        void rejectNegativeOffset() {
            assertThatThrownBy(() -> CursorCodec.encodeOffsetCursor(-1)).isInstanceOf(IllegalArgumentException.class);

            String negativeEncoded = java.util.Base64.getUrlEncoder()
                    .encodeToString("-5".getBytes(java.nio.charset.StandardCharsets.UTF_8));
            assertThatThrownBy(() -> CursorCodec.decodeOffsetCursor(negativeEncoded))
                    .isInstanceOf(IllegalArgumentException.class);
        }

        @Test
        @DisplayName("returns null when decoding null or blank offset cursor")
        void decodeBlankOffsetReturnsNull() {
            assertThat(CursorCodec.decodeOffsetCursor(null)).isNull();
            assertThat(CursorCodec.decodeOffsetCursor("")).isNull();
            assertThat(CursorCodec.decodeOffsetCursor("   ")).isNull();
        }
    }
}
