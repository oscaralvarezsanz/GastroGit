// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exported_media_asset.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExportedMediaAssetCWProxy {
  ExportedMediaAsset id(String id);

  ExportedMediaAsset purpose(MediaPurpose purpose);

  ExportedMediaAsset contentType(String contentType);

  ExportedMediaAsset sizeBytes(int sizeBytes);

  ExportedMediaAsset sha256(String sha256);

  ExportedMediaAsset createdAt(DateTime createdAt);

  ExportedMediaAsset downloadUrl(String? downloadUrl);

  ExportedMediaAsset downloadUrlExpiresAt(DateTime? downloadUrlExpiresAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExportedMediaAsset(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExportedMediaAsset(...).copyWith(id: 12, name: "My name")
  /// ````
  ExportedMediaAsset call({
    String id,
    MediaPurpose purpose,
    String contentType,
    int sizeBytes,
    String sha256,
    DateTime createdAt,
    String? downloadUrl,
    DateTime? downloadUrlExpiresAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExportedMediaAsset.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExportedMediaAsset.copyWith.fieldName(...)`
class _$ExportedMediaAssetCWProxyImpl implements _$ExportedMediaAssetCWProxy {
  const _$ExportedMediaAssetCWProxyImpl(this._value);

  final ExportedMediaAsset _value;

  @override
  ExportedMediaAsset id(String id) => this(id: id);

  @override
  ExportedMediaAsset purpose(MediaPurpose purpose) => this(purpose: purpose);

  @override
  ExportedMediaAsset contentType(String contentType) =>
      this(contentType: contentType);

  @override
  ExportedMediaAsset sizeBytes(int sizeBytes) => this(sizeBytes: sizeBytes);

  @override
  ExportedMediaAsset sha256(String sha256) => this(sha256: sha256);

  @override
  ExportedMediaAsset createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  ExportedMediaAsset downloadUrl(String? downloadUrl) =>
      this(downloadUrl: downloadUrl);

  @override
  ExportedMediaAsset downloadUrlExpiresAt(DateTime? downloadUrlExpiresAt) =>
      this(downloadUrlExpiresAt: downloadUrlExpiresAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExportedMediaAsset(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExportedMediaAsset(...).copyWith(id: 12, name: "My name")
  /// ````
  ExportedMediaAsset call({
    Object? id = const $CopyWithPlaceholder(),
    Object? purpose = const $CopyWithPlaceholder(),
    Object? contentType = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
    Object? sha256 = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
    Object? downloadUrl = const $CopyWithPlaceholder(),
    Object? downloadUrlExpiresAt = const $CopyWithPlaceholder(),
  }) {
    return ExportedMediaAsset(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      purpose: purpose == const $CopyWithPlaceholder()
          ? _value.purpose
          // ignore: cast_nullable_to_non_nullable
          : purpose as MediaPurpose,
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
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
      downloadUrl: downloadUrl == const $CopyWithPlaceholder()
          ? _value.downloadUrl
          // ignore: cast_nullable_to_non_nullable
          : downloadUrl as String?,
      downloadUrlExpiresAt: downloadUrlExpiresAt == const $CopyWithPlaceholder()
          ? _value.downloadUrlExpiresAt
          // ignore: cast_nullable_to_non_nullable
          : downloadUrlExpiresAt as DateTime?,
    );
  }
}

extension $ExportedMediaAssetCopyWith on ExportedMediaAsset {
  /// Returns a callable class that can be used as follows: `instanceOfExportedMediaAsset.copyWith(...)` or like so:`instanceOfExportedMediaAsset.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExportedMediaAssetCWProxy get copyWith =>
      _$ExportedMediaAssetCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportedMediaAsset _$ExportedMediaAssetFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ExportedMediaAsset', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'purpose',
          'contentType',
          'sizeBytes',
          'sha256',
          'createdAt',
        ],
      );
      final val = ExportedMediaAsset(
        id: $checkedConvert('id', (v) => v as String),
        purpose: $checkedConvert(
          'purpose',
          (v) => $enumDecode(_$MediaPurposeEnumMap, v),
        ),
        contentType: $checkedConvert('contentType', (v) => v as String),
        sizeBytes: $checkedConvert('sizeBytes', (v) => (v as num).toInt()),
        sha256: $checkedConvert('sha256', (v) => v as String),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
        downloadUrl: $checkedConvert('downloadUrl', (v) => v as String?),
        downloadUrlExpiresAt: $checkedConvert(
          'downloadUrlExpiresAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ExportedMediaAssetToJson(ExportedMediaAsset instance) =>
    <String, dynamic>{
      'id': instance.id,
      'purpose': _$MediaPurposeEnumMap[instance.purpose]!,
      'contentType': instance.contentType,
      'sizeBytes': instance.sizeBytes,
      'sha256': instance.sha256,
      'createdAt': instance.createdAt.toIso8601String(),
      'downloadUrl': ?instance.downloadUrl,
      'downloadUrlExpiresAt': ?instance.downloadUrlExpiresAt?.toIso8601String(),
    };

const _$MediaPurposeEnumMap = {
  MediaPurpose.AVATAR: 'AVATAR',
  MediaPurpose.RECIPE_PHOTO: 'RECIPE_PHOTO',
};
