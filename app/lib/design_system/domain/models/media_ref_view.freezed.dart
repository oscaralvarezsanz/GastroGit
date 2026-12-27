// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'media_ref_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$MediaRefView {
  String get mediaId => throw _privateConstructorUsedError;
  String? get sha256 => throw _privateConstructorUsedError;
  int? get width => throw _privateConstructorUsedError;
  int? get height => throw _privateConstructorUsedError;
  String? get altText => throw _privateConstructorUsedError;
  String? get url => throw _privateConstructorUsedError;
  DateTime? get expiresAt => throw _privateConstructorUsedError;

  /// Create a copy of MediaRefView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MediaRefViewCopyWith<MediaRefView> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MediaRefViewCopyWith<$Res> {
  factory $MediaRefViewCopyWith(
    MediaRefView value,
    $Res Function(MediaRefView) then,
  ) = _$MediaRefViewCopyWithImpl<$Res, MediaRefView>;
  @useResult
  $Res call({
    String mediaId,
    String? sha256,
    int? width,
    int? height,
    String? altText,
    String? url,
    DateTime? expiresAt,
  });
}

/// @nodoc
class _$MediaRefViewCopyWithImpl<$Res, $Val extends MediaRefView>
    implements $MediaRefViewCopyWith<$Res> {
  _$MediaRefViewCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MediaRefView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? mediaId = null,
    Object? sha256 = freezed,
    Object? width = freezed,
    Object? height = freezed,
    Object? altText = freezed,
    Object? url = freezed,
    Object? expiresAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            mediaId: null == mediaId
                ? _value.mediaId
                : mediaId // ignore: cast_nullable_to_non_nullable
                      as String,
            sha256: freezed == sha256
                ? _value.sha256
                : sha256 // ignore: cast_nullable_to_non_nullable
                      as String?,
            width: freezed == width
                ? _value.width
                : width // ignore: cast_nullable_to_non_nullable
                      as int?,
            height: freezed == height
                ? _value.height
                : height // ignore: cast_nullable_to_non_nullable
                      as int?,
            altText: freezed == altText
                ? _value.altText
                : altText // ignore: cast_nullable_to_non_nullable
                      as String?,
            url: freezed == url
                ? _value.url
                : url // ignore: cast_nullable_to_non_nullable
                      as String?,
            expiresAt: freezed == expiresAt
                ? _value.expiresAt
                : expiresAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MediaRefViewImplCopyWith<$Res>
    implements $MediaRefViewCopyWith<$Res> {
  factory _$$MediaRefViewImplCopyWith(
    _$MediaRefViewImpl value,
    $Res Function(_$MediaRefViewImpl) then,
  ) = __$$MediaRefViewImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String mediaId,
    String? sha256,
    int? width,
    int? height,
    String? altText,
    String? url,
    DateTime? expiresAt,
  });
}

/// @nodoc
class __$$MediaRefViewImplCopyWithImpl<$Res>
    extends _$MediaRefViewCopyWithImpl<$Res, _$MediaRefViewImpl>
    implements _$$MediaRefViewImplCopyWith<$Res> {
  __$$MediaRefViewImplCopyWithImpl(
    _$MediaRefViewImpl _value,
    $Res Function(_$MediaRefViewImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MediaRefView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? mediaId = null,
    Object? sha256 = freezed,
    Object? width = freezed,
    Object? height = freezed,
    Object? altText = freezed,
    Object? url = freezed,
    Object? expiresAt = freezed,
  }) {
    return _then(
      _$MediaRefViewImpl(
        mediaId: null == mediaId
            ? _value.mediaId
            : mediaId // ignore: cast_nullable_to_non_nullable
                  as String,
        sha256: freezed == sha256
            ? _value.sha256
            : sha256 // ignore: cast_nullable_to_non_nullable
                  as String?,
        width: freezed == width
            ? _value.width
            : width // ignore: cast_nullable_to_non_nullable
                  as int?,
        height: freezed == height
            ? _value.height
            : height // ignore: cast_nullable_to_non_nullable
                  as int?,
        altText: freezed == altText
            ? _value.altText
            : altText // ignore: cast_nullable_to_non_nullable
                  as String?,
        url: freezed == url
            ? _value.url
            : url // ignore: cast_nullable_to_non_nullable
                  as String?,
        expiresAt: freezed == expiresAt
            ? _value.expiresAt
            : expiresAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc

class _$MediaRefViewImpl implements _MediaRefView {
  const _$MediaRefViewImpl({
    required this.mediaId,
    this.sha256,
    this.width,
    this.height,
    this.altText,
    this.url,
    this.expiresAt,
  });

  @override
  final String mediaId;
  @override
  final String? sha256;
  @override
  final int? width;
  @override
  final int? height;
  @override
  final String? altText;
  @override
  final String? url;
  @override
  final DateTime? expiresAt;

  @override
  String toString() {
    return 'MediaRefView(mediaId: $mediaId, sha256: $sha256, width: $width, height: $height, altText: $altText, url: $url, expiresAt: $expiresAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MediaRefViewImpl &&
            (identical(other.mediaId, mediaId) || other.mediaId == mediaId) &&
            (identical(other.sha256, sha256) || other.sha256 == sha256) &&
            (identical(other.width, width) || other.width == width) &&
            (identical(other.height, height) || other.height == height) &&
            (identical(other.altText, altText) || other.altText == altText) &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.expiresAt, expiresAt) ||
                other.expiresAt == expiresAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    mediaId,
    sha256,
    width,
    height,
    altText,
    url,
    expiresAt,
  );

  /// Create a copy of MediaRefView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MediaRefViewImplCopyWith<_$MediaRefViewImpl> get copyWith =>
      __$$MediaRefViewImplCopyWithImpl<_$MediaRefViewImpl>(this, _$identity);
}

abstract class _MediaRefView implements MediaRefView {
  const factory _MediaRefView({
    required final String mediaId,
    final String? sha256,
    final int? width,
    final int? height,
    final String? altText,
    final String? url,
    final DateTime? expiresAt,
  }) = _$MediaRefViewImpl;

  @override
  String get mediaId;
  @override
  String? get sha256;
  @override
  int? get width;
  @override
  int? get height;
  @override
  String? get altText;
  @override
  String? get url;
  @override
  DateTime? get expiresAt;

  /// Create a copy of MediaRefView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MediaRefViewImplCopyWith<_$MediaRefViewImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
