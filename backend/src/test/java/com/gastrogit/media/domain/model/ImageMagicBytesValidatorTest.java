package com.gastrogit.media.domain.model;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

class ImageMagicBytesValidatorTest {

    private static final byte[] VALID_WEBP_HEADER =
            new byte[] {'R', 'I', 'F', 'F', 0x12, 0x34, 0x56, 0x78, 'W', 'E', 'B', 'P'};
    private static final byte[] VALID_JPEG_HEADER = new byte[] {(byte) 0xFF, (byte) 0xD8, (byte) 0xFF, (byte) 0xE0};
    private static final byte[] VALID_PNG_HEADER =
            new byte[] {(byte) 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D};

    @Test
    void shouldAcceptValidWebpHeader() {
        assertThat(ImageMagicBytesValidator.matches("image/webp", VALID_WEBP_HEADER))
                .isTrue();
    }

    @Test
    void shouldAcceptValidJpegHeader() {
        assertThat(ImageMagicBytesValidator.matches("image/jpeg", VALID_JPEG_HEADER))
                .isTrue();
    }

    @Test
    void shouldAcceptValidPngHeader() {
        assertThat(ImageMagicBytesValidator.matches("image/png", VALID_PNG_HEADER))
                .isTrue();
    }

    @Test
    void shouldRejectSvgDisguisedAsWebp() {
        byte[] svgHeader = "<svg xmlns=\"http://www.w3.org/2000/svg\"></svg>".getBytes(StandardCharsets.UTF_8);

        assertThat(ImageMagicBytesValidator.matches("image/webp", svgHeader)).isFalse();
    }

    @Test
    void shouldRejectMismatchedHeader() {
        assertThat(ImageMagicBytesValidator.matches("image/jpeg", VALID_PNG_HEADER))
                .isFalse();
        assertThat(ImageMagicBytesValidator.matches("image/png", VALID_JPEG_HEADER))
                .isFalse();
        assertThat(ImageMagicBytesValidator.matches("image/webp", VALID_PNG_HEADER))
                .isFalse();
    }

    @Test
    void shouldRejectTruncatedHeaders() {
        byte[] shortWebp = new byte[] {'R', 'I', 'F', 'F', 0x00, 0x00, 0x00, 0x00, 'W', 'E', 'B'};
        byte[] shortJpeg = new byte[] {(byte) 0xFF, (byte) 0xD8};
        byte[] shortPng = new byte[] {(byte) 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A};

        assertThat(ImageMagicBytesValidator.matches("image/webp", shortWebp)).isFalse();
        assertThat(ImageMagicBytesValidator.matches("image/jpeg", shortJpeg)).isFalse();
        assertThat(ImageMagicBytesValidator.matches("image/png", shortPng)).isFalse();
    }

    @Test
    void shouldRejectNullInputsAndRiffWithoutWebpSignature() {
        byte[] aviHeader = new byte[] {'R', 'I', 'F', 'F', 0x12, 0x34, 0x56, 0x78, 'A', 'V', 'I', ' '};

        assertThat(ImageMagicBytesValidator.matches(null, VALID_WEBP_HEADER)).isFalse();
        assertThat(ImageMagicBytesValidator.matches("image/webp", null)).isFalse();
        assertThat(ImageMagicBytesValidator.matches("image/webp", aviHeader)).isFalse();
    }

    @ParameterizedTest
    @ValueSource(strings = {"image/svg+xml", "image/gif", "image/webp\n", "IMAGE/WEBP"})
    void shouldRejectUnsupportedOrNonExactMimeTypes(String contentType) {
        assertThat(ImageMagicBytesValidator.matches(contentType, VALID_WEBP_HEADER))
                .isFalse();
    }
}
