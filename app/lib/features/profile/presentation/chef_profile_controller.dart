import 'dart:async';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/controllers/my_recipes_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chef_profile_controller.freezed.dart';
part 'chef_profile_controller.g.dart';

/// State representation of a chef's profile view (own profile or public profile).
@freezed
class ChefProfileState with _$ChefProfileState {
  const factory ChefProfileState({
    required ChefProfile profile,
    @Default(<RecipeSummary>[]) List<RecipeSummary> recipes,
    String? nextCursor,
    @Default(false) bool hasMore,
    @Default(false) bool isLoadingMore,
    AppFailure? loadMoreFailure,
    @Default(RecipeVisibilityFilter.all) RecipeVisibilityFilter filter,
  }) = _ChefProfileState;

  const ChefProfileState._();

  int get allCount => recipes.length;
  int get publicCount => recipes.where((r) => r.isPublic).length;
  int get privateCount => recipes.where((r) => !r.isPublic).length;

  List<RecipeSummary> get filteredRecipes => switch (filter) {
    RecipeVisibilityFilter.all => recipes,
    RecipeVisibilityFilter.publicOnly =>
      recipes.where((r) => r.isPublic).toList(),
    RecipeVisibilityFilter.privateOnly =>
      recipes.where((r) => !r.isPublic).toList(),
  };
}

/// Controller managing chef profile state, pagination, and visibility filtering.
///
/// When [handle] is null, fetches the authenticated chef's own profile and recipes.
/// When [handle] is provided, fetches the public profile and public recipes for that chef.
@riverpod
class ChefProfileController extends _$ChefProfileController {
  @override
  FutureOr<ChefProfileState> build([String? handle]) async {
    return _fetchInitial(handle);
  }

  Future<ChefProfileState> _fetchInitial(String? handle) async {
    final profileRepo = ref.watch(profileRepositoryProvider);
    final recipesRepo = ref.watch(recipesRepositoryProvider);

    if (handle == null) {
      final profileResult = await profileRepo.getMyProfile();
      final profile = switch (profileResult) {
        Ok(:final value) => value,
        Err(:final error) => throw error,
      };

      final recipesResult = await recipesRepo.listMyRecipes(cursor: null);
      final recipesPage = switch (recipesResult) {
        Ok(:final value) => value,
        Err(:final error) => throw error,
      };

      return ChefProfileState(
        profile: profile,
        recipes: recipesPage.items,
        nextCursor: recipesPage.nextCursor,
        hasMore: recipesPage.hasMore,
      );
    } else {
      final profileResult = await profileRepo.getPublicProfile(handle);
      final profile = switch (profileResult) {
        Ok(:final value) => value,
        Err(:final error) => throw error,
      };

      final recipesResult = await recipesRepo.listUserRecipes(
        ownerHandle: handle,
        cursor: null,
      );
      final recipesPage = switch (recipesResult) {
        Ok(:final value) => value,
        Err(:final error) => throw error,
      };

      return ChefProfileState(
        profile: profile,
        recipes: recipesPage.items,
        nextCursor: recipesPage.nextCursor,
        hasMore: recipesPage.hasMore,
      );
    }
  }

  void setFilter(RecipeVisibilityFilter filter) {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncValue.data(current.copyWith(filter: filter));
  }

  Future<void> refresh() async {
    final currentFilter =
        state.asData?.value.filter ?? RecipeVisibilityFilter.all;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final updated = await _fetchInitial(handle);
      return updated.copyWith(filter: currentFilter);
    });
  }

  Future<void> loadNextPage() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }

    state = AsyncValue.data(
      current.copyWith(isLoadingMore: true, loadMoreFailure: null),
    );

    final recipesRepo = ref.read(recipesRepositoryProvider);
    final result = handle == null
        ? await recipesRepo.listMyRecipes(cursor: current.nextCursor)
        : await recipesRepo.listUserRecipes(
            ownerHandle: handle!,
            cursor: current.nextCursor,
          );

    result.when(
      ok: (page) {
        state = AsyncValue.data(
          current.copyWith(
            recipes: [...current.recipes, ...page.items],
            nextCursor: page.nextCursor,
            hasMore: page.hasMore,
            isLoadingMore: false,
            loadMoreFailure: null,
          ),
        );
      },
      err: (failure) {
        state = AsyncValue.data(
          current.copyWith(isLoadingMore: false, loadMoreFailure: failure),
        );
      },
    );
  }
}
