// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_asset_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MediaAssetResponseCWProxy {
  MediaAssetResponse mediaId(String mediaId);

  MediaAssetResponse purpose(MediaPurpose purpose);

  MediaAssetResponse status(MediaStatus status);

  MediaAssetResponse contentType(String contentType);

  MediaAssetResponse sizeBytes(int sizeBytes);

  MediaAssetResponse sha256(String sha256);

  MediaAssetResponse width(int? width);

  MediaAssetResponse height(int? height);

  MediaAssetResponse url(String? url);

  MediaAssetResponse expiresAt(DateTime? expiresAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MediaAssetResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MediaAssetResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  MediaAssetResponse call({
    String mediaId,
    MediaPurpose purpose,
    MediaStatus status,
    String contentType,
    int sizeBytes,
    String sha256,
    int? width,
    int? height,
    String? url,
    DateTime? expiresAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMediaAssetResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMediaAssetResponse.copyWith.fieldName(...)`
class _$MediaAssetResponseCWProxyImpl implements _$MediaAssetResponseCWProxy {
  const _$MediaAssetResponseCWProxyImpl(this._value);

  final MediaAssetResponse _value;

  @override
  MediaAssetResponse mediaId(String mediaId) => this(mediaId: mediaId);

  @override
  MediaAssetResponse purpose(MediaPurpose purpose) => this(purpose: purpose);

  @override
  MediaAssetResponse status(MediaStatus status) => this(status: status);

  @override
  MediaAssetResponse contentType(String contentType) =>
      this(contentType: contentType);

  @override
  MediaAssetResponse sizeBytes(int sizeBytes) => this(sizeBytes: sizeBytes);

  @override
  MediaAssetResponse sha256(String sha256) => this(sha256: sha256);

  @override
  MediaAssetResponse width(int? width) => this(width: width);

  @override
  MediaAssetResponse height(int? height) => this(height: height);

  @override
  MediaAssetResponse url(String? url) => this(url: url);

  @override
  MediaAssetResponse expiresAt(DateTime? expiresAt) =>
      this(expiresAt: expiresAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MediaAssetResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MediaAssetResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  MediaAssetResponse call({
    Object? mediaId = const $CopyWithPlaceholder(),
    Object? purpose = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? contentType = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
    Object? sha256 = const $CopyWithPlaceholder(),
    Object? width = const $CopyWithPlaceholder(),
    Object? height = const $CopyWithPlaceholder(),
    Object? url = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
  }) {
    return MediaAssetResponse(
      mediaId: mediaId == const $CopyWithPlaceholder()
          ? _value.mediaId
          // ignore: cast_nullable_to_non_nullable
          : mediaId as String,
      purpose: purpose == const $CopyWithPlaceholder()
          ? _value.purpose
          // ignore: cast_nullable_to_non_nullable
          : purpose as MediaPurpose,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as MediaStatus,
      contentType: contentType == const $CopyWithPlaceholder()
          ? _value.contentType
          // ignore: cast_nullable_to_non_nullable
          : contentType as String,
      sizeBytes: sizeBytes == const $CopyWithPlaceholder()
          ? _value.sizeBytes
          // ignore: cast_nullable_to_non_nullable
          : sizeBytes as int,
      sha256: sha256 == const $CopyWithPlaceholder()
          ? _value.sha256
          // ignore: cast_nullable_to_non_nullable
          : sha256 as String,
      width: width == const $CopyWithPlaceholder()
          ? _value.width
          // ignore: cast_nullable_to_non_nullable
          : width as int?,
      height: height == const $CopyWithPlaceholder()
          ? _value.height
          // ignore: cast_nullable_to_non_nullable
          : height as int?,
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

extension $MediaAssetResponseCopyWith on MediaAssetResponse {
  /// Returns a callable class that can be used as follows: `instanceOfMediaAssetResponse.copyWith(...)` or like so:`instanceOfMediaAssetResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MediaAssetResponseCWProxy get copyWith =>
      _$MediaAssetResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaAssetResponse _$MediaAssetResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MediaAssetResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'mediaId',
          'purpose',
          'status',
          'contentType',
          'sizeBytes',
          'sha256',
        ],
      );
      final val = MediaAssetResponse(
        mediaId: $checkedConvert('mediaId', (v) => v as String),
        purpose: $checkedConvert(
          'purpose',
          (v) => $enumDecode(_$MediaPurposeEnumMap, v),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$MediaStatusEnumMap, v),
        ),
        contentType: $checkedConvert('contentType', (v) => v as String),
        sizeBytes: $checkedConvert('sizeBytes', (v) => (v as num).toInt()),
        sha256: $checkedConvert('sha256', (v) => v as String),
        width: $checkedConvert('width', (v) => (v as num?)?.toInt()),
        height: $checkedConvert('height', (v) => (v as num?)?.toInt()),
        url: $checkedConvert('url', (v) => v as String?),
        expiresAt: $checkedConvert(
          'expiresAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MediaAssetResponseToJson(MediaAssetResponse instance) =>
    <String, dynamic>{
      'mediaId': instance.mediaId,
      'purpose': _$MediaPurposeEnumMap[instance.purpose]!,
      'status': _$MediaStatusEnumMap[instance.status]!,
      'contentType': instance.contentType,
      'sizeBytes': instance.sizeBytes,
      'sha256': instance.sha256,
      'width': ?instance.width,
      'height': ?instance.height,
      'url': ?instance.url,
      'expiresAt': ?instance.expiresAt?.toIso8601String(),
    };

const _$MediaPurposeEnumMap = {
  MediaPurpose.AVATAR: 'AVATAR',
  MediaPurpose.RECIPE_PHOTO: 'RECIPE_PHOTO',
};

const _$MediaStatusEnumMap = {
  MediaStatus.PENDING: 'PENDING',
  MediaStatus.READY: 'READY',
  MediaStatus.DELETED: 'DELETED',
};
