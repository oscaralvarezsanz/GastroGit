//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/media_ref.dart';
import 'package:gastrogit_api/src/model/recipe_visibility.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'recipe_summary_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class RecipeSummaryResponse {
  /// Returns a new [RecipeSummaryResponse] instance.
  RecipeSummaryResponse({
    required this.id,

    required this.ownerId,

    required this.ownerHandle,

    this.ownerAvatar,

    required this.name,

    required this.slug,

    this.description,

    required this.visibility,

    required this.defaultBranchId,

    this.coverPhoto,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'ownerId', required: true, includeIfNull: false)
  final String ownerId;

  @JsonKey(name: r'ownerHandle', required: true, includeIfNull: false)
  final String ownerHandle;

  @JsonKey(name: r'ownerAvatar', required: false, includeIfNull: false)
  final MediaRef? ownerAvatar;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @JsonKey(name: r'description', required: false, includeIfNull: false)
  final String? description;

  @JsonKey(name: r'visibility', required: true, includeIfNull: false)
  final RecipeVisibility visibility;

  @JsonKey(name: r'defaultBranchId', required: true, includeIfNull: false)
  final String defaultBranchId;

  @JsonKey(name: r'coverPhoto', required: false, includeIfNull: false)
  final MediaRef? coverPhoto;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeSummaryResponse &&
          other.id == id &&
          other.ownerId == ownerId &&
          other.ownerHandle == ownerHandle &&
          other.ownerAvatar == ownerAvatar &&
          other.name == name &&
          other.slug == slug &&
          other.description == description &&
          other.visibility == visibility &&
          other.defaultBranchId == defaultBranchId &&
          other.coverPhoto == coverPhoto &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      ownerId.hashCode +
      ownerHandle.hashCode +
      ownerAvatar.hashCode +
      name.hashCode +
      slug.hashCode +
      (description == null ? 0 : description.hashCode) +
      visibility.hashCode +
      defaultBranchId.hashCode +
      coverPhoto.hashCode +
      createdAt.hashCode;

  factory RecipeSummaryResponse.fromJson(Map<String, dynamic> json) =>
      _$RecipeSummaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RecipeSummaryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
