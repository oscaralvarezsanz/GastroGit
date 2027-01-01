import 'dart:typed_data';

import 'package:gastrogit/core/media/media_purpose_type.dart';

/// Fallback stub for unsupported platforms without `dart:io` or `dart:js_interop`.
Future<EncodedMediaCandidate> encodePlatformMediaImage({
  required Uint8List sourceBytes,
  required MediaPurposeType purpose,
  required int quality,
  required bool preferWebp,
  required int jpegFallbackQuality,
  required bool keepExif,
}) {
  throw const MediaCompressionException(
    reason: MediaCompressionReason.unsupportedPlatform,
    message: 'Image compression is not supported on this platform.',
  );
}
