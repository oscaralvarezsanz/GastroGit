// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_media_upload_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateMediaUploadRequestCWProxy {
  CreateMediaUploadRequest purpose(MediaPurpose purpose);

  CreateMediaUploadRequest contentType(String contentType);

  CreateMediaUploadRequest sizeBytes(int sizeBytes);

  CreateMediaUploadRequest sha256(String sha256);

  CreateMediaUploadRequest width(int? width);

  CreateMediaUploadRequest height(int? height);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateMediaUploadRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateMediaUploadRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateMediaUploadRequest call({
    MediaPurpose purpose,
    String contentType,
    int sizeBytes,
    String sha256,
    int? width,
    int? height,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateMediaUploadRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateMediaUploadRequest.copyWith.fieldName(...)`
class _$CreateMediaUploadRequestCWProxyImpl
    implements _$CreateMediaUploadRequestCWProxy {
  const _$CreateMediaUploadRequestCWProxyImpl(this._value);

  final CreateMediaUploadRequest _value;

  @override
  CreateMediaUploadRequest purpose(MediaPurpose purpose) =>
      this(purpose: purpose);

  @override
  CreateMediaUploadRequest contentType(String contentType) =>
      this(contentType: contentType);

  @override
  CreateMediaUploadRequest sizeBytes(int sizeBytes) =>
      this(sizeBytes: sizeBytes);

  @override
  CreateMediaUploadRequest sha256(String sha256) => this(sha256: sha256);

  @override
  CreateMediaUploadRequest width(int? width) => this(width: width);

  @override
  CreateMediaUploadRequest height(int? height) => this(height: height);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateMediaUploadRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateMediaUploadRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateMediaUploadRequest call({
    Object? purpose = const $CopyWithPlaceholder(),
    Object? contentType = const $CopyWithPlaceholder(),
    Object? sizeBytes = const $CopyWithPlaceholder(),
    Object? sha256 = const $CopyWithPlaceholder(),
    Object? width = const $CopyWithPlaceholder(),
    Object? height = const $CopyWithPlaceholder(),
  }) {
    return CreateMediaUploadRequest(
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
      width: width == const $CopyWithPlaceholder()
          ? _value.width
          // ignore: cast_nullable_to_non_nullable
          : width as int?,
      height: height == const $CopyWithPlaceholder()
          ? _value.height
          // ignore: cast_nullable_to_non_nullable
          : height as int?,
    );
  }
}

extension $CreateMediaUploadRequestCopyWith on CreateMediaUploadRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateMediaUploadRequest.copyWith(...)` or like so:`instanceOfCreateMediaUploadRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateMediaUploadRequestCWProxy get copyWith =>
      _$CreateMediaUploadRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateMediaUploadRequest _$CreateMediaUploadRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreateMediaUploadRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['purpose', 'contentType', 'sizeBytes', 'sha256'],
  );
  final val = CreateMediaUploadRequest(
    purpose: $checkedConvert(
      'purpose',
      (v) => $enumDecode(_$MediaPurposeEnumMap, v),
    ),
    contentType: $checkedConvert('contentType', (v) => v as String),
    sizeBytes: $checkedConvert('sizeBytes', (v) => (v as num).toInt()),
    sha256: $checkedConvert('sha256', (v) => v as String),
    width: $checkedConvert('width', (v) => (v as num?)?.toInt()),
    height: $checkedConvert('height', (v) => (v as num?)?.toInt()),
  );
  return val;
});

Map<String, dynamic> _$CreateMediaUploadRequestToJson(
  CreateMediaUploadRequest instance,
) => <String, dynamic>{
  'purpose': _$MediaPurposeEnumMap[instance.purpose]!,
  'contentType': instance.contentType,
  'sizeBytes': instance.sizeBytes,
  'sha256': instance.sha256,
  'width': ?instance.width,
  'height': ?instance.height,
};

const _$MediaPurposeEnumMap = {
  MediaPurpose.AVATAR: 'AVATAR',
  MediaPurpose.RECIPE_PHOTO: 'RECIPE_PHOTO',
};
