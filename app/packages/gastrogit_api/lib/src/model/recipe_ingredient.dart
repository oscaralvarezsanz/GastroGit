//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/quantity.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'recipe_ingredient.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RecipeIngredient {
  /// Returns a new [RecipeIngredient] instance.
  RecipeIngredient({
    this.slug,

    required this.name,

    required this.quantity,

    this.preparation,

    this.optional = false,

    this.anchor = false,
  });

  @JsonKey(name: r'slug', required: false, includeIfNull: false)
  final String? slug;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'quantity', required: true, includeIfNull: false)
  final Quantity quantity;

  @JsonKey(name: r'preparation', required: false, includeIfNull: false)
  final String? preparation;

  @JsonKey(
    defaultValue: false,
    name: r'optional',
    required: false,
    includeIfNull: false,
  )
  final bool? optional;

  @JsonKey(
    defaultValue: false,
    name: r'anchor',
    required: false,
    includeIfNull: false,
  )
  final bool? anchor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeIngredient &&
          other.slug == slug &&
          other.name == name &&
          other.quantity == quantity &&
          other.preparation == preparation &&
          other.optional == optional &&
          other.anchor == anchor;

  @override
  int get hashCode =>
      slug.hashCode +
      name.hashCode +
      quantity.hashCode +
      (preparation == null ? 0 : preparation.hashCode) +
      optional.hashCode +
      anchor.hashCode;

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) =>
      _$RecipeIngredientFromJson(json);

  Map<String, dynamic> toJson() => _$RecipeIngredientToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
