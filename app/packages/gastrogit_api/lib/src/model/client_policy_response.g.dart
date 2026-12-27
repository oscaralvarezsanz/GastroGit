// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_policy_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ClientPolicyResponseCWProxy {
  ClientPolicyResponse apiVersion(String apiVersion);

  ClientPolicyResponse minSupportedAppVersion(String minSupportedAppVersion);

  ClientPolicyResponse latestAppVersion(String latestAppVersion);

  ClientPolicyResponse mediaEnabled(bool? mediaEnabled);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ClientPolicyResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ClientPolicyResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ClientPolicyResponse call({
    String apiVersion,
    String minSupportedAppVersion,
    String latestAppVersion,
    bool? mediaEnabled,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfClientPolicyResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfClientPolicyResponse.copyWith.fieldName(...)`
class _$ClientPolicyResponseCWProxyImpl
    implements _$ClientPolicyResponseCWProxy {
  const _$ClientPolicyResponseCWProxyImpl(this._value);

  final ClientPolicyResponse _value;

  @override
  ClientPolicyResponse apiVersion(String apiVersion) =>
      this(apiVersion: apiVersion);

  @override
  ClientPolicyResponse minSupportedAppVersion(String minSupportedAppVersion) =>
      this(minSupportedAppVersion: minSupportedAppVersion);

  @override
  ClientPolicyResponse latestAppVersion(String latestAppVersion) =>
      this(latestAppVersion: latestAppVersion);

  @override
  ClientPolicyResponse mediaEnabled(bool? mediaEnabled) =>
      this(mediaEnabled: mediaEnabled);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `ClientPolicyResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// ClientPolicyResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  ClientPolicyResponse call({
    Object? apiVersion = const $CopyWithPlaceholder(),
    Object? minSupportedAppVersion = const $CopyWithPlaceholder(),
    Object? latestAppVersion = const $CopyWithPlaceholder(),
    Object? mediaEnabled = const $CopyWithPlaceholder(),
  }) {
    return ClientPolicyResponse(
      apiVersion: apiVersion == const $CopyWithPlaceholder()
          ? _value.apiVersion
          // ignore: cast_nullable_to_non_nullable
          : apiVersion as String,
      minSupportedAppVersion:
          minSupportedAppVersion == const $CopyWithPlaceholder()
          ? _value.minSupportedAppVersion
          // ignore: cast_nullable_to_non_nullable
          : minSupportedAppVersion as String,
      latestAppVersion: latestAppVersion == const $CopyWithPlaceholder()
          ? _value.latestAppVersion
          // ignore: cast_nullable_to_non_nullable
          : latestAppVersion as String,
      mediaEnabled: mediaEnabled == const $CopyWithPlaceholder()
          ? _value.mediaEnabled
          // ignore: cast_nullable_to_non_nullable
          : mediaEnabled as bool?,
    );
  }
}

extension $ClientPolicyResponseCopyWith on ClientPolicyResponse {
  /// Returns a callable class that can be used as follows: `instanceOfClientPolicyResponse.copyWith(...)` or like so:`instanceOfClientPolicyResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ClientPolicyResponseCWProxy get copyWith =>
      _$ClientPolicyResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientPolicyResponse _$ClientPolicyResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ClientPolicyResponse', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'apiVersion',
      'minSupportedAppVersion',
      'latestAppVersion',
    ],
  );
  final val = ClientPolicyResponse(
    apiVersion: $checkedConvert('apiVersion', (v) => v as String),
    minSupportedAppVersion: $checkedConvert(
      'minSupportedAppVersion',
      (v) => v as String,
    ),
    latestAppVersion: $checkedConvert('latestAppVersion', (v) => v as String),
    mediaEnabled: $checkedConvert('mediaEnabled', (v) => v as bool? ?? false),
  );
  return val;
});

Map<String, dynamic> _$ClientPolicyResponseToJson(
  ClientPolicyResponse instance,
) => <String, dynamic>{
  'apiVersion': instance.apiVersion,
  'minSupportedAppVersion': instance.minSupportedAppVersion,
  'latestAppVersion': instance.latestAppVersion,
  'mediaEnabled': ?instance.mediaEnabled,
};
