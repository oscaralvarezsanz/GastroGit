import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';

/// Bridges Riverpod's [authControllerProvider] and [clientPolicyControllerProvider]
/// to GoRouter's [Listenable] `refreshListenable`.
class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(Ref ref) {
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      notifyListeners();
    });
    ref.listen<AsyncValue<ClientCompatibilityState>>(
      clientPolicyControllerProvider,
      (previous, next) {
        notifyListeners();
      },
    );
  }
}
