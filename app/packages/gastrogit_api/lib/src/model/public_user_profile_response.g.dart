// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_user_profile_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicUserProfileResponseCWProxy {
  PublicUserProfileResponse id(String id);

  PublicUserProfileResponse handle(String handle);

  PublicUserProfileResponse displayName(String displayName);

  PublicUserProfileResponse avatar(MediaRef? avatar);

  PublicUserProfileResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicUserProfileResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicUserProfileResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicUserProfileResponse call({
    String id,
    String handle,
    String displayName,
    MediaRef? avatar,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicUserProfileResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicUserProfileResponse.copyWith.fieldName(...)`
class _$PublicUserProfileResponseCWProxyImpl
    implements _$PublicUserProfileResponseCWProxy {
  const _$PublicUserProfileResponseCWProxyImpl(this._value);

  final PublicUserProfileResponse _value;

  @override
  PublicUserProfileResponse id(String id) => this(id: id);

  @override
  PublicUserProfileResponse handle(String handle) => this(handle: handle);

  @override
  PublicUserProfileResponse displayName(String displayName) =>
      this(displayName: displayName);

  @override
  PublicUserProfileResponse avatar(MediaRef? avatar) => this(avatar: avatar);

  @override
  PublicUserProfileResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicUserProfileResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicUserProfileResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicUserProfileResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? handle = const $CopyWithPlaceholder(),
    Object? displayName = const $CopyWithPlaceholder(),
    Object? avatar = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return PublicUserProfileResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      handle: handle == const $CopyWithPlaceholder()
          ? _value.handle
          // ignore: cast_nullable_to_non_nullable
          : handle as String,
      displayName: displayName == const $CopyWithPlaceholder()
          ? _value.displayName
          // ignore: cast_nullable_to_non_nullable
          : displayName as String,
      avatar: avatar == const $CopyWithPlaceholder()
          ? _value.avatar
          // ignore: cast_nullable_to_non_nullable
          : avatar as MediaRef?,
      createdAt: createdAt == const $CopyWithPlaceholder()
          ? _value.createdAt
          // ignore: cast_nullable_to_non_nullable
          : createdAt as DateTime,
    );
  }
}

extension $PublicUserProfileResponseCopyWith on PublicUserProfileResponse {
  /// Returns a callable class that can be used as follows: `instanceOfPublicUserProfileResponse.copyWith(...)` or like so:`instanceOfPublicUserProfileResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicUserProfileResponseCWProxy get copyWith =>
      _$PublicUserProfileResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicUserProfileResponse _$PublicUserProfileResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicUserProfileResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'handle', 'displayName', 'createdAt'],
  );
  final val = PublicUserProfileResponse(
    id: $checkedConvert('id', (v) => v as String),
    handle: $checkedConvert('handle', (v) => v as String),
    displayName: $checkedConvert('displayName', (v) => v as String),
    avatar: $checkedConvert(
      'avatar',
      (v) => v == null ? null : MediaRef.fromJson(v as Map<String, dynamic>),
    ),
    createdAt: $checkedConvert('createdAt', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$PublicUserProfileResponseToJson(
  PublicUserProfileResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'handle': instance.handle,
  'displayName': instance.displayName,
  'avatar': ?instance.avatar?.toJson(),
  'createdAt': instance.createdAt.toIso8601String(),
};
