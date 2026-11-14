// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exported_commit.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExportedCommitCWProxy {
  ExportedCommit id(String id);

  ExportedCommit commitHash(String commitHash);

  ExportedCommit parentId(String? parentId);

  ExportedCommit mergeParentId(String? mergeParentId);

  ExportedCommit message(String message);

  ExportedCommit snapshotJson(String snapshotJson);

  ExportedCommit createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExportedCommit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExportedCommit(...).copyWith(id: 12, name: "My name")
  /// ````
  ExportedCommit call({
    String id,
    String commitHash,
    String? parentId,
    String? mergeParentId,
    String message,
    String snapshotJson,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExportedCommit.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExportedCommit.copyWith.fieldName(...)`
class _$ExportedCommitCWProxyImpl implements _$ExportedCommitCWProxy {
  const _$ExportedCommitCWProxyImpl(this._value);

  final ExportedCommit _value;

  @override
  ExportedCommit id(String id) => this(id: id);

  @override
  ExportedCommit commitHash(String commitHash) => this(commitHash: commitHash);

  @override
  ExportedCommit parentId(String? parentId) => this(parentId: parentId);

  @override
  ExportedCommit mergeParentId(String? mergeParentId) =>
      this(mergeParentId: mergeParentId);

  @override
  ExportedCommit message(String message) => this(message: message);

  @override
  ExportedCommit snapshotJson(String snapshotJson) =>
      this(snapshotJson: snapshotJson);

  @override
  ExportedCommit createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExportedCommit(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExportedCommit(...).copyWith(id: 12, name: "My name")
  /// ````
  ExportedCommit call({
    Object? id = const $CopyWithPlaceholder(),
    Object? commitHash = const $CopyWithPlaceholder(),
    Object? parentId = const $CopyWithPlaceholder(),
    Object? mergeParentId = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? snapshotJson = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return ExportedCommit(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      commitHash: commitHash == const $CopyWithPlaceholder()
          ? _value.commitHash
          // ignore: cast_nullable_to_non_nullable
          : commitHash as String,
      parentId: parentId == const $CopyWithPlaceholder()
          ? _value.parentId
          // ignore: cast_nullable_to_non_nullable
          : parentId as String?,
      mergeParentId: mergeParentId == const $CopyWithPlaceholder()
          ? _value.mergeParentId
          // ignore: cast_nullable_to_non_nullable
          : mergeParentId as String?,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String,
      snapshotJson: snapshotJson == const $CopyWithPlaceholder()
          ? _value.snapshotJson
          // ignore: cast_nullable_to_non_nullable
          : snapshotJson as String,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $ExportedCommitCopyWith on ExportedCommit {
  /// Returns a callable class that can be used as follows: `instanceOfExportedCommit.copyWith(...)` or like so:`instanceOfExportedCommit.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExportedCommitCWProxy get copyWith => _$ExportedCommitCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportedCommit _$ExportedCommitFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ExportedCommit', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'commitHash',
          'message',
          'snapshotJson',
          'createdAt',
        ],
      );
      final val = ExportedCommit(
        id: $checkedConvert('id', (v) => v as String),
        commitHash: $checkedConvert('commitHash', (v) => v as String),
        parentId: $checkedConvert('parentId', (v) => v as String?),
        mergeParentId: $checkedConvert('mergeParentId', (v) => v as String?),
        message: $checkedConvert('message', (v) => v as String),
        snapshotJson: $checkedConvert('snapshotJson', (v) => v as String),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ExportedCommitToJson(ExportedCommit instance) =>
    <String, dynamic>{
      'id': instance.id,
      'commitHash': instance.commitHash,
      'parentId': ?instance.parentId,
      'mergeParentId': ?instance.mergeParentId,
      'message': instance.message,
      'snapshotJson': instance.snapshotJson,
      'createdAt': instance.createdAt.toIso8601String(),
    };
