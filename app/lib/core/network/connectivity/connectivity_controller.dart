import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the active [ConnectivityController].
final connectivityControllerProvider =
    StateNotifierProvider<ConnectivityController, bool>((ref) {
  final controller = ConnectivityController();
  ref.onDispose(controller.dispose);
  return controller;
});

/// Provides whether the application is currently offline (ADR-018 §9).
final isOfflineProvider = Provider<bool>((ref) {
  return ref.watch(connectivityControllerProvider);
});

/// Controller monitoring hardware network connectivity and recent API call outcomes.
class ConnectivityController extends StateNotifier<bool> {
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  int _consecutiveFailures = 0;

  ConnectivityController({
    Connectivity? connectivity,
    bool initialOffline = false,
  })  : _connectivity = connectivity ?? Connectivity(),
        super(initialOffline) {
    _init();
  }

  void _init() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final isNone = results.isEmpty ||
          (results.length == 1 && results.first == ConnectivityResult.none);
      if (isNone) {
        state = true;
      } else if (_consecutiveFailures == 0) {
        state = false;
      }
    });
  }

  /// Reports a network communication failure (e.g. connection timeout or error).
  void reportNetworkFailure() {
    _consecutiveFailures++;
    // Immediately treat as offline on repeated failures
    if (_consecutiveFailures >= 2) {
      state = true;
    }
  }

  /// Reports a successful HTTP response.
  void reportNetworkSuccess() {
    _consecutiveFailures = 0;
    if (state == true) {
      state = false;
    }
  }

  /// Explicitly overrides offline status (useful for tests and mock environments).
  void setOffline(bool offline) {
    state = offline;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
