// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commit_summary_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CommitSummaryResponseCWProxy {
  CommitSummaryResponse id(String id);

  CommitSummaryResponse recipeId(String recipeId);

  CommitSummaryResponse authorId(String authorId);

  CommitSummaryResponse parentId(String? parentId);

  CommitSummaryResponse mergeParentId(String? mergeParentId);

  CommitSummaryResponse commitHash(String commitHash);

  CommitSummaryResponse message(String message);

  CommitSummaryResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CommitSummaryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CommitSummaryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CommitSummaryResponse call({
    String id,
    String recipeId,
    String authorId,
    String? parentId,
    String? mergeParentId,
    String commitHash,
    String message,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCommitSummaryResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCommitSummaryResponse.copyWith.fieldName(...)`
class _$CommitSummaryResponseCWProxyImpl
    implements _$CommitSummaryResponseCWProxy {
  const _$CommitSummaryResponseCWProxyImpl(this._value);

  final CommitSummaryResponse _value;

  @override
  CommitSummaryResponse id(String id) => this(id: id);

  @override
  CommitSummaryResponse recipeId(String recipeId) => this(recipeId: recipeId);

  @override
  CommitSummaryResponse authorId(String authorId) => this(authorId: authorId);

  @override
  CommitSummaryResponse parentId(String? parentId) => this(parentId: parentId);

  @override
  CommitSummaryResponse mergeParentId(String? mergeParentId) =>
      this(mergeParentId: mergeParentId);

  @override
  CommitSummaryResponse commitHash(String commitHash) =>
      this(commitHash: commitHash);

  @override
  CommitSummaryResponse message(String message) => this(message: message);

  @override
  CommitSummaryResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CommitSummaryResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CommitSummaryResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CommitSummaryResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? recipeId = const $CopyWithPlaceholder(),
    Object? authorId = const $CopyWithPlaceholder(),
    Object? parentId = const $CopyWithPlaceholder(),
    Object? mergeParentId = const $CopyWithPlaceholder(),
    Object? commitHash = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return CommitSummaryResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      recipeId: recipeId == const $CopyWithPlaceholder()
          ? _value.recipeId
          // ignore: cast_nullable_to_non_nullable
          : recipeId as String,
      authorId: authorId == const $CopyWithPlaceholder()
          ? _value.authorId
          // ignore: cast_nullable_to_non_nullable
          : authorId as String,
      parentId: parentId == const $CopyWithPlaceholder()
          ? _value.parentId
          // ignore: cast_nullable_to_non_nullable
          : parentId as String?,
      mergeParentId: mergeParentId == const $CopyWithPlaceholder()
          ? _value.mergeParentId
          // ignore: cast_nullable_to_non_nullable
          : mergeParentId as String?,
      commitHash: commitHash == const $CopyWithPlaceholder()
          ? _value.commitHash
          // ignore: cast_nullable_to_non_nullable
          : commitHash as String,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $CommitSummaryResponseCopyWith on CommitSummaryResponse {
  /// Returns a callable class that can be used as follows: `instanceOfCommitSummaryResponse.copyWith(...)` or like so:`instanceOfCommitSummaryResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CommitSummaryResponseCWProxy get copyWith =>
      _$CommitSummaryResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommitSummaryResponse _$CommitSummaryResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CommitSummaryResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'recipeId',
      'authorId',
      'commitHash',
      'message',
      'createdAt',
    ],
  );
  final val = CommitSummaryResponse(
    id: $checkedConvert('id', (v) => v as String),
    recipeId: $checkedConvert('recipeId', (v) => v as String),
    authorId: $checkedConvert('authorId', (v) => v as String),
    parentId: $checkedConvert('parentId', (v) => v as String?),
    mergeParentId: $checkedConvert('mergeParentId', (v) => v as String?),
    commitHash: $checkedConvert('commitHash', (v) => v as String),
    message: $checkedConvert('message', (v) => v as String),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$CommitSummaryResponseToJson(
  CommitSummaryResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'recipeId': instance.recipeId,
  'authorId': instance.authorId,
  'parentId': ?instance.parentId,
  'mergeParentId': ?instance.mergeParentId,
  'commitHash': instance.commitHash,
  'message': instance.message,
  'createdAt': instance.createdAt.toIso8601String(),
};
