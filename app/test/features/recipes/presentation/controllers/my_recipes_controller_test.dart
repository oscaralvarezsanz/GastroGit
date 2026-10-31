import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/controllers/my_recipes_controller.dart';
import 'package:mocktail/mocktail.dart';

class MockRecipesRepository extends Mock implements RecipesRepository {}

void main() {
  late MockRecipesRepository mockRepo;
  late ProviderContainer container;

  final recipePublic1 = RecipeSummary(
    id: 'rec-1',
    ownerId: 'u1',
    ownerHandle: 'oscar',
    name: 'Carbonara Clásica',
    slug: 'carbonara-clasica',
    description: 'Public dish',
    isPublic: true,
    createdAt: DateTime.utc(2026, 10, 20),
  );

  final recipePrivate1 = RecipeSummary(
    id: 'rec-2',
    ownerId: 'u1',
    ownerHandle: 'oscar',
    name: 'Salsa Secreta',
    slug: 'salsa-secreta',
    description: 'Private dish',
    isPublic: false,
    createdAt: DateTime.utc(2026, 10, 21),
  );

  final recipePublic2 = RecipeSummary(
    id: 'rec-3',
    ownerId: 'u1',
    ownerHandle: 'oscar',
    name: 'Pizza Margherita',
    slug: 'pizza-margherita',
    description: 'Public pizza',
    isPublic: true,
    createdAt: DateTime.utc(2026, 10, 22),
  );

  setUp(() {
    mockRepo = MockRecipesRepository();
    container = ProviderContainer(
      overrides: [recipesRepositoryProvider.overrideWithValue(mockRepo)],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('MyRecipesController', () {
    test('initial build loads first page of user recipes', () async {
      when(
        () => mockRepo.listMyRecipes(cursor: any(named: 'cursor')),
      ).thenAnswer(
        (_) async => Ok(
          CursorPage(
            items: [recipePublic1, recipePrivate1],
            nextCursor: 'cursor_2',
            hasMore: true,
          ),
        ),
      );

      final state = await container.read(myRecipesControllerProvider.future);

      expect(state.items, [recipePublic1, recipePrivate1]);
      expect(state.nextCursor, 'cursor_2');
      expect(state.hasMore, isTrue);
      expect(state.filter, RecipeVisibilityFilter.all);
      expect(state.allCount, 2);
      expect(state.publicCount, 1);
      expect(state.privateCount, 1);
      expect(state.filteredItems, [recipePublic1, recipePrivate1]);
      verify(() => mockRepo.listMyRecipes(cursor: null)).called(1);
    });

    test(
      'setFilter updates visibility filter and partitions filteredItems',
      () async {
        when(() => mockRepo.listMyRecipes(cursor: null)).thenAnswer(
          (_) async => Ok(
            CursorPage(
              items: [recipePublic1, recipePrivate1],
              nextCursor: null,
              hasMore: false,
            ),
          ),
        );

        await container.read(myRecipesControllerProvider.future);

        // Filter to Public only
        container
            .read(myRecipesControllerProvider.notifier)
            .setFilter(RecipeVisibilityFilter.publicOnly);
        var state = container.read(myRecipesControllerProvider).value!;
        expect(state.filter, RecipeVisibilityFilter.publicOnly);
        expect(state.filteredItems, [recipePublic1]);

        // Filter to Private only
        container
            .read(myRecipesControllerProvider.notifier)
            .setFilter(RecipeVisibilityFilter.privateOnly);
        state = container.read(myRecipesControllerProvider).value!;
        expect(state.filter, RecipeVisibilityFilter.privateOnly);
        expect(state.filteredItems, [recipePrivate1]);

        // Filter back to All
        container
            .read(myRecipesControllerProvider.notifier)
            .setFilter(RecipeVisibilityFilter.all);
        state = container.read(myRecipesControllerProvider).value!;
        expect(state.filter, RecipeVisibilityFilter.all);
        expect(state.filteredItems, [recipePublic1, recipePrivate1]);
      },
    );

    test('refresh reloads page 1 while preserving active filter', () async {
      when(() => mockRepo.listMyRecipes(cursor: null)).thenAnswer(
        (_) async => Ok(
          CursorPage(items: [recipePublic1], nextCursor: null, hasMore: false),
        ),
      );

      await container.read(myRecipesControllerProvider.future);
      container
          .read(myRecipesControllerProvider.notifier)
          .setFilter(RecipeVisibilityFilter.privateOnly);

      when(() => mockRepo.listMyRecipes(cursor: null)).thenAnswer(
        (_) async => Ok(
          CursorPage(
            items: [recipePublic1, recipePrivate1],
            nextCursor: null,
            hasMore: false,
          ),
        ),
      );

      await container.read(myRecipesControllerProvider.notifier).refresh();
      final state = container.read(myRecipesControllerProvider).value!;

      expect(state.items, [recipePublic1, recipePrivate1]);
      expect(state.filter, RecipeVisibilityFilter.privateOnly);
      expect(state.filteredItems, [recipePrivate1]);
      verify(() => mockRepo.listMyRecipes(cursor: null)).called(2);
    });

    test('loadNextPage appends items and handles error gracefully', () async {
      when(() => mockRepo.listMyRecipes(cursor: null)).thenAnswer(
        (_) async => Ok(
          CursorPage(
            items: [recipePublic1],
            nextCursor: 'cursor_2',
            hasMore: true,
          ),
        ),
      );

      await container.read(myRecipesControllerProvider.future);

      // Failure on page 2
      when(
        () => mockRepo.listMyRecipes(cursor: 'cursor_2'),
      ).thenAnswer((_) async => const Err(NetworkFailure('Failed page 2')));

      await container.read(myRecipesControllerProvider.notifier).loadNextPage();
      var state = container.read(myRecipesControllerProvider).value!;

      expect(state.items, [recipePublic1]);
      expect(state.nextCursor, 'cursor_2');
      expect(state.hasMore, isTrue);
      expect(state.loadMoreFailure, isA<NetworkFailure>());

      // Retry page 2 success
      when(() => mockRepo.listMyRecipes(cursor: 'cursor_2')).thenAnswer(
        (_) async => Ok(
          CursorPage(items: [recipePublic2], nextCursor: null, hasMore: false),
        ),
      );

      await container.read(myRecipesControllerProvider.notifier).loadNextPage();
      state = container.read(myRecipesControllerProvider).value!;

      expect(state.items, [recipePublic1, recipePublic2]);
      expect(state.nextCursor, isNull);
      expect(state.hasMore, isFalse);
      expect(state.loadMoreFailure, isNull);
    });
  });
}
