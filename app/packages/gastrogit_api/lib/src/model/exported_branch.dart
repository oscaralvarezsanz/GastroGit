//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'exported_branch.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExportedBranch {
  /// Returns a new [ExportedBranch] instance.
  ExportedBranch({
    required this.name,

    required this.headCommitId,

    required this.createdAt,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'headCommitId', required: true, includeIfNull: false)
  final String headCommitId;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExportedBranch &&
          other.name == name &&
          other.headCommitId == headCommitId &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      name.hashCode + headCommitId.hashCode + createdAt.hashCode;

  factory ExportedBranch.fromJson(Map<String, dynamic> json) =>
      _$ExportedBranchFromJson(json);

  Map<String, dynamic> toJson() => _$ExportedBranchToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
