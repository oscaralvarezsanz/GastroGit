// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exported_branch.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ExportedBranchCWProxy {
  ExportedBranch name(String name);

  ExportedBranch headCommitId(String headCommitId);

  ExportedBranch createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExportedBranch(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExportedBranch(...).copyWith(id: 12, name: "My name")
  /// ````
  ExportedBranch call({String name, String headCommitId, DateTime createdAt});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfExportedBranch.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfExportedBranch.copyWith.fieldName(...)`
class _$ExportedBranchCWProxyImpl implements _$ExportedBranchCWProxy {
  const _$ExportedBranchCWProxyImpl(this._value);

  final ExportedBranch _value;

  @override
  ExportedBranch name(String name) => this(name: name);

  @override
  ExportedBranch headCommitId(String headCommitId) =>
      this(headCommitId: headCommitId);

  @override
  ExportedBranch createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ExportedBranch(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ExportedBranch(...).copyWith(id: 12, name: "My name")
  /// ````
  ExportedBranch call({
    Object? name = const $CopyWithPlaceholder(),
    Object? headCommitId = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return ExportedBranch(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      headCommitId: headCommitId == const $CopyWithPlaceholder()
          ? _value.headCommitId
          // ignore: cast_nullable_to_non_nullable
          : headCommitId as String,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $ExportedBranchCopyWith on ExportedBranch {
  /// Returns a callable class that can be used as follows: `instanceOfExportedBranch.copyWith(...)` or like so:`instanceOfExportedBranch.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ExportedBranchCWProxy get copyWith => _$ExportedBranchCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExportedBranch _$ExportedBranchFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ExportedBranch', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name', 'headCommitId', 'createdAt']);
  final val = ExportedBranch(
    name: $checkedConvert('name', (v) => v as String),
    headCommitId: $checkedConvert('headCommitId', (v) => v as String),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$ExportedBranchToJson(ExportedBranch instance) =>
    <String, dynamic>{
      'name': instance.name,
      'headCommitId': instance.headCommitId,
      'createdAt': instance.createdAt.toIso8601String(),
    };
