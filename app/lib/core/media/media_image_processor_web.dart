import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:gastrogit/core/media/media_purpose_type.dart';
import 'package:web/web.dart' as web;

/// Web encoder backed by `window.createImageBitmap` and `HTMLCanvasElement.toBlob`.
///
/// Re-encoding through a canvas strips EXIF metadata and applies browser
/// orientation handling. Falls back to `'image/jpeg'` if the browser cannot
/// encode `'image/webp'` (for example returning `'image/png'`).
Future<EncodedMediaCandidate> encodePlatformMediaImage({
  required Uint8List sourceBytes,
  required MediaPurposeType purpose,
  required int quality,
  required bool preferWebp,
  required int jpegFallbackQuality,
  required bool keepExif,
}) async {
  // Canvas re-encoding always strips EXIF metadata on Web.
  assert(!keepExif, 'Web canvas encoding does not support keepExif: true');

  final inputBlob = web.Blob(<web.BlobPart>[sourceBytes.toJS].toJS);
  final web.ImageBitmap bitmap;
  try {
    bitmap = await web.window.createImageBitmap(inputBlob).toDart;
  } catch (error) {
    throw MediaCompressionException(
      reason: MediaCompressionReason.decodeFailed,
      message: 'Failed to decode image in browser: $error',
    );
  }

  try {
    final srcW = bitmap.width.toDouble();
    final srcH = bitmap.height.toDouble();
    if (srcW <= 0 || srcH <= 0) {
      throw const MediaCompressionException(
        reason: MediaCompressionReason.decodeFailed,
        message: 'Decoded image has invalid dimensions.',
      );
    }

    final double sx;
    final double sy;
    final double sw;
    final double sh;
    final int dstW;
    final int dstH;

    if (purpose.cropSquare) {
      final side = math.min(srcW, srcH);
      sx = (srcW - side) / 2.0;
      sy = (srcH - side) / 2.0;
      sw = side;
      sh = side;
      dstW = purpose.maxDimension;
      dstH = purpose.maxDimension;
    } else {
      sx = 0;
      sy = 0;
      sw = srcW;
      sh = srcH;
      final longest = math.max(srcW, srcH);
      if (longest > purpose.maxDimension) {
        final scale = purpose.maxDimension / longest;
        dstW = math.max(1, (srcW * scale).round());
        dstH = math.max(1, (srcH * scale).round());
      } else {
        dstW = srcW.round();
        dstH = srcH.round();
      }
    }

    final canvas = web.HTMLCanvasElement()
      ..width = dstW
      ..height = dstH;
    final ctx = canvas.context2D;
    ctx.drawImage(bitmap, sx, sy, sw, sh, 0, 0, dstW, dstH);

    web.Blob? outputBlob;
    var resolvedContentType = 'image/webp';

    if (preferWebp) {
      outputBlob = await _canvasToBlob(canvas, 'image/webp', quality / 100.0);
      if (outputBlob == null ||
          outputBlob.type == 'image/png' ||
          (outputBlob.type.isNotEmpty && outputBlob.type != 'image/webp')) {
        outputBlob = null;
      }
    }

    if (outputBlob == null) {
      resolvedContentType = 'image/jpeg';
      outputBlob = await _canvasToBlob(
        canvas,
        'image/jpeg',
        jpegFallbackQuality / 100.0,
      );
    }

    if (outputBlob == null) {
      throw const MediaCompressionException(
        reason: MediaCompressionReason.emptyOutput,
        message: 'Canvas toBlob returned null.',
      );
    }

    if (outputBlob.type == 'image/webp' || outputBlob.type == 'image/jpeg') {
      resolvedContentType = outputBlob.type;
    }

    final buffer = await outputBlob.arrayBuffer().toDart;
    final bytes = buffer.toDart.asUint8List();
    if (bytes.isEmpty) {
      throw const MediaCompressionException(
        reason: MediaCompressionReason.emptyOutput,
        message: 'Browser image encoding produced empty bytes.',
      );
    }

    return EncodedMediaCandidate(
      bytes: bytes,
      contentType: resolvedContentType,
      width: dstW,
      height: dstH,
    );
  } finally {
    bitmap.close();
  }
}

Future<web.Blob?> _canvasToBlob(
  web.HTMLCanvasElement canvas,
  String mimeType,
  double quality,
) {
  final completer = Completer<web.Blob?>();
  canvas.toBlob(
    ((web.Blob? blob) {
      if (!completer.isCompleted) {
        completer.complete(blob);
      }
    }).toJS,
    mimeType,
    quality.toJS,
  );
  return completer.future;
}
