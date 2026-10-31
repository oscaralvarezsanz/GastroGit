// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commit_detail_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CommitDetailResponseCWProxy {
  CommitDetailResponse id(String id);

  CommitDetailResponse recipeId(String recipeId);

  CommitDetailResponse authorId(String authorId);

  CommitDetailResponse parentId(String? parentId);

  CommitDetailResponse mergeParentId(String? mergeParentId);

  CommitDetailResponse commitHash(String commitHash);

  CommitDetailResponse message(String message);

  CommitDetailResponse snapshot(RecipeSnapshot snapshot);

  CommitDetailResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CommitDetailResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CommitDetailResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CommitDetailResponse call({
    String id,
    String recipeId,
    String authorId,
    String? parentId,
    String? mergeParentId,
    String commitHash,
    String message,
    RecipeSnapshot snapshot,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCommitDetailResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCommitDetailResponse.copyWith.fieldName(...)`
class _$CommitDetailResponseCWProxyImpl
    implements _$CommitDetailResponseCWProxy {
  const _$CommitDetailResponseCWProxyImpl(this._value);

  final CommitDetailResponse _value;

  @override
  CommitDetailResponse id(String id) => this(id: id);

  @override
  CommitDetailResponse recipeId(String recipeId) => this(recipeId: recipeId);

  @override
  CommitDetailResponse authorId(String authorId) => this(authorId: authorId);

  @override
  CommitDetailResponse parentId(String? parentId) => this(parentId: parentId);

  @override
  CommitDetailResponse mergeParentId(String? mergeParentId) =>
      this(mergeParentId: mergeParentId);

  @override
  CommitDetailResponse commitHash(String commitHash) =>
      this(commitHash: commitHash);

  @override
  CommitDetailResponse message(String message) => this(message: message);

  @override
  CommitDetailResponse snapshot(RecipeSnapshot snapshot) =>
      this(snapshot: snapshot);

  @override
  CommitDetailResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CommitDetailResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CommitDetailResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  CommitDetailResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? recipeId = const $CopyWithPlaceholder(),
    Object? authorId = const $CopyWithPlaceholder(),
    Object? parentId = const $CopyWithPlaceholder(),
    Object? mergeParentId = const $CopyWithPlaceholder(),
    Object? commitHash = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? snapshot = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return CommitDetailResponse(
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
      snapshot: snapshot == const $CopyWithPlaceholder()
          ? _value.snapshot
          // ignore: cast_nullable_to_non_nullable
          : snapshot as RecipeSnapshot,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $CommitDetailResponseCopyWith on CommitDetailResponse {
  /// Returns a callable class that can be used as follows: `instanceOfCommitDetailResponse.copyWith(...)` or like so:`instanceOfCommitDetailResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CommitDetailResponseCWProxy get copyWith =>
      _$CommitDetailResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommitDetailResponse _$CommitDetailResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CommitDetailResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'recipeId',
      'authorId',
      'commitHash',
      'message',
      'snapshot',
      'createdAt',
    ],
  );
  final val = CommitDetailResponse(
    id: $checkedConvert('id', (v) => v as String),
    recipeId: $checkedConvert('recipeId', (v) => v as String),
    authorId: $checkedConvert('authorId', (v) => v as String),
    parentId: $checkedConvert('parentId', (v) => v as String?),
    mergeParentId: $checkedConvert('mergeParentId', (v) => v as String?),
    commitHash: $checkedConvert('commitHash', (v) => v as String),
    message: $checkedConvert('message', (v) => v as String),
    snapshot: $checkedConvert(
      'snapshot',
      (v) => RecipeSnapshot.fromJson(v as Map<String, dynamic>),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$CommitDetailResponseToJson(
  CommitDetailResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'recipeId': instance.recipeId,
  'authorId': instance.authorId,
  'parentId': ?instance.parentId,
  'mergeParentId': ?instance.mergeParentId,
  'commitHash': instance.commitHash,
  'message': instance.message,
  'snapshot': instance.snapshot.toJson(),
  'createdAt': instance.createdAt.toIso8601String(),
};
