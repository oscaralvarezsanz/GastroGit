import 'package:gastrogit/core/config/environment_provider.dart';
import 'package:gastrogit/features/moderation/data/moderation_repository.dart';
import 'package:gastrogit/features/moderation/domain/client_policy_model.dart';
import 'package:gastrogit/features/moderation/domain/semver_comparator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'client_policy_controller.g.dart';

/// Evaluates whether the running app version meets the backend minimum-supported
/// version policy (`GET /api/v1/meta/client-policy`).
///
/// Fails open on network or server errors so offline recipe browsing is never blocked.
@Riverpod(keepAlive: true)
class ClientPolicyController extends _$ClientPolicyController {
  @override
  FutureOr<ClientCompatibilityState> build() async {
    return _evaluate();
  }

  Future<ClientCompatibilityState> _evaluate() async {
    final env = ref.read(environmentProvider);
    final repo = ref.read(moderationRepositoryProvider);

    final result = await repo.getClientPolicy();
    return result.when(
      ok: (policy) {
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
      },
      err: (_) => const ClientCompatibilityState.compatible(),
    );
  }

  /// Re-fetches the client policy and updates compatibility state.
  Future<void> retry() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_evaluate);
  }
}
