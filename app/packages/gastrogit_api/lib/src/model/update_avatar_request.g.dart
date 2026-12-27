// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_avatar_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UpdateAvatarRequestCWProxy {
  UpdateAvatarRequest mediaId(String mediaId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateAvatarRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateAvatarRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateAvatarRequest call({String mediaId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUpdateAvatarRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUpdateAvatarRequest.copyWith.fieldName(...)`
class _$UpdateAvatarRequestCWProxyImpl implements _$UpdateAvatarRequestCWProxy {
  const _$UpdateAvatarRequestCWProxyImpl(this._value);

  final UpdateAvatarRequest _value;

  @override
  UpdateAvatarRequest mediaId(String mediaId) => this(mediaId: mediaId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UpdateAvatarRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UpdateAvatarRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  UpdateAvatarRequest call({Object? mediaId = const $CopyWithPlaceholder()}) {
    return UpdateAvatarRequest(
      mediaId: mediaId == const $CopyWithPlaceholder()
          ? _value.mediaId
          // ignore: cast_nullable_to_non_nullable
          : mediaId as String,
    );
  }
}

extension $UpdateAvatarRequestCopyWith on UpdateAvatarRequest {
  /// Returns a callable class that can be used as follows: `instanceOfUpdateAvatarRequest.copyWith(...)` or like so:`instanceOfUpdateAvatarRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UpdateAvatarRequestCWProxy get copyWith =>
      _$UpdateAvatarRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateAvatarRequest _$UpdateAvatarRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UpdateAvatarRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['mediaId']);
      final val = UpdateAvatarRequest(
        mediaId: $checkedConvert('mediaId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$UpdateAvatarRequestToJson(
  UpdateAvatarRequest instance,
) => <String, dynamic>{'mediaId': instance.mediaId};
