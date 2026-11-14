//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/exported_commit.dart';
import 'package:gastrogit_api/src/model/exported_branch.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'exported_recipe.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExportedRecipe {
  /// Returns a new [ExportedRecipe] instance.
  ExportedRecipe({
    required this.id,

    required this.name,

    required this.slug,

    this.description,

    required this.visibility,

    required this.createdAt,

    required this.branches,

    required this.commits,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'description', required: false, includeIfNull: false)
  final String? description;

  @JsonKey(name: r'visibility', required: true, includeIfNull: false)
  final String visibility;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @JsonKey(name: r'branches', required: true, includeIfNull: false)
  final List<ExportedBranch> branches;

  @JsonKey(name: r'commits', required: true, includeIfNull: false)
  final List<ExportedCommit> commits;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExportedRecipe &&
          other.id == id &&
          other.name == name &&
          other.slug == slug &&
          other.description == description &&
          other.visibility == visibility &&
          other.createdAt == createdAt &&
          other.branches == branches &&
          other.commits == commits;

  @override
  int get hashCode =>
      id.hashCode +
      name.hashCode +
      slug.hashCode +
      (description == null ? 0 : description.hashCode) +
      visibility.hashCode +
      createdAt.hashCode +
      branches.hashCode +
      commits.hashCode;

  factory ExportedRecipe.fromJson(Map<String, dynamic> json) =>
      _$ExportedRecipeFromJson(json);

  Map<String, dynamic> toJson() => _$ExportedRecipeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
