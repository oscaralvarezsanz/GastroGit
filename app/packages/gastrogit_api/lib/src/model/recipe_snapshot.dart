//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/recipe_ingredient.dart';
import 'package:gastrogit_api/src/model/cooking_metadata.dart';
import 'package:gastrogit_api/src/model/cooking_step.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'recipe_snapshot.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RecipeSnapshot {
  /// Returns a new [RecipeSnapshot] instance.
  RecipeSnapshot({
    required this.ingredients,

    required this.steps,

    required this.metadata,
  });

  @JsonKey(name: r'ingredients', required: true, includeIfNull: false)
  final List<RecipeIngredient> ingredients;

  @JsonKey(name: r'steps', required: true, includeIfNull: false)
  final List<CookingStep> steps;

  @JsonKey(name: r'metadata', required: true, includeIfNull: false)
  final CookingMetadata metadata;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeSnapshot &&
          other.ingredients == ingredients &&
          other.steps == steps &&
          other.metadata == metadata;

  @override
  int get hashCode => ingredients.hashCode + steps.hashCode + metadata.hashCode;

  factory RecipeSnapshot.fromJson(Map<String, dynamic> json) =>
      _$RecipeSnapshotFromJson(json);

  Map<String, dynamic> toJson() => _$RecipeSnapshotToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
