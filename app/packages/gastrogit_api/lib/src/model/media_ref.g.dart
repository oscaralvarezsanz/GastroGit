// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_ref.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MediaRefCWProxy {
  MediaRef mediaId(String mediaId);

  MediaRef sha256(String? sha256);

  MediaRef width(int? width);

  MediaRef height(int? height);

  MediaRef altText(String? altText);

  MediaRef url(String? url);

  MediaRef expiresAt(DateTime? expiresAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MediaRef(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MediaRef(...).copyWith(id: 12, name: "My name")
  /// ````
  MediaRef call({
    String mediaId,
    String? sha256,
    int? width,
    int? height,
    String? altText,
    String? url,
    DateTime? expiresAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMediaRef.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMediaRef.copyWith.fieldName(...)`
class _$MediaRefCWProxyImpl implements _$MediaRefCWProxy {
  const _$MediaRefCWProxyImpl(this._value);

  final MediaRef _value;

  @override
  MediaRef mediaId(String mediaId) => this(mediaId: mediaId);

  @override
  MediaRef sha256(String? sha256) => this(sha256: sha256);

  @override
  MediaRef width(int? width) => this(width: width);

  @override
  MediaRef height(int? height) => this(height: height);

  @override
  MediaRef altText(String? altText) => this(altText: altText);

  @override
  MediaRef url(String? url) => this(url: url);

  @override
  MediaRef expiresAt(DateTime? expiresAt) => this(expiresAt: expiresAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MediaRef(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MediaRef(...).copyWith(id: 12, name: "My name")
  /// ````
  MediaRef call({
    Object? mediaId = const $CopyWithPlaceholder(),
    Object? sha256 = const $CopyWithPlaceholder(),
    Object? width = const $CopyWithPlaceholder(),
    Object? height = const $CopyWithPlaceholder(),
    Object? altText = const $CopyWithPlaceholder(),
    Object? url = const $CopyWithPlaceholder(),
    Object? expiresAt = const $CopyWithPlaceholder(),
  }) {
    return MediaRef(
      mediaId: mediaId == const $CopyWithPlaceholder()
          ? _value.mediaId
          // ignore: cast_nullable_to_non_nullable
          : mediaId as String,
      sha256: sha256 == const $CopyWithPlaceholder()
          ? _value.sha256
          // ignore: cast_nullable_to_non_nullable
          : sha256 as String?,
      width: width == const $CopyWithPlaceholder()
          ? _value.width
          // ignore: cast_nullable_to_non_nullable
          : width as int?,
      height: height == const $CopyWithPlaceholder()
          ? _value.height
          // ignore: cast_nullable_to_non_nullable
          : height as int?,
      altText: altText == const $CopyWithPlaceholder()
          ? _value.altText
          // ignore: cast_nullable_to_non_nullable
          : altText as String?,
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

extension $MediaRefCopyWith on MediaRef {
  /// Returns a callable class that can be used as follows: `instanceOfMediaRef.copyWith(...)` or like so:`instanceOfMediaRef.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MediaRefCWProxy get copyWith => _$MediaRefCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaRef _$MediaRefFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MediaRef', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['mediaId']);
      final val = MediaRef(
        mediaId: $checkedConvert('mediaId', (v) => v as String),
        sha256: $checkedConvert('sha256', (v) => v as String?),
        width: $checkedConvert('width', (v) => (v as num?)?.toInt()),
        height: $checkedConvert('height', (v) => (v as num?)?.toInt()),
        altText: $checkedConvert('altText', (v) => v as String?),
        url: $checkedConvert('url', (v) => v as String?),
        expiresAt: $checkedConvert(
          'expiresAt',
          (v) => v == null ? null : DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MediaRefToJson(MediaRef instance) => <String, dynamic>{
  'mediaId': instance.mediaId,
  'sha256': ?instance.sha256,
  'width': ?instance.width,
  'height': ?instance.height,
  'altText': ?instance.altText,
  'url': ?instance.url,
  'expiresAt': ?instance.expiresAt?.toIso8601String(),
};
