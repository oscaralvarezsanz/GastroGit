// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commit_history_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CommitHistoryResponseCWProxy {
  CommitHistoryResponse commits(List<CommitSummaryResponse> commits);

  CommitHistoryResponse branches(List<BranchResponse> branches);

  CommitHistoryResponse nextCursor(String? nextCursor);

  CommitHistoryResponse hasMore(bool hasMore);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CommitHistoryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CommitHistoryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CommitHistoryResponse call({
    List<CommitSummaryResponse> commits,
    List<BranchResponse> branches,
    String? nextCursor,
    bool hasMore,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCommitHistoryResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCommitHistoryResponse.copyWith.fieldName(...)`
class _$CommitHistoryResponseCWProxyImpl
    implements _$CommitHistoryResponseCWProxy {
  const _$CommitHistoryResponseCWProxyImpl(this._value);

  final CommitHistoryResponse _value;

  @override
  CommitHistoryResponse commits(List<CommitSummaryResponse> commits) =>
      this(commits: commits);

  @override
  CommitHistoryResponse branches(List<BranchResponse> branches) =>
      this(branches: branches);

  @override
  CommitHistoryResponse nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  CommitHistoryResponse hasMore(bool hasMore) => this(hasMore: hasMore);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CommitHistoryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CommitHistoryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CommitHistoryResponse call({
    Object? commits = const $CopyWithPlaceholder(),
    Object? branches = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
    Object? hasMore = const $CopyWithPlaceholder(),
  }) {
    return CommitHistoryResponse(
      commits: commits == const $CopyWithPlaceholder()
          ? _value.commits
          // ignore: cast_nullable_to_non_nullable
          : commits as List<CommitSummaryResponse>,
      branches: branches == const $CopyWithPlaceholder()
          ? _value.branches
          // ignore: cast_nullable_to_non_nullable
          : branches as List<BranchResponse>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
      hasMore: hasMore == const $CopyWithPlaceholder()
          ? _value.hasMore
          // ignore: cast_nullable_to_non_nullable
          : hasMore as bool,
    );
  }
}

extension $CommitHistoryResponseCopyWith on CommitHistoryResponse {
  /// Returns a callable class that can be used as follows: `instanceOfCommitHistoryResponse.copyWith(...)` or like so:`instanceOfCommitHistoryResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CommitHistoryResponseCWProxy get copyWith =>
      _$CommitHistoryResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommitHistoryResponse _$CommitHistoryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CommitHistoryResponse', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['commits', 'branches', 'hasMore']);
  final val = CommitHistoryResponse(
    commits: $checkedConvert(
      'commits',
      (v) => (v as List<dynamic>)
          .map((e) => CommitSummaryResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    branches: $checkedConvert(
      'branches',
      (v) => (v as List<dynamic>)
          .map((e) => BranchResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
    hasMore: $checkedConvert('hasMore', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$CommitHistoryResponseToJson(
  CommitHistoryResponse instance,
) => <String, dynamic>{
  'commits': instance.commits.map((e) => e.toJson()).toList(),
  'branches': instance.branches.map((e) => e.toJson()).toList(),
  'nextCursor': ?instance.nextCursor,
  'hasMore': instance.hasMore,
};
