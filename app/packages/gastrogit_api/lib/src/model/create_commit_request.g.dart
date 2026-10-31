// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_commit_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreateCommitRequestCWProxy {
  CreateCommitRequest branchName(String? branchName);

  CreateCommitRequest expectedHeadCommitId(String expectedHeadCommitId);

  CreateCommitRequest message(String message);

  CreateCommitRequest snapshot(RecipeSnapshot snapshot);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateCommitRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateCommitRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateCommitRequest call({
    String? branchName,
    String expectedHeadCommitId,
    String message,
    RecipeSnapshot snapshot,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCreateCommitRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCreateCommitRequest.copyWith.fieldName(...)`
class _$CreateCommitRequestCWProxyImpl implements _$CreateCommitRequestCWProxy {
  const _$CreateCommitRequestCWProxyImpl(this._value);

  final CreateCommitRequest _value;

  @override
  CreateCommitRequest branchName(String? branchName) =>
      this(branchName: branchName);

  @override
  CreateCommitRequest expectedHeadCommitId(String expectedHeadCommitId) =>
      this(expectedHeadCommitId: expectedHeadCommitId);

  @override
  CreateCommitRequest message(String message) => this(message: message);

  @override
  CreateCommitRequest snapshot(RecipeSnapshot snapshot) =>
      this(snapshot: snapshot);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CreateCommitRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CreateCommitRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  CreateCommitRequest call({
    Object? branchName = const $CopyWithPlaceholder(),
    Object? expectedHeadCommitId = const $CopyWithPlaceholder(),
    Object? message = const $CopyWithPlaceholder(),
    Object? snapshot = const $CopyWithPlaceholder(),
  }) {
    return CreateCommitRequest(
      branchName: branchName == const $CopyWithPlaceholder()
          ? _value.branchName
          // ignore: cast_nullable_to_non_nullable
          : branchName as String?,
      expectedHeadCommitId: expectedHeadCommitId == const $CopyWithPlaceholder()
          ? _value.expectedHeadCommitId
          // ignore: cast_nullable_to_non_nullable
          : expectedHeadCommitId as String,
      message: message == const $CopyWithPlaceholder()
          ? _value.message
          // ignore: cast_nullable_to_non_nullable
          : message as String,
      snapshot: snapshot == const $CopyWithPlaceholder()
          ? _value.snapshot
          // ignore: cast_nullable_to_non_nullable
          : snapshot as RecipeSnapshot,
    );
  }
}

extension $CreateCommitRequestCopyWith on CreateCommitRequest {
  /// Returns a callable class that can be used as follows: `instanceOfCreateCommitRequest.copyWith(...)` or like so:`instanceOfCreateCommitRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreateCommitRequestCWProxy get copyWith =>
      _$CreateCommitRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreateCommitRequest _$CreateCommitRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreateCommitRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['expectedHeadCommitId', 'message', 'snapshot'],
      );
      final val = CreateCommitRequest(
        branchName: $checkedConvert('branchName', (v) => v as String?),
        expectedHeadCommitId: $checkedConvert(
          'expectedHeadCommitId',
          (v) => v as String,
        ),
        message: $checkedConvert('message', (v) => v as String),
        snapshot: $checkedConvert(
          'snapshot',
          (v) => RecipeSnapshot.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CreateCommitRequestToJson(
  CreateCommitRequest instance,
) => <String, dynamic>{
  'branchName': ?instance.branchName,
  'expectedHeadCommitId': instance.expectedHeadCommitId,
  'message': instance.message,
  'snapshot': instance.snapshot.toJson(),
};
