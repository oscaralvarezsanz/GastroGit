// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_snapshot.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RecipeSnapshotCWProxy {
  RecipeSnapshot ingredients(List<RecipeIngredient> ingredients);

  RecipeSnapshot steps(List<CookingStep> steps);

  RecipeSnapshot metadata(CookingMetadata metadata);

  RecipeSnapshot coverPhoto(MediaRef? coverPhoto);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecipeSnapshot(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecipeSnapshot(...).copyWith(id: 12, name: "My name")
  /// ````
  RecipeSnapshot call({
    List<RecipeIngredient> ingredients,
    List<CookingStep> steps,
    CookingMetadata metadata,
    MediaRef? coverPhoto,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRecipeSnapshot.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRecipeSnapshot.copyWith.fieldName(...)`
class _$RecipeSnapshotCWProxyImpl implements _$RecipeSnapshotCWProxy {
  const _$RecipeSnapshotCWProxyImpl(this._value);

  final RecipeSnapshot _value;

  @override
  RecipeSnapshot ingredients(List<RecipeIngredient> ingredients) =>
      this(ingredients: ingredients);

  @override
  RecipeSnapshot steps(List<CookingStep> steps) => this(steps: steps);

  @override
  RecipeSnapshot metadata(CookingMetadata metadata) => this(metadata: metadata);

  @override
  RecipeSnapshot coverPhoto(MediaRef? coverPhoto) =>
      this(coverPhoto: coverPhoto);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecipeSnapshot(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecipeSnapshot(...).copyWith(id: 12, name: "My name")
  /// ````
  RecipeSnapshot call({
    Object? ingredients = const $CopyWithPlaceholder(),
    Object? steps = const $CopyWithPlaceholder(),
    Object? metadata = const $CopyWithPlaceholder(),
    Object? coverPhoto = const $CopyWithPlaceholder(),
  }) {
    return RecipeSnapshot(
      ingredients: ingredients == const $CopyWithPlaceholder()
          ? _value.ingredients
          // ignore: cast_nullable_to_non_nullable
          : ingredients as List<RecipeIngredient>,
      steps: steps == const $CopyWithPlaceholder()
          ? _value.steps
          // ignore: cast_nullable_to_non_nullable
          : steps as List<CookingStep>,
      metadata: metadata == const $CopyWithPlaceholder()
          ? _value.metadata
          // ignore: cast_nullable_to_non_nullable
          : metadata as CookingMetadata,
      coverPhoto: coverPhoto == const $CopyWithPlaceholder()
          ? _value.coverPhoto
          // ignore: cast_nullable_to_non_nullable
          : coverPhoto as MediaRef?,
    );
  }
}

extension $RecipeSnapshotCopyWith on RecipeSnapshot {
  /// Returns a callable class that can be used as follows: `instanceOfRecipeSnapshot.copyWith(...)` or like so:`instanceOfRecipeSnapshot.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RecipeSnapshotCWProxy get copyWith => _$RecipeSnapshotCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecipeSnapshot _$RecipeSnapshotFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RecipeSnapshot', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['ingredients', 'steps', 'metadata'],
      );
      final val = RecipeSnapshot(
        ingredients: $checkedConvert(
          'ingredients',
          (v) => (v as List<dynamic>)
              .map((e) => RecipeIngredient.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        steps: $checkedConvert(
          'steps',
          (v) => (v as List<dynamic>)
              .map((e) => CookingStep.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        metadata: $checkedConvert(
          'metadata',
          (v) => CookingMetadata.fromJson(v as Map<String, dynamic>),
        ),
        coverPhoto: $checkedConvert(
          'coverPhoto',
          (v) =>
              v == null ? null : MediaRef.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RecipeSnapshotToJson(RecipeSnapshot instance) =>
    <String, dynamic>{
      'ingredients': instance.ingredients.map((e) => e.toJson()).toList(),
      'steps': instance.steps.map((e) => e.toJson()).toList(),
      'metadata': instance.metadata.toJson(),
      'coverPhoto': ?instance.coverPhoto?.toJson(),
    };
