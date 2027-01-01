import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/features/moderation/data/moderation_repository.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/domain/semver_comparator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'client_policy_controller.g.dart';

/// Fetches and caches the backend client policy (`GET /api/v1/meta/client-policy`).
///
/// Resolves to `null` on network or server errors so callers fail open.
@Riverpod(keepAlive: true)
Future<ClientPolicyModel?> clientPolicy(Ref ref) async {
  final result = await ref.read(moderationRepositoryProvider).getClientPolicy();
  return result.when(ok: (policy) => policy, err: (_) => null);
}

/// Exposes whether object-storage media features are enabled by backend policy.
///
/// Defaults to `false` while loading or when the policy request fails.
@Riverpod(keepAlive: true)
bool mediaEnabled(Ref ref) {
  return ref.watch(clientPolicyProvider).valueOrNull?.mediaEnabled ?? false;
}

/// Evaluates whether the running app version meets the backend minimum-supported
/// version policy (`GET /api/v1/meta/client-policy`).
///
/// Fails open on network or server errors so offline recipe browsing is never blocked.
@Riverpod(keepAlive: true)
class ClientPolicyController extends _$ClientPolicyController {
  @override
  FutureOr<ClientCompatibilityState> build() async {
    final policy = await ref.read(clientPolicyProvider.future);
    return _evaluatePolicy(policy);
  }

  ClientCompatibilityState _evaluatePolicy(ClientPolicyModel? policy) {
    if (policy == null) {
      return const ClientCompatibilityState.compatible();
    }
    final env = ref.read(environmentProvider);
    if (SemverComparator.isLowerThan(
      env.appVersion,
      policy.minSupportedAppVersion,
    )) {
      return ClientCompatibilityState.updateRequired(
        currentVersion: SemverComparator.normalize(env.appVersion),
        minVersion: policy.minSupportedAppVersion,
        latestVersion: policy.latestAppVersion,
      );
    }
    return const ClientCompatibilityState.compatible();
  }

  /// Re-fetches the client policy and updates compatibility state.
  Future<void> retry() async {
    state = const AsyncValue.loading();
    final policy = await ref.refresh(clientPolicyProvider.future);
    state = AsyncValue.data(_evaluatePolicy(policy));
  }
}
