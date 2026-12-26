// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_detail_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RecipeDetailResponseCWProxy {
  RecipeDetailResponse id(String id);

  RecipeDetailResponse ownerId(String ownerId);

  RecipeDetailResponse ownerHandle(String ownerHandle);

  RecipeDetailResponse ownerAvatar(MediaRef? ownerAvatar);

  RecipeDetailResponse name(String name);

  RecipeDetailResponse slug(String slug);

  RecipeDetailResponse description(String? description);

  RecipeDetailResponse visibility(RecipeVisibility visibility);

  RecipeDetailResponse defaultBranchId(String defaultBranchId);

  RecipeDetailResponse defaultBranchName(String defaultBranchName);

  RecipeDetailResponse headCommit(CommitSummaryResponse headCommit);

  RecipeDetailResponse coverPhoto(MediaRef? coverPhoto);

  RecipeDetailResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecipeDetailResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecipeDetailResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  RecipeDetailResponse call({
    String id,
    String ownerId,
    String ownerHandle,
    MediaRef? ownerAvatar,
    String name,
    String slug,
    String? description,
    RecipeVisibility visibility,
    String defaultBranchId,
    String defaultBranchName,
    CommitSummaryResponse headCommit,
    MediaRef? coverPhoto,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRecipeDetailResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRecipeDetailResponse.copyWith.fieldName(...)`
class _$RecipeDetailResponseCWProxyImpl
    implements _$RecipeDetailResponseCWProxy {
  const _$RecipeDetailResponseCWProxyImpl(this._value);

  final RecipeDetailResponse _value;

  @override
  RecipeDetailResponse id(String id) => this(id: id);

  @override
  RecipeDetailResponse ownerId(String ownerId) => this(ownerId: ownerId);

  @override
  RecipeDetailResponse ownerHandle(String ownerHandle) =>
      this(ownerHandle: ownerHandle);

  @override
  RecipeDetailResponse ownerAvatar(MediaRef? ownerAvatar) =>
      this(ownerAvatar: ownerAvatar);

  @override
  RecipeDetailResponse name(String name) => this(name: name);

  @override
  RecipeDetailResponse slug(String slug) => this(slug: slug);

  @override
  RecipeDetailResponse description(String? description) =>
      this(description: description);

  @override
  RecipeDetailResponse visibility(RecipeVisibility visibility) =>
      this(visibility: visibility);

  @override
  RecipeDetailResponse defaultBranchId(String defaultBranchId) =>
      this(defaultBranchId: defaultBranchId);

  @override
  RecipeDetailResponse defaultBranchName(String defaultBranchName) =>
      this(defaultBranchName: defaultBranchName);

  @override
  RecipeDetailResponse headCommit(CommitSummaryResponse headCommit) =>
      this(headCommit: headCommit);

  @override
  RecipeDetailResponse coverPhoto(MediaRef? coverPhoto) =>
      this(coverPhoto: coverPhoto);

  @override
  RecipeDetailResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecipeDetailResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecipeDetailResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  RecipeDetailResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? ownerId = const $CopyWithPlaceholder(),
    Object? ownerHandle = const $CopyWithPlaceholder(),
    Object? ownerAvatar = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? slug = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? visibility = const $CopyWithPlaceholder(),
    Object? defaultBranchId = const $CopyWithPlaceholder(),
    Object? defaultBranchName = const $CopyWithPlaceholder(),
    Object? headCommit = const $CopyWithPlaceholder(),
    Object? coverPhoto = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return RecipeDetailResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      ownerId: ownerId == const $CopyWithPlaceholder()
          ? _value.ownerId
          // ignore: cast_nullable_to_non_nullable
          : ownerId as String,
      ownerHandle: ownerHandle == const $CopyWithPlaceholder()
          ? _value.ownerHandle
          // ignore: cast_nullable_to_non_nullable
          : ownerHandle as String,
      ownerAvatar: ownerAvatar == const $CopyWithPlaceholder()
          ? _value.ownerAvatar
          // ignore: cast_nullable_to_non_nullable
          : ownerAvatar as MediaRef?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      slug: slug == const $CopyWithPlaceholder()
          ? _value.slug
          // ignore: cast_nullable_to_non_nullable
          : slug as String,
      description: description == const $CopyWithPlaceholder()
          ? _value.description
          // ignore: cast_nullable_to_non_nullable
          : description as String?,
      visibility: visibility == const $CopyWithPlaceholder()
          ? _value.visibility
          // ignore: cast_nullable_to_non_nullable
          : visibility as RecipeVisibility,
      defaultBranchId: defaultBranchId == const $CopyWithPlaceholder()
          ? _value.defaultBranchId
          // ignore: cast_nullable_to_non_nullable
          : defaultBranchId as String,
      defaultBranchName: defaultBranchName == const $CopyWithPlaceholder()
          ? _value.defaultBranchName
          // ignore: cast_nullable_to_non_nullable
          : defaultBranchName as String,
      headCommit: headCommit == const $CopyWithPlaceholder()
          ? _value.headCommit
          // ignore: cast_nullable_to_non_nullable
          : headCommit as CommitSummaryResponse,
      coverPhoto: coverPhoto == const $CopyWithPlaceholder()
          ? _value.coverPhoto
          // ignore: cast_nullable_to_non_nullable
          : coverPhoto as MediaRef?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $RecipeDetailResponseCopyWith on RecipeDetailResponse {
  /// Returns a callable class that can be used as follows: `instanceOfRecipeDetailResponse.copyWith(...)` or like so:`instanceOfRecipeDetailResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RecipeDetailResponseCWProxy get copyWith =>
      _$RecipeDetailResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecipeDetailResponse _$RecipeDetailResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RecipeDetailResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'ownerId',
      'ownerHandle',
      'name',
      'slug',
      'visibility',
      'defaultBranchId',
      'defaultBranchName',
      'headCommit',
      'createdAt',
    ],
  );
  final val = RecipeDetailResponse(
    id: $checkedConvert('id', (v) => v as String),
    ownerId: $checkedConvert('ownerId', (v) => v as String),
    ownerHandle: $checkedConvert('ownerHandle', (v) => v as String),
    ownerAvatar: $checkedConvert(
      'ownerAvatar',
      (v) => v == null ? null : MediaRef.fromJson(v as Map<String, dynamic>),
    ),
    name: $checkedConvert('name', (v) => v as String),
    slug: $checkedConvert('slug', (v) => v as String),
    description: $checkedConvert('description', (v) => v as String?),
    visibility: $checkedConvert(
      'visibility',
      (v) => $enumDecode(_$RecipeVisibilityEnumMap, v),
    ),
    defaultBranchId: $checkedConvert('defaultBranchId', (v) => v as String),
    defaultBranchName: $checkedConvert('defaultBranchName', (v) => v as String),
    headCommit: $checkedConvert(
      'headCommit',
      (v) => CommitSummaryResponse.fromJson(v as Map<String, dynamic>),
    ),
    coverPhoto: $checkedConvert(
      'coverPhoto',
      (v) => v == null ? null : MediaRef.fromJson(v as Map<String, dynamic>),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$RecipeDetailResponseToJson(
  RecipeDetailResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'ownerId': instance.ownerId,
  'ownerHandle': instance.ownerHandle,
  'ownerAvatar': ?instance.ownerAvatar?.toJson(),
  'name': instance.name,
  'slug': instance.slug,
  'description': ?instance.description,
  'visibility': _$RecipeVisibilityEnumMap[instance.visibility]!,
  'defaultBranchId': instance.defaultBranchId,
  'defaultBranchName': instance.defaultBranchName,
  'headCommit': instance.headCommit.toJson(),
  'coverPhoto': ?instance.coverPhoto?.toJson(),
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$RecipeVisibilityEnumMap = {
  RecipeVisibility.PUBLIC: 'PUBLIC',
  RecipeVisibility.PRIVATE: 'PRIVATE',
};
