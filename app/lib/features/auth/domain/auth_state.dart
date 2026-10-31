import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';

part 'auth_state.freezed.dart';

/// Sealed representation of application authentication and session state (ADR-014, ADR-018).
@freezed
sealed class AuthState with _$AuthState {
  const AuthState._();

  const factory AuthState.initializing() = AuthInitializing;
  const factory AuthState.guest() = AuthGuest;
  const factory AuthState.authenticated({
    required AuthenticatedUser user,
  }) = AuthAuthenticated;

  bool get isAuthenticated => this is AuthAuthenticated;
  bool get isGuest => this is AuthGuest;
  bool get isInitializing => this is AuthInitializing;

  /// Returns the current authenticated chef handle, or null for guests / initializing.
  String? get currentUserHandle => switch (this) {
        AuthAuthenticated(:final user) => user.handle,
        _ => null,
      };

  /// Backwards-compatible accessor for handle.
  String? get handle => currentUserHandle;

  /// Backwards-compatible accessor for displayName.
  String? get displayName => switch (this) {
        AuthAuthenticated(:final user) => user.displayName,
        _ => null,
      };

  /// Backwards-compatible accessor for email.
  String? get email => switch (this) {
        AuthAuthenticated(:final user) => user.email,
        _ => null,
      };
}
