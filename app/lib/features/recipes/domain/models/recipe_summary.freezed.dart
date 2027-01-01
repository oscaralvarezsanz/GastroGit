// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$RecipeSummary {
  String get id => throw _privateConstructorUsedError;
  String get ownerId => throw _privateConstructorUsedError;
  String get ownerHandle => throw _privateConstructorUsedError;
  MediaRefView? get ownerAvatar => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get slug => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  bool get isPublic => throw _privateConstructorUsedError;
  String? get defaultBranchId => throw _privateConstructorUsedError;
  MediaRefView? get coverPhoto => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Create a copy of RecipeSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecipeSummaryCopyWith<RecipeSummary> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecipeSummaryCopyWith<$Res> {
  factory $RecipeSummaryCopyWith(
    RecipeSummary value,
    $Res Function(RecipeSummary) then,
  ) = _$RecipeSummaryCopyWithImpl<$Res, RecipeSummary>;
  @useResult
  $Res call({
    String id,
    String ownerId,
    String ownerHandle,
    MediaRefView? ownerAvatar,
    String name,
    String slug,
    String? description,
    bool isPublic,
    String? defaultBranchId,
    MediaRefView? coverPhoto,
    DateTime createdAt,
  });

  $MediaRefViewCopyWith<$Res>? get ownerAvatar;
  $MediaRefViewCopyWith<$Res>? get coverPhoto;
}

/// @nodoc
class _$RecipeSummaryCopyWithImpl<$Res, $Val extends RecipeSummary>
    implements $RecipeSummaryCopyWith<$Res> {
  _$RecipeSummaryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecipeSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? ownerId = null,
    Object? ownerHandle = null,
    Object? ownerAvatar = freezed,
    Object? name = null,
    Object? slug = null,
    Object? description = freezed,
    Object? isPublic = null,
    Object? defaultBranchId = freezed,
    Object? coverPhoto = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            ownerId: null == ownerId
                ? _value.ownerId
                : ownerId // ignore: cast_nullable_to_non_nullable
                      as String,
            ownerHandle: null == ownerHandle
                ? _value.ownerHandle
                : ownerHandle // ignore: cast_nullable_to_non_nullable
                      as String,
            ownerAvatar: freezed == ownerAvatar
                ? _value.ownerAvatar
                : ownerAvatar // ignore: cast_nullable_to_non_nullable
                      as MediaRefView?,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            slug: null == slug
                ? _value.slug
                : slug // ignore: cast_nullable_to_non_nullable
                      as String,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            isPublic: null == isPublic
                ? _value.isPublic
                : isPublic // ignore: cast_nullable_to_non_nullable
                      as bool,
            defaultBranchId: freezed == defaultBranchId
                ? _value.defaultBranchId
                : defaultBranchId // ignore: cast_nullable_to_non_nullable
                      as String?,
            coverPhoto: freezed == coverPhoto
                ? _value.coverPhoto
                : coverPhoto // ignore: cast_nullable_to_non_nullable
                      as MediaRefView?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }

  /// Create a copy of RecipeSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MediaRefViewCopyWith<$Res>? get ownerAvatar {
    if (_value.ownerAvatar == null) {
      return null;
    }

    return $MediaRefViewCopyWith<$Res>(_value.ownerAvatar!, (value) {
      return _then(_value.copyWith(ownerAvatar: value) as $Val);
    });
  }

  /// Create a copy of RecipeSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $MediaRefViewCopyWith<$Res>? get coverPhoto {
    if (_value.coverPhoto == null) {
      return null;
    }

    return $MediaRefViewCopyWith<$Res>(_value.coverPhoto!, (value) {
      return _then(_value.copyWith(coverPhoto: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$RecipeSummaryImplCopyWith<$Res>
    implements $RecipeSummaryCopyWith<$Res> {
  factory _$$RecipeSummaryImplCopyWith(
    _$RecipeSummaryImpl value,
    $Res Function(_$RecipeSummaryImpl) then,
  ) = __$$RecipeSummaryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String ownerId,
    String ownerHandle,
    MediaRefView? ownerAvatar,
    String name,
    String slug,
    String? description,
    bool isPublic,
    String? defaultBranchId,
    MediaRefView? coverPhoto,
    DateTime createdAt,
  });

  @override
  $MediaRefViewCopyWith<$Res>? get ownerAvatar;
  @override
  $MediaRefViewCopyWith<$Res>? get coverPhoto;
}

/// @nodoc
class __$$RecipeSummaryImplCopyWithImpl<$Res>
    extends _$RecipeSummaryCopyWithImpl<$Res, _$RecipeSummaryImpl>
    implements _$$RecipeSummaryImplCopyWith<$Res> {
  __$$RecipeSummaryImplCopyWithImpl(
    _$RecipeSummaryImpl _value,
    $Res Function(_$RecipeSummaryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecipeSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? ownerId = null,
    Object? ownerHandle = null,
    Object? ownerAvatar = freezed,
    Object? name = null,
    Object? slug = null,
    Object? description = freezed,
    Object? isPublic = null,
    Object? defaultBranchId = freezed,
    Object? coverPhoto = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _$RecipeSummaryImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        ownerId: null == ownerId
            ? _value.ownerId
            : ownerId // ignore: cast_nullable_to_non_nullable
                  as String,
        ownerHandle: null == ownerHandle
            ? _value.ownerHandle
            : ownerHandle // ignore: cast_nullable_to_non_nullable
                  as String,
        ownerAvatar: freezed == ownerAvatar
            ? _value.ownerAvatar
            : ownerAvatar // ignore: cast_nullable_to_non_nullable
                  as MediaRefView?,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        slug: null == slug
            ? _value.slug
            : slug // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        isPublic: null == isPublic
            ? _value.isPublic
            : isPublic // ignore: cast_nullable_to_non_nullable
                  as bool,
        defaultBranchId: freezed == defaultBranchId
            ? _value.defaultBranchId
            : defaultBranchId // ignore: cast_nullable_to_non_nullable
                  as String?,
        coverPhoto: freezed == coverPhoto
            ? _value.coverPhoto
            : coverPhoto // ignore: cast_nullable_to_non_nullable
                  as MediaRefView?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc

class _$RecipeSummaryImpl implements _RecipeSummary {
  const _$RecipeSummaryImpl({
    required this.id,
    required this.ownerId,
    required this.ownerHandle,
    this.ownerAvatar,
    required this.name,
    required this.slug,
    this.description,
    required this.isPublic,
    this.defaultBranchId,
    this.coverPhoto,
    required this.createdAt,
  });

  @override
  final String id;
  @override
  final String ownerId;
  @override
  final String ownerHandle;
  @override
  final MediaRefView? ownerAvatar;
  @override
  final String name;
  @override
  final String slug;
  @override
  final String? description;
  @override
  final bool isPublic;
  @override
  final String? defaultBranchId;
  @override
  final MediaRefView? coverPhoto;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'RecipeSummary(id: $id, ownerId: $ownerId, ownerHandle: $ownerHandle, ownerAvatar: $ownerAvatar, name: $name, slug: $slug, description: $description, isPublic: $isPublic, defaultBranchId: $defaultBranchId, coverPhoto: $coverPhoto, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecipeSummaryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.ownerId, ownerId) || other.ownerId == ownerId) &&
            (identical(other.ownerHandle, ownerHandle) ||
                other.ownerHandle == ownerHandle) &&
            (identical(other.ownerAvatar, ownerAvatar) ||
                other.ownerAvatar == ownerAvatar) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.slug, slug) || other.slug == slug) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.isPublic, isPublic) ||
                other.isPublic == isPublic) &&
            (identical(other.defaultBranchId, defaultBranchId) ||
                other.defaultBranchId == defaultBranchId) &&
            (identical(other.coverPhoto, coverPhoto) ||
                other.coverPhoto == coverPhoto) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    ownerId,
    ownerHandle,
    ownerAvatar,
    name,
    slug,
    description,
    isPublic,
    defaultBranchId,
    coverPhoto,
    createdAt,
  );

  /// Create a copy of RecipeSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecipeSummaryImplCopyWith<_$RecipeSummaryImpl> get copyWith =>
      __$$RecipeSummaryImplCopyWithImpl<_$RecipeSummaryImpl>(this, _$identity);
}

abstract class _RecipeSummary implements RecipeSummary {
  const factory _RecipeSummary({
    required final String id,
    required final String ownerId,
    required final String ownerHandle,
    final MediaRefView? ownerAvatar,
    required final String name,
    required final String slug,
    final String? description,
    required final bool isPublic,
    final String? defaultBranchId,
    final MediaRefView? coverPhoto,
    required final DateTime createdAt,
  }) = _$RecipeSummaryImpl;

  @override
  String get id;
  @override
  String get ownerId;
  @override
  String get ownerHandle;
  @override
  MediaRefView? get ownerAvatar;
  @override
  String get name;
  @override
  String get slug;
  @override
  String? get description;
  @override
  bool get isPublic;
  @override
  String? get defaultBranchId;
  @override
  MediaRefView? get coverPhoto;
  @override
  DateTime get createdAt;

  /// Create a copy of RecipeSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecipeSummaryImplCopyWith<_$RecipeSummaryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
