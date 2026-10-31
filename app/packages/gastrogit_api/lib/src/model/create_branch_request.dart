//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'create_branch_request.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CreateBranchRequest {
  /// Returns a new [CreateBranchRequest] instance.
  CreateBranchRequest({required this.name, required this.sourceCommitId});

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'sourceCommitId', required: true, includeIfNull: false)
  final String sourceCommitId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreateBranchRequest &&
          other.name == name &&
          other.sourceCommitId == sourceCommitId;

  @override
  int get hashCode => name.hashCode + sourceCommitId.hashCode;

  factory CreateBranchRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateBranchRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateBranchRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
