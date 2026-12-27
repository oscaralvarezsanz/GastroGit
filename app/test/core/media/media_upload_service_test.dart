import 'dart:async';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/media/media_image_processor.dart';
import 'package:gastrogit/core/media/media_purpose_type.dart';
import 'package:gastrogit/core/media/media_upload_service.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/interceptors/auth_interceptor.dart';
import 'package:gastrogit/core/network/media_api_client.dart';
import 'package:mocktail/mocktail.dart';

class _MockMediaApiClient extends Mock implements MediaApiClient {}

class _CapturingAdapter implements HttpClientAdapter {
  _CapturingAdapter(this._handler);

  final FutureOr<ResponseBody> Function(
    RequestOptions options,
    Stream<List<int>>? requestStream,
  )
  _handler;

  int callCount = 0;
  RequestOptions? lastOptions;
  Uint8List? lastBodyBytes;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    callCount++;
    lastOptions = options;
    if (requestStream != null) {
      final chunks = <int>[];
      await for (final chunk in requestStream) {
        chunks.addAll(chunk);
      }
      lastBodyBytes = Uint8List.fromList(chunks);
    }
    return _handler(options, requestStream);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  setUpAll(() {
    registerFallbackValue(MediaApiPurpose.recipePhoto);
  });

  group('MediaUploadService', () {
    late _MockMediaApiClient mockMediaApiClient;
    late Uint8List sourceBytes;
    late Uint8List compressedBytes;
    late String expectedSha256;
    late MediaImageProcessor processor;
    late Dio bareUploadDio;
    late _CapturingAdapter capturingAdapter;
    late List<Map<String, dynamic>> preTransformHeaders;

    setUp(() {
      mockMediaApiClient = _MockMediaApiClient();
      sourceBytes = Uint8List.fromList([1, 2, 3, 4, 5]);
      compressedBytes = Uint8List.fromList(List.generate(64, (i) => i));
      expectedSha256 = sha256.convert(compressedBytes).toString();
      processor = MediaImageProcessor(
        encoder:
            ({
              required sourceBytes,
              required purpose,
              required quality,
              required preferWebp,
              required jpegFallbackQuality,
              required keepExif,
            }) async {
              return EncodedMediaCandidate(
                bytes: compressedBytes,
                contentType: 'image/webp',
                width: purpose == MediaPurposeType.avatar ? 512 : 1200,
                height: purpose == MediaPurposeType.avatar ? 512 : 800,
              );
            },
      );
      bareUploadDio = Dio();
      preTransformHeaders = <Map<String, dynamic>>[];
      bareUploadDio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            preTransformHeaders.add(Map<String, dynamic>.of(options.headers));
            handler.next(options);
          },
        ),
      );
      capturingAdapter = _CapturingAdapter(
        (options, stream) => ResponseBody.fromString('', 200),
      );
      bareUploadDio.httpClientAdapter = capturingAdapter;
    });

    test('shouldSkipPutUploadWhenRequestReturnsAlreadyExistsTrue', () async {
      final expiresAt = DateTime.utc(2026, 12, 27, 12, 0);
      when(
        () => mockMediaApiClient.requestMediaUpload(
          purpose: MediaApiPurpose.recipePhoto,
          contentType: 'image/webp',
          sizeBytes: compressedBytes.length,
          sha256: expectedSha256,
          width: 1200,
          height: 800,
        ),
      ).thenAnswer(
        (_) async => Ok(
          MediaApiUploadGrant(
            mediaId: 'media-existing-1',
            alreadyExists: true,
            url: 'https://cdn.example.com/signed/media-existing-1.webp',
            expiresAt: expiresAt,
          ),
        ),
      );

      final progressEvents = <double>[];
      final service = MediaUploadService(
        mediaApiClient: mockMediaApiClient,
        imageProcessor: processor,
        uploadDio: bareUploadDio,
        isWeb: false,
      );

      final result = await service.uploadBytes(
        sourceBytes: sourceBytes,
        purpose: MediaPurposeType.recipePhoto,
        onProgress: progressEvents.add,
      );

      expect(result, isA<Ok<MediaUploadResult, AppFailure>>());
      final upload = (result as Ok<MediaUploadResult, AppFailure>).value;
      expect(upload.mediaId, 'media-existing-1');
      expect(upload.sha256, expectedSha256);
      expect(upload.width, 1200);
      expect(upload.height, 800);
      expect(
        upload.url,
        'https://cdn.example.com/signed/media-existing-1.webp',
      );
      expect(upload.expiresAt, expiresAt);
      expect(progressEvents, [1.0]);

      verify(
        () => mockMediaApiClient.requestMediaUpload(
          purpose: MediaApiPurpose.recipePhoto,
          contentType: 'image/webp',
          sizeBytes: compressedBytes.length,
          sha256: expectedSha256,
          width: 1200,
          height: 800,
        ),
      ).called(1);
      expect(capturingAdapter.callCount, 0);
      verifyNever(
        () => mockMediaApiClient.confirmMediaUpload(
          mediaId: any(named: 'mediaId'),
        ),
      );
    });

    test(
      'shouldPutToPresignedUrlWithoutAuthHeaderAndConfirmWhenNewUpload',
      () async {
        const uploadUrl =
            'https://r2.example.com/uploads/media-new-1?X-Amz-Signature=abc';
        final expiresAt = DateTime.utc(2026, 12, 27, 13, 0);

        when(
          () => mockMediaApiClient.requestMediaUpload(
            purpose: MediaApiPurpose.recipePhoto,
            contentType: 'image/webp',
            sizeBytes: compressedBytes.length,
            sha256: expectedSha256,
            width: 1200,
            height: 800,
          ),
        ).thenAnswer(
          (_) async => Ok(
            MediaApiUploadGrant(
              mediaId: 'media-new-1',
              alreadyExists: false,
              uploadUrl: uploadUrl,
              requiredHeaders: {
                'Content-Type': 'image/webp',
                'Content-Length': '${compressedBytes.length}',
                'x-amz-meta-sha256': expectedSha256,
              },
              expiresAt: expiresAt,
            ),
          ),
        );

        when(
          () => mockMediaApiClient.confirmMediaUpload(mediaId: 'media-new-1'),
        ).thenAnswer(
          (_) async => Ok(
            MediaApiAsset(
              mediaId: 'media-new-1',
              sha256: expectedSha256,
              width: 1200,
              height: 800,
              url: 'https://cdn.example.com/ready/media-new-1.webp',
              expiresAt: expiresAt,
            ),
          ),
        );

        final webProgress = <double>[];
        final webService = MediaUploadService(
          mediaApiClient: mockMediaApiClient,
          imageProcessor: processor,
          uploadDio: bareUploadDio,
          isWeb: true,
        );

        final webResult = await webService.uploadBytes(
          sourceBytes: sourceBytes,
          purpose: MediaPurposeType.recipePhoto,
          onProgress: webProgress.add,
        );

        expect(webResult, isA<Ok<MediaUploadResult, AppFailure>>());
        final upload = (webResult as Ok<MediaUploadResult, AppFailure>).value;
        expect(upload.mediaId, 'media-new-1');
        expect(upload.sha256, expectedSha256);
        expect(upload.width, 1200);
        expect(upload.height, 800);
        expect(upload.url, 'https://cdn.example.com/ready/media-new-1.webp');
        expect(upload.expiresAt, expiresAt);

        expect(capturingAdapter.callCount, 1);
        final webOptions = capturingAdapter.lastOptions!;
        expect(webOptions.method, 'PUT');
        expect(webOptions.uri.toString(), uploadUrl);
        expect(capturingAdapter.lastBodyBytes, compressedBytes);

        final webHeaderKeysLower = preTransformHeaders.first.keys
            .map((k) => k.toLowerCase())
            .toSet();
        expect(webHeaderKeysLower, isNot(contains('authorization')));
        expect(webHeaderKeysLower, isNot(contains('content-length')));
        expect(webOptions.headers['Content-Type'], 'image/webp');
        expect(webOptions.headers['x-amz-meta-sha256'], expectedSha256);
        final adapterWebHeadersLower = webOptions.headers.keys
            .map((k) => k.toLowerCase())
            .toSet();
        expect(adapterWebHeadersLower, isNot(contains('authorization')));
        expect(webProgress, isNotEmpty);
        expect(webProgress.last, 1.0);
        expect(webProgress.every((p) => p >= 0.0 && p <= 1.0), isTrue);

        // Also confirm mobile (isWeb: false) keeps Content-Length and omits Authorization.
        final mobileService = MediaUploadService(
          mediaApiClient: mockMediaApiClient,
          imageProcessor: processor,
          uploadDio: bareUploadDio,
          isWeb: false,
        );

        final mobileResult = await mobileService.uploadBytes(
          sourceBytes: sourceBytes,
          purpose: MediaPurposeType.recipePhoto,
        );
        expect(mobileResult, isA<Ok<MediaUploadResult, AppFailure>>());
        expect(capturingAdapter.callCount, 2);
        final mobileHeadersLower = preTransformHeaders.last.keys
            .map((k) => k.toLowerCase())
            .toSet();
        expect(mobileHeadersLower, isNot(contains('authorization')));
        expect(mobileHeadersLower, contains('content-length'));

        verify(
          () => mockMediaApiClient.confirmMediaUpload(mediaId: 'media-new-1'),
        ).called(2);
      },
    );

    test(
      'shouldMapQuotaExceededAndInvalidContentErrorsViaAppFailure',
      () async {
        final service = MediaUploadService(
          mediaApiClient: mockMediaApiClient,
          imageProcessor: processor,
          uploadDio: bareUploadDio,
          isWeb: false,
        );

        when(
          () => mockMediaApiClient.requestMediaUpload(
            purpose: MediaApiPurpose.avatar,
            contentType: any(named: 'contentType'),
            sizeBytes: any(named: 'sizeBytes'),
            sha256: any(named: 'sha256'),
            width: any(named: 'width'),
            height: any(named: 'height'),
          ),
        ).thenAnswer(
          (_) async => const Err(MediaQuotaExceededFailure('Quota exceeded')),
        );

        final quotaResult = await service.uploadBytes(
          sourceBytes: sourceBytes,
          purpose: MediaPurposeType.avatar,
        );
        expect(
          quotaResult,
          const Err<MediaUploadResult, AppFailure>(
            MediaQuotaExceededFailure('Quota exceeded'),
          ),
        );

        when(
          () => mockMediaApiClient.requestMediaUpload(
            purpose: MediaApiPurpose.avatar,
            contentType: any(named: 'contentType'),
            sizeBytes: any(named: 'sizeBytes'),
            sha256: any(named: 'sha256'),
            width: any(named: 'width'),
            height: any(named: 'height'),
          ),
        ).thenAnswer(
          (_) async => const Err(InvalidMediaFailure('Invalid image content')),
        );

        final invalidResult = await service.uploadBytes(
          sourceBytes: sourceBytes,
          purpose: MediaPurposeType.avatar,
        );
        expect(
          invalidResult,
          const Err<MediaUploadResult, AppFailure>(
            InvalidMediaFailure('Invalid image content'),
          ),
        );

        final failingProcessor = MediaImageProcessor(
          encoder:
              ({
                required sourceBytes,
                required purpose,
                required quality,
                required preferWebp,
                required jpegFallbackQuality,
                required keepExif,
              }) async {
                throw const MediaCompressionException(
                  reason: MediaCompressionReason.exceedsMaxSize,
                  message: 'Still too large after fallback compression.',
                );
              },
        );
        final failingService = MediaUploadService(
          mediaApiClient: mockMediaApiClient,
          imageProcessor: failingProcessor,
          uploadDio: bareUploadDio,
          isWeb: false,
        );

        final compressionFailureResult = await failingService.uploadBytes(
          sourceBytes: sourceBytes,
          purpose: MediaPurposeType.avatar,
        );
        expect(
          compressionFailureResult,
          const Err<MediaUploadResult, AppFailure>(
            InvalidMediaFailure('Still too large after fallback compression.'),
          ),
        );
        expect(capturingAdapter.callCount, 0);
      },
    );

    test(
      'maps connection errors on presigned PUT to NetworkFailure and skips confirm',
      () async {
        when(
          () => mockMediaApiClient.requestMediaUpload(
            purpose: MediaApiPurpose.recipePhoto,
            contentType: 'image/webp',
            sizeBytes: compressedBytes.length,
            sha256: expectedSha256,
            width: 1200,
            height: 800,
          ),
        ).thenAnswer(
          (_) async => const Ok(
            MediaApiUploadGrant(
              mediaId: 'media-net-1',
              alreadyExists: false,
              uploadUrl: 'https://r2.example.com/uploads/media-net-1',
              requiredHeaders: {'Content-Type': 'image/webp'},
            ),
          ),
        );

        bareUploadDio.httpClientAdapter = _CapturingAdapter((options, stream) {
          throw DioException.connectionError(
            requestOptions: options,
            reason: 'Offline',
          );
        });

        final service = MediaUploadService(
          mediaApiClient: mockMediaApiClient,
          imageProcessor: processor,
          uploadDio: bareUploadDio,
          isWeb: false,
        );

        final result = await service.uploadBytes(
          sourceBytes: sourceBytes,
          purpose: MediaPurposeType.recipePhoto,
        );

        expect(result, isA<Err<MediaUploadResult, AppFailure>>());
        expect(
          (result as Err<MediaUploadResult, AppFailure>).error,
          isA<NetworkFailure>(),
        );
        verifyNever(
          () => mockMediaApiClient.confirmMediaUpload(
            mediaId: any(named: 'mediaId'),
          ),
        );
      },
    );

    test(
      'strips lowercase content-length and authorization headers on web',
      () async {
        when(
          () => mockMediaApiClient.requestMediaUpload(
            purpose: MediaApiPurpose.recipePhoto,
            contentType: 'image/webp',
            sizeBytes: compressedBytes.length,
            sha256: expectedSha256,
            width: 1200,
            height: 800,
          ),
        ).thenAnswer(
          (_) async => const Ok(
            MediaApiUploadGrant(
              mediaId: 'media-hdr-1',
              alreadyExists: false,
              uploadUrl: 'https://r2.example.com/uploads/media-hdr-1',
              requiredHeaders: {
                'content-length': '64',
                'AUTHORIZATION': 'Bearer should-be-dropped',
                'content-type': 'image/webp',
              },
            ),
          ),
        );
        when(
          () => mockMediaApiClient.confirmMediaUpload(mediaId: 'media-hdr-1'),
        ).thenAnswer(
          (_) async => Ok(
            MediaApiAsset(
              mediaId: 'media-hdr-1',
              sha256: expectedSha256,
              width: 1200,
              height: 800,
            ),
          ),
        );

        final service = MediaUploadService(
          mediaApiClient: mockMediaApiClient,
          imageProcessor: processor,
          uploadDio: bareUploadDio,
          isWeb: true,
        );

        final result = await service.uploadBytes(
          sourceBytes: sourceBytes,
          purpose: MediaPurposeType.recipePhoto,
        );

        expect(result, isA<Ok<MediaUploadResult, AppFailure>>());
        final lowerKeys = preTransformHeaders.last.keys
            .map((k) => k.toLowerCase())
            .toSet();
        expect(lowerKeys, isNot(contains('content-length')));
        expect(lowerKeys, isNot(contains('authorization')));
        expect(lowerKeys, contains('content-type'));
      },
    );

    test(
      'returns MediaUnavailableFailure when upload grant omits uploadUrl',
      () async {
        when(
          () => mockMediaApiClient.requestMediaUpload(
            purpose: MediaApiPurpose.recipePhoto,
            contentType: 'image/webp',
            sizeBytes: compressedBytes.length,
            sha256: expectedSha256,
            width: 1200,
            height: 800,
          ),
        ).thenAnswer(
          (_) async => const Ok(
            MediaApiUploadGrant(
              mediaId: 'media-missing-url',
              alreadyExists: false,
            ),
          ),
        );

        final service = MediaUploadService(
          mediaApiClient: mockMediaApiClient,
          imageProcessor: processor,
          uploadDio: bareUploadDio,
          isWeb: false,
        );

        final result = await service.uploadBytes(
          sourceBytes: sourceBytes,
          purpose: MediaPurposeType.recipePhoto,
        );

        expect(result, isA<Err<MediaUploadResult, AppFailure>>());
        expect(
          (result as Err<MediaUploadResult, AppFailure>).error,
          isA<MediaUnavailableFailure>(),
        );
        expect(capturingAdapter.callCount, 0);
      },
    );

    test(
      'mediaUploadServiceProvider provides service with a bare Dio free of AuthInterceptor',
      () {
        final container = ProviderContainer(
          overrides: [
            mediaApiClientProvider.overrideWithValue(mockMediaApiClient),
            mediaImageProcessorProvider.overrideWithValue(processor),
          ],
        );
        addTearDown(container.dispose);

        final service = container.read(mediaUploadServiceProvider);
        expect(service, isA<MediaUploadService>());
        expect(
          service.uploadDio.interceptors.any((i) => i is AuthInterceptor),
          isFalse,
        );
      },
    );
  });
}
