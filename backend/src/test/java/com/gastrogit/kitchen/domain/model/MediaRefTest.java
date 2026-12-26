package com.gastrogit.kitchen.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.kitchen.domain.exception.InvalidMediaRefException;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

class MediaRefTest {

    private static final String VALID_SHA256 = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef";

    @Test
    void shouldCreateValidHydratedMediaRefAndNormalizeAltText() {
        UUID mediaId = UUID.randomUUID();

        MediaRef mediaRef = MediaRef.builder()
                .mediaId(mediaId)
                .sha256(VALID_SHA256)
                .width(1200)
                .height(800)
                .altText("  Golden   crispy   crust  ")
                .build();

        assertThat(mediaRef.getMediaId()).isEqualTo(mediaId);
        assertThat(mediaRef.getSha256()).isEqualTo(VALID_SHA256);
        assertThat(mediaRef.getWidth()).isEqualTo(1200);
        assertThat(mediaRef.getHeight()).isEqualTo(800);
        assertThat(mediaRef.getAltText()).isEqualTo("Golden crispy crust");
        assertThat(mediaRef.toCanonicalString()).isEqualTo(mediaId + "|" + VALID_SHA256 + "|Golden crispy crust");
    }

    @Test
    void shouldNormalizeBlankAltTextToNullAndFormatCanonicalStringWithEmptyAltText() {
        UUID mediaId = UUID.randomUUID();

        MediaRef mediaRef = MediaRef.builder()
                .mediaId(mediaId)
                .sha256(VALID_SHA256)
                .width(1)
                .height(4096)
                .altText("   \t\n  ")
                .build();

        assertThat(mediaRef.getAltText()).isNull();
        assertThat(mediaRef.toCanonicalString()).isEqualTo(mediaId + "|" + VALID_SHA256 + "|");
    }

    @Test
    void shouldCreateUnhydratedReferenceAndRejectCanonicalStringUntilHydrated() {
        UUID mediaId = UUID.randomUUID();

        MediaRef unhydrated = MediaRef.forReference(mediaId, "Crust");

        assertThat(unhydrated.getMediaId()).isEqualTo(mediaId);
        assertThat(unhydrated.getSha256()).isNull();
        assertThat(unhydrated.getWidth()).isNull();
        assertThat(unhydrated.getHeight()).isNull();
        assertThat(unhydrated.getAltText()).isEqualTo("Crust");

        assertThatThrownBy(unhydrated::toCanonicalString).isInstanceOf(InvalidMediaRefException.class);

        MediaRef hydrated = unhydrated.withAuthoritativeMetadata(VALID_SHA256, 1024, 768);

        assertThat(hydrated.getMediaId()).isEqualTo(mediaId);
        assertThat(hydrated.getAltText()).isEqualTo("Crust");
        assertThat(hydrated.getSha256()).isEqualTo(VALID_SHA256);
        assertThat(hydrated.getWidth()).isEqualTo(1024);
        assertThat(hydrated.getHeight()).isEqualTo(768);
        assertThat(hydrated.toCanonicalString()).isEqualTo(mediaId + "|" + VALID_SHA256 + "|Crust");
    }

    @Test
    void shouldRejectNullMediaId() {
        assertThatThrownBy(() ->
                        MediaRef.builder().mediaId(null).sha256(VALID_SHA256).build())
                .isInstanceOf(InvalidMediaRefException.class);
    }

    @ParameterizedTest
    @ValueSource(
            strings = {
                "",
                "   ",
                "abc",
                "0123456789ABCDEF0123456789ABCDEF0123456789ABCDEF0123456789ABCDEF",
                "zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz",
                "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcde",
                "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef0"
            })
    void shouldRejectInvalidSha256(String invalidSha256) {
        UUID mediaId = UUID.randomUUID();

        assertThatThrownBy(() -> MediaRef.builder()
                        .mediaId(mediaId)
                        .sha256(invalidSha256)
                        .build())
                .isInstanceOf(InvalidMediaRefException.class);
    }

    @ParameterizedTest
    @ValueSource(ints = {0, -1, 4097})
    void shouldRejectOutOfRangeDimensions(int invalidDimension) {
        UUID mediaId = UUID.randomUUID();

        assertThatThrownBy(() -> MediaRef.builder()
                        .mediaId(mediaId)
                        .sha256(VALID_SHA256)
                        .width(invalidDimension)
                        .height(800)
                        .build())
                .isInstanceOf(InvalidMediaRefException.class);

        assertThatThrownBy(() -> MediaRef.builder()
                        .mediaId(mediaId)
                        .sha256(VALID_SHA256)
                        .width(800)
                        .height(invalidDimension)
                        .build())
                .isInstanceOf(InvalidMediaRefException.class);
    }

    @Test
    void shouldRejectAltTextContainingPipe() {
        UUID mediaId = UUID.randomUUID();

        assertThatThrownBy(() -> MediaRef.builder()
                        .mediaId(mediaId)
                        .sha256(VALID_SHA256)
                        .altText("Pasta | close-up")
                        .build())
                .isInstanceOf(InvalidMediaRefException.class);
    }

    @Test
    void shouldRejectAltTextOver200Chars() {
        UUID mediaId = UUID.randomUUID();
        String tooLong = "a".repeat(201);

        assertThatThrownBy(() -> MediaRef.builder()
                        .mediaId(mediaId)
                        .sha256(VALID_SHA256)
                        .altText(tooLong)
                        .build())
                .isInstanceOf(InvalidMediaRefException.class);

        String boundary200 = "a".repeat(200);
        MediaRef validBoundary = MediaRef.builder()
                .mediaId(mediaId)
                .sha256(VALID_SHA256)
                .altText(boundary200)
                .build();
        assertThat(validBoundary.getAltText()).hasSize(200);
    }
}
