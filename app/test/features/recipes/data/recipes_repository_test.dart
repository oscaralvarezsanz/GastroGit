import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:mocktail/mocktail.dart';

class MockRecipesApi extends Mock implements RecipesApi {}

void main() {
  late MockRecipesApi mockRecipesApi;
  late RecipesRepository repository;

  final now = DateTime.utc(2026, 10, 31, 12, 0);

  final testDetailResponse = RecipeDetailResponse(
    id: 'rec-1',
    ownerId: 'usr-1',
    ownerHandle: 'oscar',
    name: 'Carbonara',
    slug: 'carbonara',
    visibility: RecipeVisibility.PUBLIC,
    defaultBranchId: 'br-1',
    defaultBranchName: 'main',
    headCommit: CommitSummaryResponse(
      id: 'c-1',
      recipeId: 'rec-1',
      authorId: 'usr-1',
      commitHash: 'hash123',
      message: 'Seed commit',
      createdAt: now,
    ),
    createdAt: now,
  );

  setUpAll(() {
    registerFallbackValue(
      CreateRecipeRequest(
        name: 'dummy',
        visibility: RecipeVisibility.PUBLIC,
        initialSnapshot: RecipeSnapshot(
          ingredients: [],
          steps: [],
          metadata: CookingMetadata(
            servings: 2,
            prepTimeMinutes: 5,
            cookTimeMinutes: 10,
            difficulty: Difficulty.EASY,
          ),
        ),
      ),
    );
    registerFallbackValue(
      UpdateVisibilityRequest(visibility: RecipeVisibility.PUBLIC),
    );
  });

  setUp(() {
    mockRecipesApi = MockRecipesApi();
    repository = RecipesRepository(recipesApi: mockRecipesApi);
  });

  group('RecipesRepository.createRecipe', () {
    test('returns Ok with mapped RecipeDetail on success', () async {
      final request = CreateRecipeRequest(
        name: 'Carbonara',
        visibility: RecipeVisibility.PUBLIC,
        initialSnapshot: RecipeSnapshot(
          ingredients: [],
          steps: [],
          metadata: CookingMetadata(
            servings: 4,
            prepTimeMinutes: 10,
            cookTimeMinutes: 15,
            difficulty: Difficulty.MEDIUM,
          ),
        ),
      );

      when(
        () => mockRecipesApi.createRecipe(
          createRecipeRequest: any(named: 'createRecipeRequest'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: testDetailResponse,
          statusCode: 201,
          requestOptions: RequestOptions(path: '/recipes'),
        ),
      );

      final result = await repository.createRecipe(request: request);

      expect(result.isOk, isTrue);
      final recipe = (result as Ok<RecipeDetail, AppFailure>).value;
      expect(recipe.summary.slug, equals('carbonara'));
      expect(recipe.defaultBranchName, equals('main'));
    });

    test(
      'returns Err wrapping AppFailure when API throws DioException',
      () async {
        final dioException = DioException(
          requestOptions: RequestOptions(path: '/recipes'),
          response: Response(
            statusCode: 400,
            requestOptions: RequestOptions(path: '/recipes'),
          ),
          error: const ValidationFailure([], 'Invalid recipe name'),
        );

        when(
          () => mockRecipesApi.createRecipe(
            createRecipeRequest: any(named: 'createRecipeRequest'),
          ),
        ).thenThrow(dioException);

        final result = await repository.createRecipe(
          request: CreateRecipeRequest(
            name: '',
            visibility: RecipeVisibility.PUBLIC,
            initialSnapshot: RecipeSnapshot(
              ingredients: [],
              steps: [],
              metadata: CookingMetadata(
                servings: 1,
                prepTimeMinutes: 5,
                cookTimeMinutes: 10,
                difficulty: Difficulty.EASY,
              ),
            ),
          ),
        );

        expect(result.isErr, isTrue);
        result.when(
          ok: (_) => fail('Expected Err'),
          err: (failure) {
            expect(failure, isA<ValidationFailure>());
          },
        );
      },
    );
  });

  group('RecipesRepository.listMyRecipes', () {
    test('returns Ok with CursorPage on success', () async {
      final pageResponse = RecipePageResponse(
        items: [
          RecipeSummaryResponse(
            id: 'rec-1',
            ownerId: 'usr-1',
            ownerHandle: 'oscar',
            name: 'Carbonara',
            slug: 'carbonara',
            visibility: RecipeVisibility.PUBLIC,
            defaultBranchId: 'br-1',
            createdAt: now,
          ),
        ],
        hasMore: false,
      );

      when(
        () => mockRecipesApi.listMyRecipes(
          cursor: any(named: 'cursor'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: pageResponse,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/recipes/mine'),
        ),
      );

      final result = await repository.listMyRecipes();

      expect(result.isOk, isTrue);
      final page = (result as Ok<CursorPage<RecipeSummary>, AppFailure>).value;
      expect(page.items.length, equals(1));
      expect(page.items.first.slug, equals('carbonara'));
      expect(page.hasMore, isFalse);
    });
  });

  group('RecipesRepository.getRecipe', () {
    test('returns Ok with RecipeDetail', () async {
      when(
        () => mockRecipesApi.getRecipe(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
        ),
      ).thenAnswer(
        (_) async => Response(
          data: testDetailResponse,
          statusCode: 200,
          requestOptions: RequestOptions(path: '/recipes/oscar/carbonara'),
        ),
      );

      final result = await repository.getRecipe(
        ownerHandle: 'oscar',
        recipeSlug: 'carbonara',
      );

      expect(result.isOk, isTrue);
      final recipe = (result as Ok<RecipeDetail, AppFailure>).value;
      expect(recipe.summary.ownerHandle, equals('oscar'));
    });
  });

  group('RecipesRepository.updateVisibility', () {
    test('calls updateRecipeVisibility with mapped enum', () async {
      when(
        () => mockRecipesApi.updateRecipeVisibility(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          updateVisibilityRequest: any(named: 'updateVisibilityRequest'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: testDetailResponse,
          statusCode: 200,
          requestOptions: RequestOptions(
            path: '/recipes/oscar/carbonara/visibility',
          ),
        ),
      );

      final result = await repository.updateVisibility(
        ownerHandle: 'oscar',
        recipeSlug: 'carbonara',
        isPublic: true,
      );

      expect(result.isOk, isTrue);
    });
  });

  group('RecipesRepository.deleteRecipe', () {
    test('calls deleteRecipe on API', () async {
      when(
        () => mockRecipesApi.deleteRecipe(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
        ),
      ).thenAnswer(
        (_) async => Response(
          statusCode: 204,
          requestOptions: RequestOptions(path: '/recipes/oscar/carbonara'),
        ),
      );

      final result = await repository.deleteRecipe(
        ownerHandle: 'oscar',
        recipeSlug: 'carbonara',
      );

      expect(result.isOk, isTrue);
    });
  });
}
