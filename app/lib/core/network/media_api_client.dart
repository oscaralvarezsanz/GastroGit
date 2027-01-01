import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/dio_provider.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'media_api_client.g.dart';

/// Upload purpose accepted by [MediaApiClient], shielding callers outside
/// `core/network/` and `features/*/data/` from importing `package:gastrogit_api`.
enum MediaApiPurpose { avatar, recipePhoto }

/// Transport-agnostic grant returned by `POST /api/v1/media/uploads`.
@immutable
class MediaApiUploadGrant {
  const MediaApiUploadGrant({
    required this.mediaId,
    required this.alreadyExists,
    this.uploadUrl,
    this.requiredHeaders,
    this.url,
    this.expiresAt,
  });

  final String mediaId;
  final bool alreadyExists;
  final String? uploadUrl;
  final Map<String, String>? requiredHeaders;
  final String? url;
  final DateTime? expiresAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaApiUploadGrant &&
          runtimeType == other.runtimeType &&
          mediaId == other.mediaId &&
          alreadyExists == other.alreadyExists &&
          uploadUrl == other.uploadUrl &&
          mapEquals(requiredHeaders, other.requiredHeaders) &&
          url == other.url &&
          expiresAt == other.expiresAt;

  @override
  int get hashCode => Object.hash(
    mediaId,
    alreadyExists,
    uploadUrl,
    requiredHeaders == null
        ? null
        : Object.hashAll(
            requiredHeaders!.entries.map((e) => Object.hash(e.key, e.value)),
          ),
    url,
    expiresAt,
  );
}

/// Transport-agnostic confirmed asset returned by `POST /api/v1/media/{mediaId}/confirm`.
@immutable
class MediaApiAsset {
  const MediaApiAsset({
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
      other is MediaApiAsset &&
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
}

/// Thin wrapper around generated [MediaApi] kept inside `core/network/` to obey
/// architecture import rules (`import_rules_test.dart`).
class MediaApiClient {
  MediaApiClient({required MediaApi mediaApi}) : _mediaApi = mediaApi;

  final MediaApi _mediaApi;

  Future<Result<MediaApiUploadGrant, AppFailure>> requestMediaUpload({
    required MediaApiPurpose purpose,
    required String contentType,
    required int sizeBytes,
    required String sha256,
    int? width,
    int? height,
  }) {
    return guardApiCall(() async {
      final response = await _mediaApi.requestMediaUpload(
        createMediaUploadRequest: CreateMediaUploadRequest(
          purpose: switch (purpose) {
            MediaApiPurpose.avatar => MediaPurpose.AVATAR,
            MediaApiPurpose.recipePhoto => MediaPurpose.RECIPE_PHOTO,
          },
          contentType: contentType,
          sizeBytes: sizeBytes,
          sha256: sha256,
          width: width,
          height: height,
        ),
      );

      final data = response.data;
      if (data == null) {
        throw StateError('Empty response from requestMediaUpload.');
      }

      return MediaApiUploadGrant(
        mediaId: data.mediaId,
        alreadyExists: data.alreadyExists,
        uploadUrl: data.uploadUrl,
        requiredHeaders: data.requiredHeaders,
        url: data.url,
        expiresAt: data.expiresAt,
      );
    });
  }

  Future<Result<MediaApiAsset, AppFailure>> confirmMediaUpload({
    required String mediaId,
  }) {
    return guardApiCall(() async {
      final response = await _mediaApi.confirmMediaUpload(mediaId: mediaId);

      final data = response.data;
      if (data == null) {
        throw StateError('Empty response from confirmMediaUpload.');
      }

      return MediaApiAsset(
        mediaId: data.mediaId,
        sha256: data.sha256,
        width: data.width,
        height: data.height,
        url: data.url,
        expiresAt: data.expiresAt,
      );
    });
  }
}

/// Provides the shared [MediaApiClient] backed by the authenticated API [Dio] pipeline.
@Riverpod(keepAlive: true)
MediaApiClient mediaApiClient(Ref ref) {
  final api = ref.watch(gastroGitApiProvider);
  return MediaApiClient(mediaApi: api.getMediaApi());
}
