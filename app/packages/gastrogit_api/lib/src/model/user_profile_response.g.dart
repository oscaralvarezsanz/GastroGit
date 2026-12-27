// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$UserProfileResponseCWProxy {
  UserProfileResponse id(String id);

  UserProfileResponse handle(String handle);

  UserProfileResponse displayName(String displayName);

  UserProfileResponse email(String? email);

  UserProfileResponse avatar(MediaRef? avatar);

  UserProfileResponse createdAt(DateTime createdAt);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UserProfileResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UserProfileResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  UserProfileResponse call({
    String id,
    String handle,
    String displayName,
    String? email,
    MediaRef? avatar,
    DateTime createdAt,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfUserProfileResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfUserProfileResponse.copyWith.fieldName(...)`
class _$UserProfileResponseCWProxyImpl implements _$UserProfileResponseCWProxy {
  const _$UserProfileResponseCWProxyImpl(this._value);

  final UserProfileResponse _value;

  @override
  UserProfileResponse id(String id) => this(id: id);

  @override
  UserProfileResponse handle(String handle) => this(handle: handle);

  @override
  UserProfileResponse displayName(String displayName) =>
      this(displayName: displayName);

  @override
  UserProfileResponse email(String? email) => this(email: email);

  @override
  UserProfileResponse avatar(MediaRef? avatar) => this(avatar: avatar);

  @override
  UserProfileResponse createdAt(DateTime createdAt) =>
      this(createdAt: createdAt);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `UserProfileResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// UserProfileResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  UserProfileResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? handle = const $CopyWithPlaceholder(),
    Object? displayName = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? avatar = const $CopyWithPlaceholder(),
    Object? createdAt = const $CopyWithPlaceholder(),
  }) {
    return UserProfileResponse(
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
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String?,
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

extension $UserProfileResponseCopyWith on UserProfileResponse {
  /// Returns a callable class that can be used as follows: `instanceOfUserProfileResponse.copyWith(...)` or like so:`instanceOfUserProfileResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$UserProfileResponseCWProxy get copyWith =>
      _$UserProfileResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserProfileResponse _$UserProfileResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UserProfileResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'handle', 'displayName', 'createdAt'],
      );
      final val = UserProfileResponse(
        id: $checkedConvert('id', (v) => v as String),
        handle: $checkedConvert('handle', (v) => v as String),
        displayName: $checkedConvert('displayName', (v) => v as String),
        email: $checkedConvert('email', (v) => v as String?),
        avatar: $checkedConvert(
          'avatar',
          (v) =>
              v == null ? null : MediaRef.fromJson(v as Map<String, dynamic>),
        ),
        createdAt: $checkedConvert(
          'createdAt',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UserProfileResponseToJson(
  UserProfileResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'handle': instance.handle,
  'displayName': instance.displayName,
  'email': ?instance.email,
  'avatar': ?instance.avatar?.toJson(),
  'createdAt': instance.createdAt.toIso8601String(),
};
