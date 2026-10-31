import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

part 'authenticated_user.freezed.dart';
part 'authenticated_user.g.dart';

/// Represents an authenticated GastroGit chef session (ADR-014, ADR-018).
@freezed
class AuthenticatedUser with _$AuthenticatedUser {
  const factory AuthenticatedUser({
    required String id,
    required String handle,
    String? displayName,
    String? email,
    required DateTime createdAt,
  }) = _AuthenticatedUser;

  factory AuthenticatedUser.fromProfile(UserProfileResponse profile) {
    return AuthenticatedUser(
      id: profile.id,
      handle: profile.handle,
      displayName: profile.displayName.isNotEmpty ? profile.displayName : null,
      email: profile.email,
      createdAt: profile.createdAt,
    );
  }

  factory AuthenticatedUser.fromJson(Map<String, dynamic> json) =>
      _$AuthenticatedUserFromJson(json);
}
