import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/media/media_image_processor.dart';
import 'package:gastrogit/core/media/media_purpose_type.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/media_api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'media_upload_service.g.dart';

/// Final metadata returned after a deduplicated reuse or confirmed R2 upload.
@immutable
class MediaUploadResult {
  const MediaUploadResult({
    required this.mediaId,
    required this.sha256,
    this.width,
    this.height,
    this.url,
    this.expiresAt,
  });

  final String mediaId;
  final String sha256;
  final int? width;
  final int? height;
  final String? url;
  final DateTime? expiresAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaUploadResult &&
          runtimeType == other.runtimeType &&
          mediaId == other.mediaId &&
          sha256 == other.sha256 &&
          width == other.width &&
          height == other.height &&
          url == other.url &&
          expiresAt == other.expiresAt;

  @override
  int get hashCode =>
      Object.hash(mediaId, sha256, width, height, url, expiresAt);

  @override
  String toString() =>
      'MediaUploadResult(mediaId: $mediaId, sha256: $sha256, '
      'width: $width, height: $height, url: $url, expiresAt: $expiresAt)';
}

/// Coordinates client-side compression, hashing, grant negotiation, direct
/// pre-signed PUT upload without auth headers, and backend confirmation.
class MediaUploadService {
  MediaUploadService({
    required MediaApiClient mediaApiClient,
    required MediaImageProcessor imageProcessor,
    Dio? uploadDio,
    this.isWeb = kIsWeb,
  }) : _mediaApiClient = mediaApiClient,
       _imageProcessor = imageProcessor,
       _uploadDio = uploadDio ?? Dio();

  final MediaApiClient _mediaApiClient;
  final MediaImageProcessor _imageProcessor;
  final Dio _uploadDio;
  final bool isWeb;

  @visibleForTesting
  Dio get uploadDio => _uploadDio;

  Future<Result<MediaUploadResult, AppFailure>> uploadBytes({
    required Uint8List sourceBytes,
    required MediaPurposeType purpose,
    void Function(double progress)? onProgress,
  }) async {
    final ProcessedMediaImage processed;
    try {
      processed = await _imageProcessor.process(
        sourceBytes: sourceBytes,
        purpose: purpose,
      );
    } on MediaCompressionException catch (error) {
      return Err(InvalidMediaFailure(error.message));
    } catch (error) {
      return Err(InvalidMediaFailure(error.toString()));
    }

    final grantResult = await _mediaApiClient.requestMediaUpload(
      purpose: switch (purpose) {
        MediaPurposeType.avatar => MediaApiPurpose.avatar,
        MediaPurposeType.recipePhoto => MediaApiPurpose.recipePhoto,
      },
      contentType: processed.contentType,
      sizeBytes: processed.bytes.length,
      sha256: processed.sha256,
      width: processed.width,
      height: processed.height,
    );

    final MediaApiUploadGrant grant;
    switch (grantResult) {
      case Ok(:final value):
        grant = value;
      case Err(:final error):
        return Err(error);
    }

    if (grant.alreadyExists) {
      onProgress?.call(1.0);
      return Ok(
        MediaUploadResult(
          mediaId: grant.mediaId,
          sha256: processed.sha256,
          width: processed.width,
          height: processed.height,
          url: grant.url,
          expiresAt: grant.expiresAt,
        ),
      );
    }

    final uploadUrl = grant.uploadUrl;
    if (uploadUrl == null || uploadUrl.isEmpty) {
      return const Err(
        MediaUnavailableFailure('Upload grant did not include an upload URL.'),
      );
    }

    final headers = _buildPutHeaders(
      requiredHeaders: grant.requiredHeaders,
      fallbackContentType: processed.contentType,
    );

    final putFailure = await _putToPresignedUrl(
      uploadUrl: uploadUrl,
      bytes: processed.bytes,
      headers: headers,
      onProgress: onProgress,
    );
    if (putFailure != null) {
      return Err(putFailure);
    }

    final confirmResult = await _mediaApiClient.confirmMediaUpload(
      mediaId: grant.mediaId,
    );

    return confirmResult.when(
      ok: (asset) => Ok(
        MediaUploadResult(
          mediaId: asset.mediaId,
          sha256: asset.sha256.isNotEmpty ? asset.sha256 : processed.sha256,
          width: asset.width ?? processed.width,
          height: asset.height ?? processed.height,
          url: asset.url,
          expiresAt: asset.expiresAt,
        ),
      ),
      err: Err.new,
    );
  }

  Map<String, String> _buildPutHeaders({
    required Map<String, String>? requiredHeaders,
    required String fallbackContentType,
  }) {
    final headers = <String, String>{};
    var hasContentType = false;

    if (requiredHeaders != null) {
      for (final entry in requiredHeaders.entries) {
        final lowerKey = entry.key.toLowerCase();
        // Never forward bearer credentials to object storage pre-signed URLs.
        if (lowerKey == 'authorization') {
          continue;
        }
        // Browsers forbid setting Content-Length on XHR/fetch requests.
        if (isWeb && lowerKey == 'content-length') {
          continue;
        }
        if (lowerKey == 'content-type') {
          hasContentType = true;
        }
        headers[entry.key] = entry.value;
      }
    }

    if (!hasContentType) {
      headers['Content-Type'] = fallbackContentType;
    }

    return headers;
  }

  Future<AppFailure?> _putToPresignedUrl({
    required String uploadUrl,
    required Uint8List bytes,
    required Map<String, String> headers,
    required void Function(double progress)? onProgress,
  }) async {
    try {
      await _uploadDio.put<void>(
        uploadUrl,
        data: bytes,
        options: Options(headers: headers),
        onSendProgress: onProgress == null
            ? null
            : (sent, total) {
                if (total > 0) {
                  onProgress((sent / total).clamp(0.0, 1.0));
                }
              },
      );
      return null;
    } on DioException catch (error) {
      if (error.error is AppFailure) {
        return error.error! as AppFailure;
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return NetworkFailure(error.message);
      }
      return AppFailure.fromErrorCode(
        null,
        status: error.response?.statusCode,
        detail: error.message ?? error.toString(),
      );
    } catch (error) {
      return AppFailure.fromErrorCode(null, detail: error.toString());
    }
  }
}

/// Provides the platform-specific [MediaImageProcessor].
@Riverpod(keepAlive: true)
MediaImageProcessor mediaImageProcessor(Ref ref) {
  return MediaImageProcessor();
}

/// Provides the [MediaUploadService] using a dedicated bare [Dio] instance
/// without GastroGit auth, cache, or retry interceptors.
@Riverpod(keepAlive: true)
MediaUploadService mediaUploadService(Ref ref) {
  final mediaApiClient = ref.watch(mediaApiClientProvider);
  final imageProcessor = ref.watch(mediaImageProcessorProvider);
  final bareUploadDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );
  ref.onDispose(bareUploadDio.close);

  return MediaUploadService(
    mediaApiClient: mediaApiClient,
    imageProcessor: imageProcessor,
    uploadDio: bareUploadDio,
    isWeb: kIsWeb,
  );
}
