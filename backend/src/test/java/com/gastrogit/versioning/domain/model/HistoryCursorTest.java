package com.gastrogit.versioning.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.nio.charset.StandardCharsets;
import java.util.Base64;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class HistoryCursorTest {

    @Test
    @DisplayName("should round-trip non-negative offset accurately")
    void shouldRoundTripNonNegativeOffset() {
        int offset = 40;
        HistoryCursor cursor = new HistoryCursor(offset);
        String encoded = cursor.encode();

        assertThat(encoded).isNotBlank();

        HistoryCursor decoded = HistoryCursor.decode(encoded);
        assertThat(decoded).isNotNull();
        assertThat(decoded.offset()).isEqualTo(offset);
    }

    @Test
    @DisplayName("should reject negative offset in constructor")
    void shouldRejectNegativeOffsetInConstructor() {
        assertThatThrownBy(() -> new HistoryCursor(-1))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Offset must be non-negative");
    }

    @Test
    @DisplayName("should return null when decoding null or blank string")
    void shouldReturnNullWhenDecodingNullOrBlank() {
        assertThat(HistoryCursor.decode(null)).isNull();
        assertThat(HistoryCursor.decode("")).isNull();
        assertThat(HistoryCursor.decode("   ")).isNull();
    }

    @Test
    @DisplayName("should reject negative offset in decoded payload")
    void shouldRejectNegativeOffsetInDecodedPayload() {
        String negativeEncoded = Base64.getUrlEncoder()
                .withoutPadding()
                .encodeToString("-10".getBytes(StandardCharsets.UTF_8));

        assertThatThrownBy(() -> HistoryCursor.decode(negativeEncoded))
                .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    @DisplayName("should reject invalid non-numeric payload")
    void shouldRejectInvalidNonNumericPayload() {
        String invalidEncoded = Base64.getUrlEncoder()
                .withoutPadding()
                .encodeToString("not-a-number".getBytes(StandardCharsets.UTF_8));

        assertThatThrownBy(() -> HistoryCursor.decode(invalidEncoded))
                .isInstanceOf(IllegalArgumentException.class);
    }
}
