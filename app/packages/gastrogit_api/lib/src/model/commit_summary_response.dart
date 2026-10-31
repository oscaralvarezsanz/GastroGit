//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'commit_summary_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CommitSummaryResponse {
  /// Returns a new [CommitSummaryResponse] instance.
  CommitSummaryResponse({
    required this.id,

    required this.recipeId,

    required this.authorId,

    this.parentId,

    this.mergeParentId,

    required this.commitHash,

    required this.message,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'recipeId', required: true, includeIfNull: false)
  final String recipeId;

  @JsonKey(name: r'authorId', required: true, includeIfNull: false)
  final String authorId;

  @JsonKey(name: r'parentId', required: false, includeIfNull: false)
  final String? parentId;

  @JsonKey(name: r'mergeParentId', required: false, includeIfNull: false)
  final String? mergeParentId;

  @JsonKey(name: r'commitHash', required: true, includeIfNull: false)
  final String commitHash;

  @JsonKey(name: r'message', required: true, includeIfNull: false)
  final String message;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommitSummaryResponse &&
          other.id == id &&
          other.recipeId == recipeId &&
          other.authorId == authorId &&
          other.parentId == parentId &&
          other.mergeParentId == mergeParentId &&
          other.commitHash == commitHash &&
          other.message == message &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      recipeId.hashCode +
      authorId.hashCode +
      (parentId == null ? 0 : parentId.hashCode) +
      (mergeParentId == null ? 0 : mergeParentId.hashCode) +
      commitHash.hashCode +
      message.hashCode +
      createdAt.hashCode;

  factory CommitSummaryResponse.fromJson(Map<String, dynamic> json) =>
      _$CommitSummaryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CommitSummaryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
