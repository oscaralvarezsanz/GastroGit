import 'package:test/test.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

/// tests for RecipesApi
void main() {
  final instance = GastrogitApi().getRecipesApi();

  group(RecipesApi, () {
    // Create a recipe atomically with initial root commit and main branch
    //
    //Future<RecipeDetailResponse> createRecipe(CreateRecipeRequest createRecipeRequest) async
    test('test createRecipe', () async {
      // TODO
    });

    // Delete a recipe (owner only)
    //
    //Future deleteRecipe(String ownerHandle, String recipeSlug) async
    test('test deleteRecipe', () async {
      // TODO
    });

    // Get recipe details by chef handle and slug
    //
    //Future<RecipeDetailResponse> getRecipe(String ownerHandle, String recipeSlug) async
    test('test getRecipe', () async {
      // TODO
    });

    // List authenticated user recipes (public and private)
    //
    //Future<RecipePageResponse> listMyRecipes({ String cursor, int limit }) async
    test('test listMyRecipes', () async {
      // TODO
    });

    // List recipes of a given user
    //
    //Future<RecipePageResponse> listUserRecipes(String ownerHandle, { String cursor, int limit }) async
    test('test listUserRecipes', () async {
      // TODO
    });

    // Update recipe visibility (PUBLIC / PRIVATE)
    //
    //Future<RecipeDetailResponse> updateRecipeVisibility(String ownerHandle, String recipeSlug, UpdateVisibilityRequest updateVisibilityRequest) async
    test('test updateRecipeVisibility', () async {
      // TODO
    });
  });
}
