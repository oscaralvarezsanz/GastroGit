/// Sealed representation of application authentication and session state (ADR-014, ADR-018).
sealed class AuthState {
  const AuthState();

  const factory AuthState.initializing() = AuthInitializing;
  const factory AuthState.guest() = AuthGuest;
  const factory AuthState.authenticated({
    required String handle,
    String? displayName,
    String? email,
  }) = AuthAuthenticated;

  bool get isAuthenticated => this is AuthAuthenticated;
  bool get isGuest => this is AuthGuest;
  bool get isInitializing => this is AuthInitializing;
}

/// Initializing state during app startup before session restore completes.
final class AuthInitializing extends AuthState {
  const AuthInitializing();
}

/// Unauthenticated guest browsing session.
final class AuthGuest extends AuthState {
  const AuthGuest();
}

/// Active authenticated user session.
final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({
    required this.handle,
    this.displayName,
    this.email,
  });

  final String handle;
  final String? displayName;
  final String? email;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthAuthenticated &&
          runtimeType == other.runtimeType &&
          handle == other.handle &&
          displayName == other.displayName &&
          email == other.email;

  @override
  int get hashCode => Object.hash(handle, displayName, email);
}
