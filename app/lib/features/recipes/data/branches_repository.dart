import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/dio_provider.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/recipes/data/mappers/recipe_dto_mapper.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'branches_repository.g.dart';

/// Repository wrapping contract-first Branches API operations (ADR-012, ADR-019).
class BranchesRepository {
  BranchesRepository({required BranchesApi branchesApi})
    : _branchesApi = branchesApi;

  final BranchesApi _branchesApi;

  /// Lists all branches of a recipe.
  Future<Result<List<BranchView>, AppFailure>> listBranches({
    required String ownerHandle,
    required String recipeSlug,
  }) {
    return guardApiCall(() async {
      final response = await _branchesApi.listBranches(
        ownerHandle: ownerHandle,
        recipeSlug: recipeSlug,
      );
      return response.data!.map((b) => b.toDomain()).toList();
    });
  }

  /// Creates a new branch pointing to an existing commit.
  Future<Result<BranchView, AppFailure>> createBranch({
    required String ownerHandle,
    required String recipeSlug,
    CreateBranchRequest? request,
    String? branchName,
    String? sourceCommitId,
  }) {
    return guardApiCall(() async {
      final effectiveRequest =
          request ??
          CreateBranchRequest(
            name: branchName!,
            sourceCommitId: sourceCommitId!,
          );
      final response = await _branchesApi.createBranch(
        ownerHandle: ownerHandle,
        recipeSlug: recipeSlug,
        createBranchRequest: effectiveRequest,
      );
      return response.data!.toDomain();
    });
  }

  /// Deletes a non-default branch.
  Future<Result<void, AppFailure>> deleteBranch({
    required String ownerHandle,
    required String recipeSlug,
    required String branchName,
  }) {
    return guardApiCall(() async {
      await _branchesApi.deleteBranch(
        ownerHandle: ownerHandle,
        recipeSlug: recipeSlug,
        name: branchName,
      );
    });
  }
}

/// Provides the singleton [BranchesRepository] instance.
@Riverpod(keepAlive: true)
BranchesRepository branchesRepository(Ref ref) {
  final api = ref.watch(gastroGitApiProvider);
  return BranchesRepository(branchesApi: api.getBranchesApi());
}
