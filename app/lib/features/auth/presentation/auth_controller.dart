import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';

/// Controller managing global authentication state and guest mode transitions (ADR-018 §5 & §6).
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState.guest();

  /// Transitions the active session to authenticated.
  void setAuthenticated({
    required String handle,
    String? displayName,
    String? email,
    AuthenticatedUser? user,
  }) {
    state = AuthState.authenticated(
      user: user ??
          AuthenticatedUser(
            id: 'user-$handle',
            handle: handle,
            displayName: displayName,
            email: email,
            createdAt: DateTime.now(),
          ),
    );
  }

  /// Transitions the active session to unauthenticated guest mode.
  void setGuest() {
    state = const AuthState.guest();
  }
}

/// Provides the current [AuthState] and controller.
final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
