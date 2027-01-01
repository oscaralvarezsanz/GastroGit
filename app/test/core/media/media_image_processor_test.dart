import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/media/media_image_processor.dart';
import 'package:gastrogit/core/media/media_purpose_type.dart';

class _EncodeCall {
  const _EncodeCall({
    required this.sourceBytes,
    required this.purpose,
    required this.quality,
    required this.preferWebp,
    required this.jpegFallbackQuality,
    required this.keepExif,
  });

  final Uint8List sourceBytes;
  final MediaPurposeType purpose;
  final int quality;
  final bool preferWebp;
  final int jpegFallbackQuality;
  final bool keepExif;
}

void main() {
  group('MediaImageProcessor', () {
    final sampleSource = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]);

    test(
      'returns processed image with deterministic SHA-256 without retrying when under recipePhoto maxBytes',
      () async {
        final encodedBytes = Uint8List.fromList([10, 20, 30, 40]);
        final calls = <_EncodeCall>[];

        final processor = MediaImageProcessor(
          encoder:
              ({
                required sourceBytes,
                required purpose,
                required quality,
                required preferWebp,
                required jpegFallbackQuality,
                required keepExif,
              }) async {
                calls.add(
                  _EncodeCall(
                    sourceBytes: sourceBytes,
                    purpose: purpose,
                    quality: quality,
                    preferWebp: preferWebp,
                    jpegFallbackQuality: jpegFallbackQuality,
                    keepExif: keepExif,
                  ),
                );
                return EncodedMediaCandidate(
                  bytes: encodedBytes,
                  contentType: 'image/webp',
                  width: 1600,
                  height: 1200,
                );
              },
        );

        final result = await processor.process(
          sourceBytes: sampleSource,
          purpose: MediaPurposeType.recipePhoto,
        );

        expect(calls, hasLength(1));
        expect(calls.single.sourceBytes, sampleSource);
        expect(calls.single.purpose, MediaPurposeType.recipePhoto);
        expect(calls.single.quality, 80);
        expect(calls.single.preferWebp, isTrue);
        expect(calls.single.jpegFallbackQuality, 82);
        expect(calls.single.keepExif, isFalse);

        expect(result.bytes, encodedBytes);
        expect(result.contentType, 'image/webp');
        expect(result.width, 1600);
        expect(result.height, 1200);
        expect(result.sha256, sha256.convert(encodedBytes).toString());
        expect(result.sha256, hasLength(64));
      },
    );

    test(
      'retries recipePhoto encoding at quality 65 when quality 80 exceeds 2 MiB',
      () async {
        final oversized = Uint8List(2 * 1024 * 1024 + 1);
        final withinLimit = Uint8List(1024);
        final calls = <_EncodeCall>[];

        final processor = MediaImageProcessor(
          encoder:
              ({
                required sourceBytes,
                required purpose,
                required quality,
                required preferWebp,
                required jpegFallbackQuality,
                required keepExif,
              }) async {
                calls.add(
                  _EncodeCall(
                    sourceBytes: sourceBytes,
                    purpose: purpose,
                    quality: quality,
                    preferWebp: preferWebp,
                    jpegFallbackQuality: jpegFallbackQuality,
                    keepExif: keepExif,
                  ),
                );
                if (quality == 80) {
                  return EncodedMediaCandidate(
                    bytes: oversized,
                    contentType: 'image/webp',
                    width: 1600,
                    height: 1067,
                  );
                }
                return EncodedMediaCandidate(
                  bytes: withinLimit,
                  contentType: 'image/jpeg',
                  width: 1600,
                  height: 1067,
                );
              },
        );

        final result = await processor.process(
          sourceBytes: sampleSource,
          purpose: MediaPurposeType.recipePhoto,
        );

        expect(calls.map((c) => c.quality).toList(), [80, 65]);
        expect(calls[0].jpegFallbackQuality, 82);
        expect(calls[1].jpegFallbackQuality, 65);
        expect(calls.every((c) => !c.keepExif), isTrue);

        expect(result.bytes, withinLimit);
        expect(result.contentType, 'image/jpeg');
        expect(result.sha256, sha256.convert(withinLimit).toString());
      },
    );

    test(
      'retries avatar encoding at quality 65 when quality 80 exceeds 512 KiB',
      () async {
        final oversized = Uint8List(512 * 1024 + 1);
        final withinLimit = Uint8List(512 * 1024);
        final calls = <_EncodeCall>[];

        final processor = MediaImageProcessor(
          encoder:
              ({
                required sourceBytes,
                required purpose,
                required quality,
                required preferWebp,
                required jpegFallbackQuality,
                required keepExif,
              }) async {
                calls.add(
                  _EncodeCall(
                    sourceBytes: sourceBytes,
                    purpose: purpose,
                    quality: quality,
                    preferWebp: preferWebp,
                    jpegFallbackQuality: jpegFallbackQuality,
                    keepExif: keepExif,
                  ),
                );
                return EncodedMediaCandidate(
                  bytes: quality == 80 ? oversized : withinLimit,
                  contentType: 'image/webp',
                  width: 512,
                  height: 512,
                );
              },
        );

        final result = await processor.process(
          sourceBytes: sampleSource,
          purpose: MediaPurposeType.avatar,
        );

        expect(calls.map((c) => c.quality).toList(), [80, 65]);
        expect(
          calls.every((c) => c.purpose == MediaPurposeType.avatar),
          isTrue,
        );
        expect(result.bytes.length, 524288);
        expect(result.width, 512);
        expect(result.height, 512);
        expect(result.sha256, sha256.convert(withinLimit).toString());
      },
    );

    test(
      'throws MediaCompressionException when recipePhoto remains over 2 MiB after quality 65 fallback',
      () async {
        final oversized = Uint8List(2097153);
        final calls = <int>[];

        final processor = MediaImageProcessor(
          encoder:
              ({
                required sourceBytes,
                required purpose,
                required quality,
                required preferWebp,
                required jpegFallbackQuality,
                required keepExif,
              }) async {
                calls.add(quality);
                return EncodedMediaCandidate(
                  bytes: oversized,
                  contentType: 'image/webp',
                  width: 1600,
                  height: 1600,
                );
              },
        );

        await expectLater(
          () => processor.process(
            sourceBytes: sampleSource,
            purpose: MediaPurposeType.recipePhoto,
          ),
          throwsA(
            isA<MediaCompressionException>().having(
              (e) => e.reason,
              'reason',
              MediaCompressionReason.exceedsMaxSize,
            ),
          ),
        );
        expect(calls, [80, 65]);
      },
    );

    test(
      'throws MediaCompressionException when avatar remains over 512 KiB after quality 65 fallback',
      () async {
        final oversized = Uint8List(524289);
        final calls = <int>[];

        final processor = MediaImageProcessor(
          encoder:
              ({
                required sourceBytes,
                required purpose,
                required quality,
                required preferWebp,
                required jpegFallbackQuality,
                required keepExif,
              }) async {
                calls.add(quality);
                return EncodedMediaCandidate(
                  bytes: oversized,
                  contentType: 'image/webp',
                  width: 512,
                  height: 512,
                );
              },
        );

        await expectLater(
          () => processor.process(
            sourceBytes: sampleSource,
            purpose: MediaPurposeType.avatar,
          ),
          throwsA(
            isA<MediaCompressionException>().having(
              (e) => e.reason,
              'reason',
              MediaCompressionReason.exceedsMaxSize,
            ),
          ),
        );
        expect(calls, [80, 65]);
      },
    );

    test(
      'throws MediaCompressionException when sourceBytes or encoded output is empty',
      () async {
        var encoderCalled = false;
        final processor = MediaImageProcessor(
          encoder:
              ({
                required sourceBytes,
                required purpose,
                required quality,
                required preferWebp,
                required jpegFallbackQuality,
                required keepExif,
              }) async {
                encoderCalled = true;
                return EncodedMediaCandidate(
                  bytes: Uint8List(0),
                  contentType: 'image/webp',
                  width: 512,
                  height: 512,
                );
              },
        );

        await expectLater(
          () => processor.process(
            sourceBytes: Uint8List(0),
            purpose: MediaPurposeType.avatar,
          ),
          throwsA(
            isA<MediaCompressionException>().having(
              (e) => e.reason,
              'reason',
              MediaCompressionReason.emptyOutput,
            ),
          ),
        );
        expect(encoderCalled, isFalse);

        await expectLater(
          () => processor.process(
            sourceBytes: sampleSource,
            purpose: MediaPurposeType.avatar,
          ),
          throwsA(
            isA<MediaCompressionException>().having(
              (e) => e.reason,
              'reason',
              MediaCompressionReason.emptyOutput,
            ),
          ),
        );
        expect(encoderCalled, isTrue);
      },
    );
  });
}
