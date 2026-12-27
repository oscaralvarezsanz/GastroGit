//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/media_ref.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_profile_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UserProfileResponse {
  /// Returns a new [UserProfileResponse] instance.
  UserProfileResponse({
    required this.id,

    required this.handle,

    required this.displayName,

    this.email,

    this.avatar,

    required this.createdAt,
  });

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'handle', required: true, includeIfNull: false)
  final String handle;

  @JsonKey(name: r'displayName', required: true, includeIfNull: false)
  final String displayName;

  @JsonKey(name: r'email', required: false, includeIfNull: false)
  final String? email;

  @JsonKey(name: r'avatar', required: false, includeIfNull: false)
  final MediaRef? avatar;

  @JsonKey(name: r'createdAt', required: true, includeIfNull: false)
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProfileResponse &&
          other.id == id &&
          other.handle == handle &&
          other.displayName == displayName &&
          other.email == email &&
          other.avatar == avatar &&
          other.createdAt == createdAt;

  @override
  int get hashCode =>
      id.hashCode +
      handle.hashCode +
      displayName.hashCode +
      email.hashCode +
      avatar.hashCode +
      createdAt.hashCode;

  factory UserProfileResponse.fromJson(Map<String, dynamic> json) =>
      _$UserProfileResponseFromJson(json);

  Map<String, dynamic> toJson() => _$UserProfileResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
