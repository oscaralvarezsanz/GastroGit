import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/media_api_client.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:mocktail/mocktail.dart';

class _MockMediaApi extends Mock implements MediaApi {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      CreateMediaUploadRequest(
        purpose: MediaPurpose.RECIPE_PHOTO,
        contentType: 'image/webp',
        sizeBytes: 1,
        sha256: 'a' * 64,
      ),
    );
  });

  group('MediaApiClient', () {
    late _MockMediaApi mockMediaApi;
    late MediaApiClient client;

    setUp(() {
      mockMediaApi = _MockMediaApi();
      client = MediaApiClient(mediaApi: mockMediaApi);
    });

    test('requestMediaUpload maps purpose and response grant', () async {
      final expiresAt = DateTime.utc(2026, 12, 27, 15, 0);
      when(
        () => mockMediaApi.requestMediaUpload(
          createMediaUploadRequest: any(named: 'createMediaUploadRequest'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/v1/media/uploads'),
          statusCode: 201,
          data: MediaUploadGrantResponse(
            mediaId: 'm-1',
            status: MediaStatus.PENDING,
            alreadyExists: false,
            uploadUrl: 'https://r2.example.com/m-1',
            requiredHeaders: const {'Content-Type': 'image/webp'},
            expiresAt: expiresAt,
          ),
        ),
      );

      final result = await client.requestMediaUpload(
        purpose: MediaApiPurpose.avatar,
        contentType: 'image/webp',
        sizeBytes: 1234,
        sha256: 'b' * 64,
        width: 512,
        height: 512,
      );

      final captured =
          verify(
                () => mockMediaApi.requestMediaUpload(
                  createMediaUploadRequest: captureAny(
                    named: 'createMediaUploadRequest',
                  ),
                ),
              ).captured.single
              as CreateMediaUploadRequest;

      expect(captured.purpose, MediaPurpose.AVATAR);
      expect(captured.contentType, 'image/webp');
      expect(captured.sizeBytes, 1234);
      expect(captured.sha256, 'b' * 64);
      expect(captured.width, 512);
      expect(captured.height, 512);

      expect(result, isA<Ok<MediaApiUploadGrant, AppFailure>>());
      final grant = (result as Ok<MediaApiUploadGrant, AppFailure>).value;
      expect(grant.mediaId, 'm-1');
      expect(grant.alreadyExists, isFalse);
      expect(grant.uploadUrl, 'https://r2.example.com/m-1');
      expect(grant.requiredHeaders, const {'Content-Type': 'image/webp'});
      expect(grant.expiresAt, expiresAt);
    });

    test(
      'requestMediaUpload maps DioException AppFailure via guardApiCall',
      () async {
        when(
          () => mockMediaApi.requestMediaUpload(
            createMediaUploadRequest: any(named: 'createMediaUploadRequest'),
          ),
        ).thenThrow(
          DioException(
            requestOptions: RequestOptions(path: '/api/v1/media/uploads'),
            error: const MediaQuotaExceededFailure('Limit reached'),
          ),
        );

        final result = await client.requestMediaUpload(
          purpose: MediaApiPurpose.recipePhoto,
          contentType: 'image/webp',
          sizeBytes: 1234,
          sha256: 'c' * 64,
        );

        expect(
          result,
          const Err<MediaApiUploadGrant, AppFailure>(
            MediaQuotaExceededFailure('Limit reached'),
          ),
        );
      },
    );

    test('confirmMediaUpload maps MediaAssetResponse', () async {
      final expiresAt = DateTime.utc(2026, 12, 27, 16, 0);
      when(() => mockMediaApi.confirmMediaUpload(mediaId: 'm-1')).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/v1/media/m-1/confirm'),
          statusCode: 200,
          data: MediaAssetResponse(
            mediaId: 'm-1',
            purpose: MediaPurpose.RECIPE_PHOTO,
            status: MediaStatus.READY,
            contentType: 'image/webp',
            sizeBytes: 1234,
            sha256: 'd' * 64,
            width: 1200,
            height: 800,
            url: 'https://cdn.example.com/m-1.webp',
            expiresAt: expiresAt,
          ),
        ),
      );

      final result = await client.confirmMediaUpload(mediaId: 'm-1');

      expect(result, isA<Ok<MediaApiAsset, AppFailure>>());
      final asset = (result as Ok<MediaApiAsset, AppFailure>).value;
      expect(asset.mediaId, 'm-1');
      expect(asset.sha256, 'd' * 64);
      expect(asset.width, 1200);
      expect(asset.height, 800);
      expect(asset.url, 'https://cdn.example.com/m-1.webp');
      expect(asset.expiresAt, expiresAt);
    });
  });
}
