// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_upload_grant_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MediaUploadGrantResponseCWProxy {
  MediaUploadGrantResponse mediaId(String mediaId);

  MediaUploadGrantResponse status(MediaStatus status);

  MediaUploadGrantResponse alreadyExists(bool alreadyExists);

  MediaUploadGrantResponse uploadUrl(String? uploadUrl);

  MediaUploadGrantResponse requiredHeaders(
    Map<String, String>? requiredHeaders,
  );

  MediaUploadGrantResponse url(String? url);

  MediaUploadGrantResponse expiresAt(DateTime? expiresAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MediaUploadGrantResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MediaUploadGrantResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  MediaUploadGrantResponse call({
    String mediaId,
    MediaStatus status,
    bool alreadyExists,
    String? uploadUrl,
    Map<String, String>? requiredHeaders,
    String? url,
    DateTime? expiresAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMediaUploadGrantResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMediaUploadGrantResponse.copyWith.fieldName(...)`
class _$MediaUploadGrantResponseCWProxyImpl
    implements _$MediaUploadGrantResponseCWProxy {
  const _$MediaUploadGrantResponseCWProxyImpl(this._value);

  final MediaUploadGrantResponse _value;

  @override
  MediaUploadGrantResponse mediaId(String mediaId) => this(mediaId: mediaId);

  @override
  MediaUploadGrantResponse status(MediaStatus status) => this(status: status);

  @override
  MediaUploadGrantResponse alreadyExists(bool alreadyExists) =>
      this(alreadyExists: alreadyExists);

  @override
  MediaUploadGrantResponse uploadUrl(String? uploadUrl) =>
      this(uploadUrl: uploadUrl);

  @override
  MediaUploadGrantResponse requiredHeaders(
    Map<String, String>? requiredHeaders,
  ) => this(requiredHeaders: requiredHeaders);

  @override
  MediaUploadGrantResponse url(String? url) => this(url: url);

  @override
  MediaUploadGrantResponse expiresAt(DateTime? expiresAt) =>
      this(expiresAt: expiresAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MediaUploadGrantResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MediaUploadGrantResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  MediaUploadGrantResponse call({
    Object? mediaId = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? alreadyExists = const $CopyWithPlaceholder(),
    Object? uploadUrl = const $CopyWithPlaceholder(),
    Object? requiredHeaders = const $CopyWithPlaceholder(),
    Object? url = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
  }) {
    return MediaUploadGrantResponse(
      mediaId: mediaId == const $CopyWithPlaceholder()
          ? _value.mediaId
          // ignore: cast_nullable_to_non_nullable
          : mediaId as String,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as MediaStatus,
      alreadyExists: alreadyExists == const $CopyWithPlaceholder()
          ? _value.alreadyExists
          // ignore: cast_nullable_to_non_nullable
          : alreadyExists as bool,
      uploadUrl: uploadUrl == const $CopyWithPlaceholder()
          ? _value.uploadUrl
          // ignore: cast_nullable_to_non_nullable
          : uploadUrl as String?,
      requiredHeaders: requiredHeaders == const $CopyWithPlaceholder()
          ? _value.requiredHeaders
          // ignore: cast_nullable_to_non_nullable
          : requiredHeaders as Map<String, String>?,
      url: url == const $CopyWithPlaceholder()
          ? _value.url
          // ignore: cast_nullable_to_non_nullable
          : url as String?,
      expiresAt: expiresAt == const $CopyWithPlaceholder()
          ? _value.expiresAt
          // ignore: cast_nullable_to_non_nullable
          : expiresAt as DateTime?,
    );
  }
}

extension $MediaUploadGrantResponseCopyWith on MediaUploadGrantResponse {
  /// Returns a callable class that can be used as follows: `instanceOfMediaUploadGrantResponse.copyWith(...)` or like so:`instanceOfMediaUploadGrantResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MediaUploadGrantResponseCWProxy get copyWith =>
      _$MediaUploadGrantResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaUploadGrantResponse _$MediaUploadGrantResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MediaUploadGrantResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['mediaId', 'status', 'alreadyExists']);
  final val = MediaUploadGrantResponse(
    mediaId: $checkedConvert('mediaId', (v) => v as String),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(_$MediaStatusEnumMap, v),
    ),
    alreadyExists: $checkedConvert('alreadyExists', (v) => v as bool),
    uploadUrl: $checkedConvert('uploadUrl', (v) => v as String?),
    requiredHeaders: $checkedConvert(
      'requiredHeaders',
      (v) =>
          (v as Map<String, dynamic>?)?.map((k, e) => MapEntry(k, e as String)),
    ),
    url: $checkedConvert('url', (v) => v as String?),
    expiresAt: $checkedConvert(
      'expiresAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$MediaUploadGrantResponseToJson(
  MediaUploadGrantResponse instance,
) => <String, dynamic>{
  'mediaId': instance.mediaId,
  'status': _$MediaStatusEnumMap[instance.status]!,
  'alreadyExists': instance.alreadyExists,
  'uploadUrl': ?instance.uploadUrl,
  'requiredHeaders': ?instance.requiredHeaders,
  'url': ?instance.url,
  'expiresAt': ?instance.expiresAt?.toIso8601String(),
};

const _$MediaStatusEnumMap = {
  MediaStatus.PENDING: 'PENDING',
  MediaStatus.READY: 'READY',
  MediaStatus.DELETED: 'DELETED',
};
