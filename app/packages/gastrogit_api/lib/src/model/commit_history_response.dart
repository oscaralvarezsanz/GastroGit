//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/branch_response.dart';
import 'package:gastrogit_api/src/model/commit_summary_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'commit_history_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CommitHistoryResponse {
  /// Returns a new [CommitHistoryResponse] instance.
  CommitHistoryResponse({
    required this.commits,

    required this.branches,

    this.nextCursor,

    required this.hasMore,
  });

  @JsonKey(name: r'commits', required: true, includeIfNull: false)
  final List<CommitSummaryResponse> commits;

  @JsonKey(name: r'branches', required: true, includeIfNull: false)
  final List<BranchResponse> branches;

  @JsonKey(name: r'nextCursor', required: false, includeIfNull: false)
  final String? nextCursor;

  @JsonKey(name: r'hasMore', required: true, includeIfNull: false)
  final bool hasMore;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommitHistoryResponse &&
          other.commits == commits &&
          other.branches == branches &&
          other.nextCursor == nextCursor &&
          other.hasMore == hasMore;

  @override
  int get hashCode =>
      commits.hashCode +
      branches.hashCode +
      (nextCursor == null ? 0 : nextCursor.hashCode) +
      hasMore.hashCode;

  factory CommitHistoryResponse.fromJson(Map<String, dynamic> json) =>
      _$CommitHistoryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CommitHistoryResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
