import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:gastrogit/core/media/media_purpose_type.dart';

/// Mobile/IO encoder backed by `flutter_image_compress` with `dart:ui`
/// center-cropping for avatars and dimension inspection.
Future<EncodedMediaCandidate> encodePlatformMediaImage({
  required Uint8List sourceBytes,
  required MediaPurposeType purpose,
  required int quality,
  required bool preferWebp,
  required int jpegFallbackQuality,
  required bool keepExif,
}) async {
  final sourceImage = await _decodeImage(sourceBytes);
  final Uint8List inputBytes;
  final int targetWidth;
  final int targetHeight;

  try {
    if (sourceImage.width <= 0 || sourceImage.height <= 0) {
      throw const MediaCompressionException(
        reason: MediaCompressionReason.decodeFailed,
        message: 'Image has invalid dimensions.',
      );
    }

    if (purpose.cropSquare) {
      targetWidth = purpose.maxDimension;
      targetHeight = purpose.maxDimension;
      inputBytes = await _centerCropToPng(sourceImage, purpose.maxDimension);
    } else {
      final longestEdge = math.max(sourceImage.width, sourceImage.height);
      if (longestEdge > purpose.maxDimension) {
        final scale = purpose.maxDimension / longestEdge;
        targetWidth = math.max(1, (sourceImage.width * scale).round());
        targetHeight = math.max(1, (sourceImage.height * scale).round());
      } else {
        targetWidth = sourceImage.width;
        targetHeight = sourceImage.height;
      }
      inputBytes = sourceBytes;
    }
  } finally {
    sourceImage.dispose();
  }

  Uint8List encodedBytes = Uint8List(0);
  var contentType = 'image/webp';

  if (preferWebp) {
    try {
      encodedBytes = await FlutterImageCompress.compressWithList(
        inputBytes,
        minWidth: targetWidth,
        minHeight: targetHeight,
        quality: quality,
        autoCorrectionAngle: true,
        format: CompressFormat.webp,
        keepExif: keepExif,
      );
    } on CompressError {
      encodedBytes = Uint8List(0);
    }
  }

  if (encodedBytes.isEmpty) {
    contentType = 'image/jpeg';
    try {
      encodedBytes = await FlutterImageCompress.compressWithList(
        inputBytes,
        minWidth: targetWidth,
        minHeight: targetHeight,
        quality: jpegFallbackQuality,
        autoCorrectionAngle: true,
        format: CompressFormat.jpeg,
        keepExif: keepExif,
      );
    } on CompressError catch (error) {
      throw MediaCompressionException(
        reason: MediaCompressionReason.decodeFailed,
        message: 'Failed to compress image as JPEG: ${error.message}',
      );
    }
  }

  if (encodedBytes.isEmpty) {
    throw const MediaCompressionException(
      reason: MediaCompressionReason.emptyOutput,
      message: 'Image compression produced empty bytes.',
    );
  }

  final outputImage = await _decodeImage(encodedBytes);
  try {
    return EncodedMediaCandidate(
      bytes: encodedBytes,
      contentType: contentType,
      width: outputImage.width,
      height: outputImage.height,
    );
  } finally {
    outputImage.dispose();
  }
}

Future<ui.Image> _decodeImage(Uint8List bytes) async {
  ui.Codec? codec;
  try {
    codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return frame.image;
  } catch (error) {
    throw MediaCompressionException(
      reason: MediaCompressionReason.decodeFailed,
      message: 'Failed to decode image bytes: $error',
    );
  } finally {
    codec?.dispose();
  }
}

Future<Uint8List> _centerCropToPng(ui.Image source, int size) async {
  final side = math.min(source.width, source.height).toDouble();
  final srcX = (source.width - side) / 2.0;
  final srcY = (source.height - side) / 2.0;
  final srcRect = ui.Rect.fromLTWH(srcX, srcY, side, side);
  final dstRect = ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble());

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder, dstRect);
  final paint = ui.Paint()..filterQuality = ui.FilterQuality.high;
  canvas.drawImageRect(source, srcRect, dstRect, paint);

  ui.Picture? picture;
  ui.Image? cropped;
  try {
    picture = recorder.endRecording();
    cropped = await picture.toImage(size, size);
    final byteData = await cropped.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw const MediaCompressionException(
        reason: MediaCompressionReason.emptyOutput,
        message: 'Failed to serialize cropped avatar image.',
      );
    }
    return byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );
  } finally {
    cropped?.dispose();
    picture?.dispose();
  }
}
