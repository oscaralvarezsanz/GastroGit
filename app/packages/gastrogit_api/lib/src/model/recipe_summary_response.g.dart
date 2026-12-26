// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_summary_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RecipeSummaryResponseCWProxy {
  RecipeSummaryResponse id(String id);

  RecipeSummaryResponse ownerId(String ownerId);

  RecipeSummaryResponse ownerHandle(String ownerHandle);

  RecipeSummaryResponse ownerAvatar(MediaRef? ownerAvatar);

  RecipeSummaryResponse name(String name);

  RecipeSummaryResponse slug(String slug);

  RecipeSummaryResponse description(String? description);

  RecipeSummaryResponse visibility(RecipeVisibility visibility);

  RecipeSummaryResponse defaultBranchId(String defaultBranchId);

  RecipeSummaryResponse coverPhoto(MediaRef? coverPhoto);

  RecipeSummaryResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecipeSummaryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecipeSummaryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  RecipeSummaryResponse call({
    String id,
    String ownerId,
    String ownerHandle,
    MediaRef? ownerAvatar,
    String name,
    String slug,
    String? description,
    RecipeVisibility visibility,
    String defaultBranchId,
    MediaRef? coverPhoto,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRecipeSummaryResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRecipeSummaryResponse.copyWith.fieldName(...)`
class _$RecipeSummaryResponseCWProxyImpl
    implements _$RecipeSummaryResponseCWProxy {
  const _$RecipeSummaryResponseCWProxyImpl(this._value);

  final RecipeSummaryResponse _value;

  @override
  RecipeSummaryResponse id(String id) => this(id: id);

  @override
  RecipeSummaryResponse ownerId(String ownerId) => this(ownerId: ownerId);

  @override
  RecipeSummaryResponse ownerHandle(String ownerHandle) =>
      this(ownerHandle: ownerHandle);

  @override
  RecipeSummaryResponse ownerAvatar(MediaRef? ownerAvatar) =>
      this(ownerAvatar: ownerAvatar);

  @override
  RecipeSummaryResponse name(String name) => this(name: name);

  @override
  RecipeSummaryResponse slug(String slug) => this(slug: slug);

  @override
  RecipeSummaryResponse description(String? description) =>
      this(description: description);

  @override
  RecipeSummaryResponse visibility(RecipeVisibility visibility) =>
      this(visibility: visibility);

  @override
  RecipeSummaryResponse defaultBranchId(String defaultBranchId) =>
      this(defaultBranchId: defaultBranchId);

  @override
  RecipeSummaryResponse coverPhoto(MediaRef? coverPhoto) =>
      this(coverPhoto: coverPhoto);

  @override
  RecipeSummaryResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecipeSummaryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecipeSummaryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  RecipeSummaryResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? ownerId = const $CopyWithPlaceholder(),
    Object? ownerHandle = const $CopyWithPlaceholder(),
    Object? ownerAvatar = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? slug = const $CopyWithPlaceholder(),
    Object? description = const $CopyWithPlaceholder(),
    Object? visibility = const $CopyWithPlaceholder(),
    Object? defaultBranchId = const $CopyWithPlaceholder(),
    Object? coverPhoto = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return RecipeSummaryResponse(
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

extension $RecipeSummaryResponseCopyWith on RecipeSummaryResponse {
  /// Returns a callable class that can be used as follows: `instanceOfRecipeSummaryResponse.copyWith(...)` or like so:`instanceOfRecipeSummaryResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RecipeSummaryResponseCWProxy get copyWith =>
      _$RecipeSummaryResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecipeSummaryResponse _$RecipeSummaryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RecipeSummaryResponse', json, ($checkedConvert) {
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
      'createdAt',
    ],
  );
  final val = RecipeSummaryResponse(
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
    coverPhoto: $checkedConvert(
      'coverPhoto',
      (v) => v == null ? null : MediaRef.fromJson(v as Map<String, dynamic>),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$RecipeSummaryResponseToJson(
  RecipeSummaryResponse instance,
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
  'coverPhoto': ?instance.coverPhoto?.toJson(),
  'createdAt': instance.createdAt.toIso8601String(),
};

const _$RecipeVisibilityEnumMap = {
  RecipeVisibility.PUBLIC: 'PUBLIC',
  RecipeVisibility.PRIVATE: 'PRIVATE',
};
