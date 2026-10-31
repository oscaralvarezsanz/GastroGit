//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:gastrogit_api/src/model/user_profile_response.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'auth_response.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AuthResponse {
  /// Returns a new [AuthResponse] instance.
  AuthResponse({
    required this.user,

    required this.accessToken,

    required this.expiresIn,

    this.refreshToken,
  });

  @JsonKey(name: r'user', required: true, includeIfNull: false)
  final UserProfileResponse user;

  /// Short-lived JWT bearer token
  @JsonKey(name: r'accessToken', required: true, includeIfNull: false)
  final String accessToken;

  /// Token lifespan in seconds
  @JsonKey(name: r'expiresIn', required: true, includeIfNull: false)
  final int expiresIn;

  /// Rotating refresh token (when not set in HTTP-only cookie)
  @JsonKey(name: r'refreshToken', required: false, includeIfNull: false)
  final String? refreshToken;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthResponse &&
          other.user == user &&
          other.accessToken == accessToken &&
          other.expiresIn == expiresIn &&
          other.refreshToken == refreshToken;

  @override
  int get hashCode =>
      user.hashCode +
      accessToken.hashCode +
      expiresIn.hashCode +
      refreshToken.hashCode;

  factory AuthResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AuthResponseToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
