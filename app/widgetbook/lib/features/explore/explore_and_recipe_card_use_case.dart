import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/explore/presentation/explore_screen.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/my_recipes_screen.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final _sampleRecipe = RecipeSummary(
  id: 'rec-1',
  ownerId: 'u1',
  ownerHandle: 'oscar',
  name: 'Carbonara Clásica',
  slug: 'carbonara-clasica',
  description: 'Auténtica carbonara romana con guanciale y pecorino romano.',
  isPublic: true,
  createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
);

final _samplePrivateRecipe = RecipeSummary(
  id: 'rec-2',
  ownerId: 'u1',
  ownerHandle: 'oscar',
  name: 'Cacio e Pepe Secreto',
  slug: 'cacio-e-pepe-secreto',
  description: 'Técnica perfeccionada durante años.',
  isPublic: false,
  createdAt: DateTime.now().subtract(const Duration(hours: 3)),
);

class _FakeExploreRepository implements ExploreRepository {
  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> exploreRecipes({
    String? query,
    String? cursor,
    int? limit,
  }) async {
    return Ok(
      CursorPage(
        items: [_sampleRecipe, _samplePrivateRecipe],
        nextCursor: null,
        hasMore: false,
      ),
    );
  }
}

class _FakeRecipesRepository implements RecipesRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #listMyRecipes) {
      return Future.value(
        Ok(
          CursorPage(
            items: [_sampleRecipe, _samplePrivateRecipe],
            nextCursor: null,
            hasMore: false,
          ),
        ),
      );
    }
    return super.noSuchMethod(invocation);
  }
}

@widgetbook.UseCase(
  name: 'RecipeCard',
  type: RecipeCard,
  path: '[Features]/Explore',
)
Widget recipeCardUseCase(BuildContext context) {
  final showVisibility = context.knobs.boolean(
    label: 'Show Visibility',
    initialValue: false,
  );
  final isPublic = context.knobs.boolean(
    label: 'Is Public',
    initialValue: true,
  );

  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 450),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: RecipeCard(
          recipe: isPublic ? _sampleRecipe : _samplePrivateRecipe,
          showVisibility: showVisibility,
        ),
      ),
    ),
  );
}

@widgetbook.UseCase(
  name: 'ExploreScreen',
  type: ExploreScreen,
  path: '[Features]/Explore',
)
Widget exploreScreenUseCase(BuildContext context) {
  return ProviderScope(
    overrides: [
      exploreRepositoryProvider.overrideWithValue(_FakeExploreRepository()),
    ],
    child: const ExploreScreen(),
  );
}

@widgetbook.UseCase(
  name: 'MyRecipesScreen',
  type: MyRecipesScreen,
  path: '[Features]/Recipes',
)
Widget myRecipesScreenUseCase(BuildContext context) {
  return ProviderScope(
    overrides: [
      recipesRepositoryProvider.overrideWithValue(_FakeRecipesRepository()),
    ],
    child: const MyRecipesScreen(),
  );
}
