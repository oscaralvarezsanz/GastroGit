//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/recipe_snapshot.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_commit_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateCommitRequest {
  /// Returns a new [CreateCommitRequest] instance.
  CreateCommitRequest({
    this.branchName,

    required this.expectedHeadCommitId,

    required this.message,

    required this.snapshot,
  });

  /// Target branch name (required if not passed in request URL path)
  @JsonKey(name: r'branchName', required: false, includeIfNull: false)
  final String? branchName;

  /// Current head commit ID of the branch for CAS / fast-forward check
  @JsonKey(name: r'expectedHeadCommitId', required: true, includeIfNull: false)
  final String expectedHeadCommitId;

  @JsonKey(name: r'message', required: true, includeIfNull: false)
  final String message;

  @JsonKey(name: r'snapshot', required: true, includeIfNull: false)
  final RecipeSnapshot snapshot;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateCommitRequest &&
          other.branchName == branchName &&
          other.expectedHeadCommitId == expectedHeadCommitId &&
          other.message == message &&
          other.snapshot == snapshot;

  @override
  int get hashCode =>
      branchName.hashCode +
      expectedHeadCommitId.hashCode +
      message.hashCode +
      snapshot.hashCode;

  factory CreateCommitRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateCommitRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateCommitRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
