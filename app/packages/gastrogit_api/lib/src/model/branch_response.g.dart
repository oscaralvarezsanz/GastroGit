// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BranchResponseCWProxy {
  BranchResponse id(String id);

  BranchResponse recipeId(String recipeId);

  BranchResponse name(String name);

  BranchResponse headCommitId(String headCommitId);

  BranchResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BranchResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BranchResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  BranchResponse call({
    String id,
    String recipeId,
    String name,
    String headCommitId,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfBranchResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfBranchResponse.copyWith.fieldName(...)`
class _$BranchResponseCWProxyImpl implements _$BranchResponseCWProxy {
  const _$BranchResponseCWProxyImpl(this._value);

  final BranchResponse _value;

  @override
  BranchResponse id(String id) => this(id: id);

  @override
  BranchResponse recipeId(String recipeId) => this(recipeId: recipeId);

  @override
  BranchResponse name(String name) => this(name: name);

  @override
  BranchResponse headCommitId(String headCommitId) =>
      this(headCommitId: headCommitId);

  @override
  BranchResponse createdAt(DateTime createdAt) => this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `BranchResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// BranchResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  BranchResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? recipeId = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? headCommitId = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return BranchResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      recipeId: recipeId == const $CopyWithPlaceholder()
          ? _value.recipeId
          // ignore: cast_nullable_to_non_nullable
          : recipeId as String,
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

extension $BranchResponseCopyWith on BranchResponse {
  /// Returns a callable class that can be used as follows: `instanceOfBranchResponse.copyWith(...)` or like so:`instanceOfBranchResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BranchResponseCWProxy get copyWith => _$BranchResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BranchResponse _$BranchResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BranchResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'recipeId', 'name', 'headCommitId', 'createdAt'],
  );
  final val = BranchResponse(
    id: $checkedConvert('id', (v) => v as String),
    recipeId: $checkedConvert('recipeId', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    headCommitId: $checkedConvert('headCommitId', (v) => v as String),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$BranchResponseToJson(BranchResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'recipeId': instance.recipeId,
      'name': instance.name,
      'headCommitId': instance.headCommitId,
      'createdAt': instance.createdAt.toIso8601String(),
    };
