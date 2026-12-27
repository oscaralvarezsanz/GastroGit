package com.gastrogit.media.domain.model;

public final class ImageMagicBytesValidator {

    public static final int HEADER_BYTES_REQUIRED = 12;

    private static final byte[] PNG_SIGNATURE = new byte[] {(byte) 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A};

    private ImageMagicBytesValidator() {}

    public static boolean matches(String contentType, byte[] header) {
        if (contentType == null || header == null) {
            return false;
        }
        return switch (contentType) {
            case "image/webp" -> isWebp(header);
            case "image/jpeg" -> isJpeg(header);
            case "image/png" -> isPng(header);
            default -> false;
        };
    }

    private static boolean isWebp(byte[] header) {
        return header.length >= HEADER_BYTES_REQUIRED
                && header[0] == 'R'
                && header[1] == 'I'
                && header[2] == 'F'
                && header[3] == 'F'
                && header[8] == 'W'
                && header[9] == 'E'
                && header[10] == 'B'
                && header[11] == 'P';
    }

    private static boolean isJpeg(byte[] header) {
        return header.length >= 3
                && (header[0] & 0xFF) == 0xFF
                && (header[1] & 0xFF) == 0xD8
                && (header[2] & 0xFF) == 0xFF;
    }

    private static boolean isPng(byte[] header) {
        if (header.length < PNG_SIGNATURE.length) {
            return false;
        }
        for (int i = 0; i < PNG_SIGNATURE.length; i++) {
            if (header[i] != PNG_SIGNATURE[i]) {
                return false;
            }
        }
        return true;
    }
}
