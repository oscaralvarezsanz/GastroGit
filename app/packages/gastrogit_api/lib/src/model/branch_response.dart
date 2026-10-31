//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'branch_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BranchResponse {
  /// Returns a new [BranchResponse] instance.
  BranchResponse({
    required this.id,

    required this.recipeId,

    required this.name,

    required this.headCommitId,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'recipeId', required: true, includeIfNull: false)
  final String recipeId;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'headCommitId', required: true, includeIfNull: false)
  final String headCommitId;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BranchResponse &&
          other.id == id &&
          other.recipeId == recipeId &&
          other.name == name &&
          other.headCommitId == headCommitId &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      recipeId.hashCode +
      name.hashCode +
      headCommitId.hashCode +
      createdAt.hashCode;

  factory BranchResponse.fromJson(Map<String, dynamic> json) =>
      _$BranchResponseFromJson(json);

  Map<String, dynamic> toJson() => _$BranchResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
