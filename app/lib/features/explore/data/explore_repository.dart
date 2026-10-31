import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/dio_provider.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'explore_repository.g.dart';

/// Repository wrapping contract-first Explore API operations (ADR-016, ADR-018 §3).
class ExploreRepository {
  ExploreRepository({required ExploreApi exploreApi})
    : _exploreApi = exploreApi;

  final ExploreApi _exploreApi;

  /// Fetches public recipes with optional search [query] and pagination.
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> exploreRecipes({
    String? query,
    String? cursor,
    int? limit,
  }) {
    return guardApiCall(() async {
      final response = await _exploreApi.exploreRecipes(
        q: query,
        cursor: cursor,
        limit: limit,
      );
      final data = response.data!;
      return CursorPage<RecipeSummary>(
        items: data.items.map((r) => r.toDomain()).toList(),
        nextCursor: data.nextCursor,
        hasMore: data.hasMore,
      );
    });
  }
}

extension on RecipeSummaryResponse {
  RecipeSummary toDomain() {
    return RecipeSummary(
      id: id,
      ownerId: ownerId,
      ownerHandle: ownerHandle,
      name: name,
      slug: slug,
      description: description,
      isPublic: visibility == RecipeVisibility.PUBLIC,
      defaultBranchId: defaultBranchId,
      createdAt: createdAt,
    );
  }
}

/// Provides the singleton [ExploreRepository] instance.
@Riverpod(keepAlive: true)
ExploreRepository exploreRepository(Ref ref) {
  final api = ref.watch(gastroGitApiProvider);
  return ExploreRepository(exploreApi: api.getExploreApi());
}
