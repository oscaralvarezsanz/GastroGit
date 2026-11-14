import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/explore/presentation/explore_controller.dart';
import 'package:gastrogit/features/moderation/data/moderation_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'blocked_chefs_controller.g.dart';

/// Manages the authenticated user's list of blocked chefs and block/unblock mutations.
@riverpod
class BlockedChefsController extends _$BlockedChefsController {
  @override
  FutureOr<List<ChefProfile>> build() async {
    final authState = ref.watch(authControllerProvider);
    if (!authState.isAuthenticated) {
      return const <ChefProfile>[];
    }

    final repo = ref.watch(moderationRepositoryProvider);
    final result = await repo.listBlockedUsers();
    return result.when(ok: (users) => users, err: (failure) => throw failure);
  }

  /// Refreshes the blocked chefs list from the backend.
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(moderationRepositoryProvider);
      final result = await repo.listBlockedUsers();
      return result.when(ok: (users) => users, err: (failure) => throw failure);
    });
  }

  /// Blocks [handle] and invalidates the Explore feed so their recipes disappear.
  Future<bool> blockChef(String handle) async {
    final repo = ref.read(moderationRepositoryProvider);
    final result = await repo.blockUser(handle);
    return result.when(
      ok: (_) {
        ref.invalidate(exploreControllerProvider);
        ref.invalidateSelf();
        return true;
      },
      err: (_) => false,
    );
  }

  /// Unblocks [handle], removes them from state, and invalidates the Explore feed.
  Future<bool> unblockChef(String handle) async {
    final repo = ref.read(moderationRepositoryProvider);
    final result = await repo.unblockUser(handle);
    return result.when(
      ok: (_) {
        final current = state.valueOrNull;
        if (current != null) {
          state = AsyncValue.data(
            current.where((c) => c.handle != handle).toList(),
          );
        } else {
          ref.invalidateSelf();
        }
        ref.invalidate(exploreControllerProvider);
        return true;
      },
      err: (_) => false,
    );
  }
}
