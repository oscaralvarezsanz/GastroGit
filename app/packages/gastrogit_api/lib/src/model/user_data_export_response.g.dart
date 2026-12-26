// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_data_export_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UserDataExportResponseCWProxy {
  UserDataExportResponse exportedAt(DateTime exportedAt);

  UserDataExportResponse user(UserProfileResponse user);

  UserDataExportResponse blockedHandles(List<String> blockedHandles);

  UserDataExportResponse recipes(List<ExportedRecipe> recipes);

  UserDataExportResponse media(List<ExportedMediaAsset>? media);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UserDataExportResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UserDataExportResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  UserDataExportResponse call({
    DateTime exportedAt,
    UserProfileResponse user,
    List<String> blockedHandles,
    List<ExportedRecipe> recipes,
    List<ExportedMediaAsset>? media,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUserDataExportResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUserDataExportResponse.copyWith.fieldName(...)`
class _$UserDataExportResponseCWProxyImpl
    implements _$UserDataExportResponseCWProxy {
  const _$UserDataExportResponseCWProxyImpl(this._value);

  final UserDataExportResponse _value;

  @override
  UserDataExportResponse exportedAt(DateTime exportedAt) =>
      this(exportedAt: exportedAt);

  @override
  UserDataExportResponse user(UserProfileResponse user) => this(user: user);

  @override
  UserDataExportResponse blockedHandles(List<String> blockedHandles) =>
      this(blockedHandles: blockedHandles);

  @override
  UserDataExportResponse recipes(List<ExportedRecipe> recipes) =>
      this(recipes: recipes);

  @override
  UserDataExportResponse media(List<ExportedMediaAsset>? media) =>
      this(media: media);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UserDataExportResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UserDataExportResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  UserDataExportResponse call({
    Object? exportedAt = const $CopyWithPlaceholder(),
    Object? user = const $CopyWithPlaceholder(),
    Object? blockedHandles = const $CopyWithPlaceholder(),
    Object? recipes = const $CopyWithPlaceholder(),
    Object? media = const $CopyWithPlaceholder(),
  }) {
    return UserDataExportResponse(
      exportedAt: exportedAt == const $CopyWithPlaceholder()
          ? _value.exportedAt
          // ignore: cast_nullable_to_non_nullable
          : exportedAt as DateTime,
      user: user == const $CopyWithPlaceholder()
          ? _value.user
          // ignore: cast_nullable_to_non_nullable
          : user as UserProfileResponse,
      blockedHandles: blockedHandles == const $CopyWithPlaceholder()
          ? _value.blockedHandles
          // ignore: cast_nullable_to_non_nullable
          : blockedHandles as List<String>,
      recipes: recipes == const $CopyWithPlaceholder()
          ? _value.recipes
          // ignore: cast_nullable_to_non_nullable
          : recipes as List<ExportedRecipe>,
      media: media == const $CopyWithPlaceholder()
          ? _value.media
          // ignore: cast_nullable_to_non_nullable
          : media as List<ExportedMediaAsset>?,
    );
  }
}

extension $UserDataExportResponseCopyWith on UserDataExportResponse {
  /// Returns a callable class that can be used as follows: `instanceOfUserDataExportResponse.copyWith(...)` or like so:`instanceOfUserDataExportResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UserDataExportResponseCWProxy get copyWith =>
      _$UserDataExportResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserDataExportResponse _$UserDataExportResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('UserDataExportResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['exportedAt', 'user', 'blockedHandles', 'recipes'],
  );
  final val = UserDataExportResponse(
    exportedAt: $checkedConvert(
      'exportedAt',
      (v) => DateTime.parse(v as String),
    ),
    user: $checkedConvert(
      'user',
      (v) => UserProfileResponse.fromJson(v as Map<String, dynamic>),
    ),
    blockedHandles: $checkedConvert(
      'blockedHandles',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    recipes: $checkedConvert(
      'recipes',
      (v) => (v as List<dynamic>)
          .map((e) => ExportedRecipe.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    media: $checkedConvert(
      'media',
      (v) => (v as List<dynamic>?)
          ?.map((e) => ExportedMediaAsset.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$UserDataExportResponseToJson(
  UserDataExportResponse instance,
) => <String, dynamic>{
  'exportedAt': instance.exportedAt.toIso8601String(),
  'user': instance.user.toJson(),
  'blockedHandles': instance.blockedHandles,
  'recipes': instance.recipes.map((e) => e.toJson()).toList(),
  'media': ?instance.media?.map((e) => e.toJson()).toList(),
};
