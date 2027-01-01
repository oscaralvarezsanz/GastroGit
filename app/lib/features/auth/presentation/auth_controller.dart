import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/features/auth/data/auth_repository.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';

/// Controller managing global authentication state, session lifecycle, and guest transitions (ADR-014, ADR-018).
class AuthController extends Notifier<AuthState> {
  bool _wasSessionCompromised = false;

  /// Returns true if the last session reset was caused by token reuse / compromise.
  bool get wasSessionCompromised => _wasSessionCompromised;

  /// Clears the session compromised flag after being acknowledged.
  void clearCompromisedFlag() {
    _wasSessionCompromised = false;
  }

  @override
  AuthState build() {
    // Schedule startup session restore
    Future.microtask(() => restoreSession());
    return const AuthState.initializing();
  }

  /// Restores session using persisted refresh token (mobile) or HttpOnly cookie (web).
  Future<void> restoreSession() async {
    try {
      final restored = await ref.read(authRepositoryProvider).restoreSession();
      state = restored;
    } catch (_) {
      state = const AuthState.guest();
    }
  }

  /// Authenticates using credentials and updates global state.
  Future<void> signIn({
    required String handle,
    required String password,
  }) async {
    final user = await ref
        .read(authRepositoryProvider)
        .signIn(handle: handle, password: password);
    state = AuthState.authenticated(user: user);
  }

  /// Registers a new chef account and updates global state.
  Future<void> signUp({
    required String handle,
    String? displayName,
    required String password,
  }) async {
    final user = await ref
        .read(authRepositoryProvider)
        .signUp(handle: handle, displayName: displayName, password: password);
    state = AuthState.authenticated(user: user);
  }

  /// Revokes tokens, clears cache, and transitions to guest mode.
  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AuthState.guest();
  }

  /// Permanently deletes account and personal data, then transitions to guest mode.
  Future<void> deleteAccount() async {
    await ref.read(authRepositoryProvider).deleteAccount();
    state = const AuthState.guest();
  }

  /// Handles expired session from HTTP interceptor (e.g. 401 on refresh).
  void handleSessionExpired() {
    state = const AuthState.guest();
  }

  /// Handles compromised session (ADR-014 token reuse detection).
  void handleSessionCompromised() {
    _wasSessionCompromised = true;
    state = const AuthState.guest();
  }

  /// Updates the cached avatar for the currently authenticated chef.
  void updateAvatar(MediaRefView? avatar) {
    final current = state;
    if (current is AuthAuthenticated) {
      state = AuthState.authenticated(
        user: current.user.copyWith(avatar: avatar),
      );
    }
  }

  /// Testing helper or manual override for setting authenticated state.
  void setAuthenticated({
    required String handle,
    String? displayName,
    String? email,
    AuthenticatedUser? user,
  }) {
    state = AuthState.authenticated(
      user:
          user ??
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

/// Provides the current [AuthState] and [AuthController].
final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
