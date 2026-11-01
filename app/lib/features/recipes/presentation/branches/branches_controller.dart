import 'dart:async';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/presentation/controllers/recipe_detail_controller.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'branches_controller.g.dart';

/// Riverpod controller managing branch listing, creation, and deletion for a recipe (ADR-012, ADR-019).
@riverpod
class BranchesController extends _$BranchesController {
  @override
  FutureOr<List<BranchView>> build(String owner, String slug) async {
    final branchesRepo = ref.watch(branchesRepositoryProvider);
    final res = await branchesRepo.listBranches(
      ownerHandle: owner,
      recipeSlug: slug,
    );
    return switch (res) {
      Ok(:final value) => value,
      Err(:final error) => throw error,
    };
  }

  /// Creates a new branch pointing to an existing commit.
  Future<Result<BranchView, AppFailure>> createBranch({
    required String branchName,
    required String sourceCommitId,
  }) async {
    final branchesRepo = ref.read(branchesRepositoryProvider);
    final res = await branchesRepo.createBranch(
      ownerHandle: owner,
      recipeSlug: slug,
      request: CreateBranchRequest(
        name: branchName,
        sourceCommitId: sourceCommitId,
      ),
    );

    if (res is Ok<BranchView, AppFailure>) {
      ref.invalidate(recipeDetailControllerProvider(owner, slug));
      final current = state.value ?? [];
      state = AsyncData([...current, res.value]);
    }
    return res;
  }

  /// Deletes a non-default branch.
  Future<Result<void, AppFailure>> deleteBranch({
    required String branchName,
  }) async {
    final current = state.value;
    final target = current?.cast<BranchView?>().firstWhere(
      (b) => b?.name == branchName,
      orElse: () => null,
    );

    if (target != null && target.isDefault) {
      return const Err(
        ValidationFailure([], 'Cannot delete default branch'),
      );
    }

    final branchesRepo = ref.read(branchesRepositoryProvider);
    final res = await branchesRepo.deleteBranch(
      ownerHandle: owner,
      recipeSlug: slug,
      branchName: branchName,
    );

    if (res is Ok<void, AppFailure>) {
      ref.invalidate(recipeDetailControllerProvider(owner, slug));
      if (current != null) {
        state = AsyncData(current.where((b) => b.name != branchName).toList());
      }
    }
    return res;
  }
}
