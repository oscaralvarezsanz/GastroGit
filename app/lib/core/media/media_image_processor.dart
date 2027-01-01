import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/foundation.dart';
import 'package:gastrogit/core/media/media_purpose_type.dart';

import 'media_image_processor_stub.dart'
    if (dart.library.js_interop) 'media_image_processor_web.dart'
    if (dart.library.io) 'media_image_processor_mobile.dart';

export 'media_purpose_type.dart'
    show
        EncodedMediaCandidate,
        MediaCompressionException,
        MediaCompressionReason;

/// Processed image payload ready for upload grant negotiation and PUT upload.
@immutable
class ProcessedMediaImage {
  const ProcessedMediaImage({
    required this.bytes,
    required this.contentType,
    required this.sha256,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final String contentType;
  final String sha256;
  final int width;
  final int height;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProcessedMediaImage &&
          runtimeType == other.runtimeType &&
          listEquals(bytes, other.bytes) &&
          contentType == other.contentType &&
          sha256 == other.sha256 &&
          width == other.width &&
          height == other.height;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(bytes), contentType, sha256, width, height);

  @override
  String toString() =>
      'ProcessedMediaImage(contentType: $contentType, length: ${bytes.length}, '
      'width: $width, height: $height, sha256: $sha256)';
}

/// Delegate signature used by [MediaImageProcessor] so adaptive compression
/// and hashing remain unit-testable without native plugins.
typedef MediaImageEncoder =
    Future<EncodedMediaCandidate> Function({
      required Uint8List sourceBytes,
      required MediaPurposeType purpose,
      required int quality,
      required bool preferWebp,
      required int jpegFallbackQuality,
      required bool keepExif,
    });

/// Compresses, strips EXIF metadata from, enforces size caps on, and hashes
/// user-selected images prior to upload.
class MediaImageProcessor {
  MediaImageProcessor({MediaImageEncoder? encoder})
    : _encoder = encoder ?? encodePlatformMediaImage;

  final MediaImageEncoder _encoder;

  Future<ProcessedMediaImage> process({
    required Uint8List sourceBytes,
    required MediaPurposeType purpose,
  }) async {
    if (sourceBytes.isEmpty) {
      throw const MediaCompressionException(
        reason: MediaCompressionReason.emptyOutput,
        message: 'Source image bytes are empty.',
      );
    }

    var candidate = await _encodeChecked(
      sourceBytes: sourceBytes,
      purpose: purpose,
      quality: purpose.webpQuality,
      jpegFallbackQuality: purpose.jpegFallbackQuality,
    );

    if (candidate.bytes.length > purpose.maxBytes) {
      candidate = await _encodeChecked(
        sourceBytes: sourceBytes,
        purpose: purpose,
        quality: purpose.fallbackQuality,
        jpegFallbackQuality: purpose.fallbackQuality,
      );
    }

    if (candidate.bytes.length > purpose.maxBytes) {
      throw MediaCompressionException(
        reason: MediaCompressionReason.exceedsMaxSize,
        message:
            'Compressed image (${candidate.bytes.length} bytes) exceeds the '
            'maximum allowed size of ${purpose.maxBytes} bytes.',
      );
    }

    final digestHex = crypto.sha256.convert(candidate.bytes).toString();

    return ProcessedMediaImage(
      bytes: candidate.bytes,
      contentType: candidate.contentType,
      sha256: digestHex,
      width: candidate.width,
      height: candidate.height,
    );
  }

  Future<EncodedMediaCandidate> _encodeChecked({
    required Uint8List sourceBytes,
    required MediaPurposeType purpose,
    required int quality,
    required int jpegFallbackQuality,
  }) async {
    final candidate = await _encoder(
      sourceBytes: sourceBytes,
      purpose: purpose,
      quality: quality,
      preferWebp: true,
      jpegFallbackQuality: jpegFallbackQuality,
      keepExif: false,
    );

    if (candidate.bytes.isEmpty) {
      throw const MediaCompressionException(
        reason: MediaCompressionReason.emptyOutput,
        message: 'Encoded image bytes are empty.',
      );
    }

    return candidate;
  }
}
