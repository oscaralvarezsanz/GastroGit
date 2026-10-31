// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_branch_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateBranchRequestCWProxy {
  CreateBranchRequest name(String name);

  CreateBranchRequest sourceCommitId(String sourceCommitId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateBranchRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateBranchRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateBranchRequest call({String name, String sourceCommitId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateBranchRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateBranchRequest.copyWith.fieldName(...)`
class _$CreateBranchRequestCWProxyImpl implements _$CreateBranchRequestCWProxy {
  const _$CreateBranchRequestCWProxyImpl(this._value);

  final CreateBranchRequest _value;

  @override
  CreateBranchRequest name(String name) => this(name: name);

  @override
  CreateBranchRequest sourceCommitId(String sourceCommitId) =>
      this(sourceCommitId: sourceCommitId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateBranchRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateBranchRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateBranchRequest call({
    Object? name = const $CopyWithPlaceholder(),
    Object? sourceCommitId = const $CopyWithPlaceholder(),
  }) {
    return CreateBranchRequest(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      sourceCommitId: sourceCommitId == const $CopyWithPlaceholder()
          ? _value.sourceCommitId
          // ignore: cast_nullable_to_non_nullable
          : sourceCommitId as String,
    );
  }
}

extension $CreateBranchRequestCopyWith on CreateBranchRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateBranchRequest.copyWith(...)` or like so:`instanceOfCreateBranchRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateBranchRequestCWProxy get copyWith =>
      _$CreateBranchRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateBranchRequest _$CreateBranchRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateBranchRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['name', 'sourceCommitId']);
      final val = CreateBranchRequest(
        name: $checkedConvert('name', (v) => v as String),
        sourceCommitId: $checkedConvert('sourceCommitId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$CreateBranchRequestToJson(
  CreateBranchRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'sourceCommitId': instance.sourceCommitId,
};
