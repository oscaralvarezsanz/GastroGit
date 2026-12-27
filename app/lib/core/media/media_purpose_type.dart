import 'package:flutter/foundation.dart';

/// Supported media upload categories and their client-side compression limits.
enum MediaPurposeType {
  avatar(
    maxDimension: 512,
    maxBytes: 524288,
    cropSquare: true,
    webpQuality: 80,
    jpegFallbackQuality: 82,
    fallbackQuality: 65,
  ),
  recipePhoto(
    maxDimension: 1600,
    maxBytes: 2097152,
    cropSquare: false,
    webpQuality: 80,
    jpegFallbackQuality: 82,
    fallbackQuality: 65,
  );

  const MediaPurposeType({
    required this.maxDimension,
    required this.maxBytes,
    required this.cropSquare,
    required this.webpQuality,
    required this.jpegFallbackQuality,
    required this.fallbackQuality,
  });

  /// Maximum longest edge for [recipePhoto], or exact square edge for [avatar].
  final int maxDimension;

  /// Hard post-compression payload limit enforced before requesting an upload grant.
  final int maxBytes;

  /// Whether images must be center-cropped to a square before encoding.
  final bool cropSquare;

  /// Default WebP encoding quality (`0..100`).
  final int webpQuality;

  /// Initial JPEG fallback encoding quality (`0..100`) when WebP is unavailable.
  final int jpegFallbackQuality;

  /// Adaptive retry quality (`0..100`) used when the initial encode exceeds [maxBytes].
  final int fallbackQuality;
}

/// Failure categories thrown by client-side image compression.
enum MediaCompressionReason {
  exceedsMaxSize,
  decodeFailed,
  emptyOutput,
  unsupportedPlatform,
}

/// Typed exception raised when client-side image preprocessing cannot produce
/// a valid payload within policy constraints.
class MediaCompressionException implements Exception {
  const MediaCompressionException({
    required this.reason,
    required this.message,
  });

  final MediaCompressionReason reason;
  final String message;

  @override
  String toString() => 'MediaCompressionException($reason): $message';
}

/// Output of a single platform-specific encode pass before SHA-256 hashing.
@immutable
class EncodedMediaCandidate {
  const EncodedMediaCandidate({
    required this.bytes,
    required this.contentType,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final String contentType;
  final int width;
  final int height;
}
