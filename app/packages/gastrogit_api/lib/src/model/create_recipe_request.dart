//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/recipe_visibility.dart';
import 'package:gastrogit_api/src/model/recipe_snapshot.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_recipe_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateRecipeRequest {
  /// Returns a new [CreateRecipeRequest] instance.
  CreateRecipeRequest({
    required this.name,

    this.description,

    required this.visibility,

    this.initialCommitMessage = 'Initial recipe',

    required this.initialSnapshot,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'description', required: false, includeIfNull: false)
  final String? description;

  @JsonKey(name: r'visibility', required: true, includeIfNull: false)
  final RecipeVisibility visibility;

  @JsonKey(
    defaultValue: 'Initial recipe',
    name: r'initialCommitMessage',
    required: false,
    includeIfNull: false,
  )
  final String? initialCommitMessage;

  @JsonKey(name: r'initialSnapshot', required: true, includeIfNull: false)
  final RecipeSnapshot initialSnapshot;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateRecipeRequest &&
          other.name == name &&
          other.description == description &&
          other.visibility == visibility &&
          other.initialCommitMessage == initialCommitMessage &&
          other.initialSnapshot == initialSnapshot;

  @override
  int get hashCode =>
      name.hashCode +
      (description == null ? 0 : description.hashCode) +
      visibility.hashCode +
      initialCommitMessage.hashCode +
      initialSnapshot.hashCode;

  factory CreateRecipeRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateRecipeRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateRecipeRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
