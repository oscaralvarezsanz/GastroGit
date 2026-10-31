// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_ingredient.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RecipeIngredientCWProxy {
  RecipeIngredient slug(String? slug);

  RecipeIngredient name(String name);

  RecipeIngredient quantity(Quantity quantity);

  RecipeIngredient preparation(String? preparation);

  RecipeIngredient optional(bool? optional);

  RecipeIngredient anchor(bool? anchor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecipeIngredient(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecipeIngredient(...).copyWith(id: 12, name: "My name")
  /// ````
  RecipeIngredient call({
    String? slug,
    String name,
    Quantity quantity,
    String? preparation,
    bool? optional,
    bool? anchor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRecipeIngredient.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRecipeIngredient.copyWith.fieldName(...)`
class _$RecipeIngredientCWProxyImpl implements _$RecipeIngredientCWProxy {
  const _$RecipeIngredientCWProxyImpl(this._value);

  final RecipeIngredient _value;

  @override
  RecipeIngredient slug(String? slug) => this(slug: slug);

  @override
  RecipeIngredient name(String name) => this(name: name);

  @override
  RecipeIngredient quantity(Quantity quantity) => this(quantity: quantity);

  @override
  RecipeIngredient preparation(String? preparation) =>
      this(preparation: preparation);

  @override
  RecipeIngredient optional(bool? optional) => this(optional: optional);

  @override
  RecipeIngredient anchor(bool? anchor) => this(anchor: anchor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RecipeIngredient(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RecipeIngredient(...).copyWith(id: 12, name: "My name")
  /// ````
  RecipeIngredient call({
    Object? slug = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? quantity = const $CopyWithPlaceholder(),
    Object? preparation = const $CopyWithPlaceholder(),
    Object? optional = const $CopyWithPlaceholder(),
    Object? anchor = const $CopyWithPlaceholder(),
  }) {
    return RecipeIngredient(
      slug: slug == const $CopyWithPlaceholder()
          ? _value.slug
          // ignore: cast_nullable_to_non_nullable
          : slug as String?,
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      quantity: quantity == const $CopyWithPlaceholder()
          ? _value.quantity
          // ignore: cast_nullable_to_non_nullable
          : quantity as Quantity,
      preparation: preparation == const $CopyWithPlaceholder()
          ? _value.preparation
          // ignore: cast_nullable_to_non_nullable
          : preparation as String?,
      optional: optional == const $CopyWithPlaceholder()
          ? _value.optional
          // ignore: cast_nullable_to_non_nullable
          : optional as bool?,
      anchor: anchor == const $CopyWithPlaceholder()
          ? _value.anchor
          // ignore: cast_nullable_to_non_nullable
          : anchor as bool?,
    );
  }
}

extension $RecipeIngredientCopyWith on RecipeIngredient {
  /// Returns a callable class that can be used as follows: `instanceOfRecipeIngredient.copyWith(...)` or like so:`instanceOfRecipeIngredient.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RecipeIngredientCWProxy get copyWith => _$RecipeIngredientCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecipeIngredient _$RecipeIngredientFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RecipeIngredient', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'quantity']);
      final val = RecipeIngredient(
        slug: $checkedConvert('slug', (v) => v as String?),
        name: $checkedConvert('name', (v) => v as String),
        quantity: $checkedConvert(
          'quantity',
          (v) => Quantity.fromJson(v as Map<String, dynamic>),
        ),
        preparation: $checkedConvert('preparation', (v) => v as String?),
        optional: $checkedConvert('optional', (v) => v as bool? ?? false),
        anchor: $checkedConvert('anchor', (v) => v as bool? ?? false),
      );
      return val;
    });

Map<String, dynamic> _$RecipeIngredientToJson(RecipeIngredient instance) =>
    <String, dynamic>{
      'slug': ?instance.slug,
      'name': instance.name,
      'quantity': instance.quantity.toJson(),
      'preparation': ?instance.preparation,
      'optional': ?instance.optional,
      'anchor': ?instance.anchor,
    };
