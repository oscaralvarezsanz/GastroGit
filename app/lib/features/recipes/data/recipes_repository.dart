import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/core/network/dio_provider.dart';
import 'package:gastrogit/features/recipes/data/mappers/recipe_dto_mapper.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recipes_repository.g.dart';

/// Repository wrapping contract-first Recipes API operations (ADR-010, ADR-018 §3).
class RecipesRepository {
  RecipesRepository({required RecipesApi recipesApi})
    : _recipesApi = recipesApi;

  final RecipesApi _recipesApi;

  /// Creates a new recipe repository on the backend.
  Future<Result<RecipeDetail, AppFailure>> createRecipe({
    CreateRecipeRequest? request,
    String? name,
    String? description,
    bool? isPublic,
    String? initialCommitMessage,
    RecipeSnapshotView? initialSnapshot,
  }) {
    return guardApiCall(() async {
      final effectiveRequest =
          request ??
          CreateRecipeRequest(
            name: name!,
            description: description,
            visibility: (isPublic ?? true)
                ? RecipeVisibility.PUBLIC
                : RecipeVisibility.PRIVATE,
            initialCommitMessage: initialCommitMessage,
            initialSnapshot: initialSnapshot!.toDto(),
          );
      final response = await _recipesApi.createRecipe(
        createRecipeRequest: effectiveRequest,
      );
      return response.data!.toDomain();
    });
  }

  /// Lists recipes owned by the currently authenticated user.
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listMyRecipes({
    String? cursor,
    int? limit,
  }) {
    return guardApiCall(() async {
      final response = await _recipesApi.listMyRecipes(
        cursor: cursor,
        limit: limit,
      );
      return response.data!.toDomain();
    });
  }

  /// Lists recipes owned by a specific [ownerHandle].
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listUserRecipes({
    required String ownerHandle,
    String? cursor,
    int? limit,
  }) {
    return guardApiCall(() async {
      final response = await _recipesApi.listUserRecipes(
        ownerHandle: ownerHandle,
        cursor: cursor,
        limit: limit,
      );
      return response.data!.toDomain();
    });
  }

  /// Fetches a recipe detail by [ownerHandle] and [recipeSlug].
  Future<Result<RecipeDetail, AppFailure>> getRecipe({
    required String ownerHandle,
    required String recipeSlug,
  }) {
    return guardApiCall(() async {
      final response = await _recipesApi.getRecipe(
        ownerHandle: ownerHandle,
        recipeSlug: recipeSlug,
      );
      return response.data!.toDomain();
    });
  }

  /// Updates visibility between public and private.
  Future<Result<RecipeDetail, AppFailure>> updateVisibility({
    required String ownerHandle,
    required String recipeSlug,
    required bool isPublic,
  }) {
    return guardApiCall(() async {
      final response = await _recipesApi.updateRecipeVisibility(
        ownerHandle: ownerHandle,
        recipeSlug: recipeSlug,
        updateVisibilityRequest: UpdateVisibilityRequest(
          visibility: isPublic
              ? RecipeVisibility.PUBLIC
              : RecipeVisibility.PRIVATE,
        ),
      );
      return response.data!.toDomain();
    });
  }

  /// Deletes a recipe repository permanently.
  Future<Result<void, AppFailure>> deleteRecipe({
    required String ownerHandle,
    required String recipeSlug,
  }) {
    return guardApiCall(() async {
      await _recipesApi.deleteRecipe(
        ownerHandle: ownerHandle,
        recipeSlug: recipeSlug,
      );
    });
  }
}

/// Provides the singleton [RecipesRepository] instance.
@Riverpod(keepAlive: true)
RecipesRepository recipesRepository(Ref ref) {
  final api = ref.watch(gastroGitApiProvider);
  return RecipesRepository(recipesApi: api.getRecipesApi());
}
