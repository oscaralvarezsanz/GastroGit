import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/dio_provider.dart';
import 'package:gastrogit/features/recipes/data/mappers/recipe_dto_mapper.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_history_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'commits_repository.g.dart';

/// Repository wrapping contract-first Commits API operations (ADR-011, ADR-013, ADR-019).
class CommitsRepository {
  CommitsRepository({required CommitsApi commitsApi})
    : _commitsApi = commitsApi;

  final CommitsApi _commitsApi;

  /// Creates a new commit, optionally advancing a specific [branchName].
  Future<Result<CommitDetail, AppFailure>> createCommit({
    required String ownerHandle,
    required String recipeSlug,
    CreateCommitRequest? request,
    String? expectedHeadCommitId,
    String? message,
    RecipeSnapshotView? snapshot,
    String? branchName,
  }) {
    return guardApiCall(() async {
      final effectiveRequest =
          request ??
          CreateCommitRequest(
            expectedHeadCommitId: expectedHeadCommitId!,
            message: message!,
            snapshot: snapshot!.toDto(),
            branchName: branchName,
          );
      final response = branchName != null
          ? await _commitsApi.createCommitOnBranch(
              ownerHandle: ownerHandle,
              recipeSlug: recipeSlug,
              branchName: branchName,
              createCommitRequest: effectiveRequest,
            )
          : await _commitsApi.createCommit(
              ownerHandle: ownerHandle,
              recipeSlug: recipeSlug,
              createCommitRequest: effectiveRequest,
            );
      return response.data!.toDomain();
    });
  }

  /// Fetches a commit detail by [commitHash].
  Future<Result<CommitDetail, AppFailure>> getCommit({
    required String ownerHandle,
    required String recipeSlug,
    required String commitHash,
  }) {
    return guardApiCall(() async {
      final response = await _commitsApi.getCommit(
        ownerHandle: ownerHandle,
        recipeSlug: recipeSlug,
        commitRef: commitHash,
      );
      return response.data!.toDomain();
    });
  }

  /// Fetches paginated commit history DAG segments for [recipeSlug].
  Future<Result<CommitHistoryPage, AppFailure>> getRecipeHistory({
    required String ownerHandle,
    required String recipeSlug,
    String? branch,
    String? cursor,
    int? limit,
  }) {
    return guardApiCall(() async {
      final response = await _commitsApi.getRecipeHistory(
        ownerHandle: ownerHandle,
        recipeSlug: recipeSlug,
        branch: branch,
        cursor: cursor,
        limit: limit,
      );
      return response.data!.toDomain();
    });
  }
}

/// Provides the singleton [CommitsRepository] instance.
@Riverpod(keepAlive: true)
CommitsRepository commitsRepository(Ref ref) {
  final api = ref.watch(gastroGitApiProvider);
  return CommitsRepository(commitsApi: api.getCommitsApi());
}
