// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: type=lint, implicit_dynamic_parameter, avoid_redundant_argument_values

part of 'authenticated_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AuthenticatedUserImpl _$$AuthenticatedUserImplFromJson(
  Map<String, dynamic> json,
) => _$AuthenticatedUserImpl(
  id: json['id'] as String,
  handle: json['handle'] as String,
  displayName: json['displayName'] as String?,
  email: json['email'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$$AuthenticatedUserImplToJson(
  _$AuthenticatedUserImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'handle': instance.handle,
  'displayName': instance.displayName,
  'email': instance.email,
  'createdAt': instance.createdAt.toIso8601String(),
};
