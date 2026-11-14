//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'exported_commit.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExportedCommit {
  /// Returns a new [ExportedCommit] instance.
  ExportedCommit({
    required this.id,

    required this.commitHash,

    this.parentId,

    this.mergeParentId,

    required this.message,

    required this.snapshotJson,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'commitHash', required: true, includeIfNull: false)
  final String commitHash;

  @JsonKey(name: r'parentId', required: false, includeIfNull: false)
  final String? parentId;

  @JsonKey(name: r'mergeParentId', required: false, includeIfNull: false)
  final String? mergeParentId;

  @JsonKey(name: r'message', required: true, includeIfNull: false)
  final String message;

  @JsonKey(name: r'snapshotJson', required: true, includeIfNull: false)
  final String snapshotJson;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExportedCommit &&
          other.id == id &&
          other.commitHash == commitHash &&
          other.parentId == parentId &&
          other.mergeParentId == mergeParentId &&
          other.message == message &&
          other.snapshotJson == snapshotJson &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      commitHash.hashCode +
      (parentId == null ? 0 : parentId.hashCode) +
      (mergeParentId == null ? 0 : mergeParentId.hashCode) +
      message.hashCode +
      snapshotJson.hashCode +
      createdAt.hashCode;

  factory ExportedCommit.fromJson(Map<String, dynamic> json) =>
      _$ExportedCommitFromJson(json);

  Map<String, dynamic> toJson() => _$ExportedCommitToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
