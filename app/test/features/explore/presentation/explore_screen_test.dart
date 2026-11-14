import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/components/states/gg_empty_state.dart';
import 'package:gastrogit/design_system/components/states/gg_error_state.dart';
import 'package:gastrogit/design_system/components/states/gg_skeleton.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/explore/presentation/explore_screen.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/recipe_card.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/pump_app.dart';

class MockExploreRepository extends Mock implements ExploreRepository {}

void main() {
  late MockExploreRepository mockRepo;

  final recipeCarbonara = RecipeSummary(
    id: 'rec-1',
    ownerId: 'u1',
    ownerHandle: 'oscar',
    name: 'Carbonara Clásica',
    slug: 'carbonara-clasica',
    description: 'Auténtica carbonara romana',
    isPublic: true,
    createdAt: DateTime.utc(2026, 10, 20),
  );

  final recipeCacio = RecipeSummary(
    id: 'rec-2',
    ownerId: 'u2',
    ownerHandle: 'mario',
    name: 'Cacio e Pepe',
    slug: 'cacio-e-pepe',
    description: 'Pimienta y pecorino',
    isPublic: true,
    createdAt: DateTime.utc(2026, 10, 21),
  );

  final recipeAmatriciana = RecipeSummary(
    id: 'rec-3',
    ownerId: 'u3',
    ownerHandle: 'luigi',
    name: 'Amatriciana',
    slug: 'amatriciana',
    description: 'Salsa tradicional',
    isPublic: true,
    createdAt: DateTime.utc(2026, 10, 22),
  );

  setUp(() {
    mockRepo = MockExploreRepository();
  });

  group('ExploreScreen', () {
    testWidgets(
      'initial load renders skeleton while loading then recipe cards',
      (tester) async {
        final completer =
            Completer<Result<CursorPage<RecipeSummary>, AppFailure>>();
        when(
          () => mockRepo.exploreRecipes(
            query: any(named: 'query'),
            cursor: any(named: 'cursor'),
          ),
        ).thenAnswer((_) => completer.future);

        await tester.pumpGastro(
          const ExploreScreen(),
          overrides: [exploreRepositoryProvider.overrideWithValue(mockRepo)],
          settle: false,
        );

        // Skeleton should be visible before completion
        expect(find.byType(GgSkeletonList), findsOneWidget);

        // Complete fetch
        completer.complete(
          Ok(
            CursorPage(
              items: [recipeCarbonara, recipeCacio],
              nextCursor: null,
              hasMore: false,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppBar), findsNothing);
        expect(find.byType(GgSkeletonList), findsNothing);
        expect(find.text('Carbonara Clásica'), findsOneWidget);
        expect(find.text('Cacio e Pepe'), findsOneWidget);
        expect(find.byType(RecipeCard), findsNWidgets(2));
      },
    );

    testWidgets('typing in search field debounces and updates list', (
      tester,
    ) async {
      when(() => mockRepo.exploreRecipes(query: null, cursor: null)).thenAnswer(
        (_) async => Ok(
          CursorPage(
            items: [recipeCarbonara, recipeCacio],
            nextCursor: null,
            hasMore: false,
          ),
        ),
      );

      when(
        () => mockRepo.exploreRecipes(query: 'carbonara', cursor: null),
      ).thenAnswer(
        (_) async => Ok(
          CursorPage(
            items: [recipeCarbonara],
            nextCursor: null,
            hasMore: false,
          ),
        ),
      );

      await tester.pumpGastro(
        const ExploreScreen(),
        overrides: [exploreRepositoryProvider.overrideWithValue(mockRepo)],
      );

      expect(find.text('Cacio e Pepe'), findsOneWidget);

      // Enter search text
      await tester.enterText(find.byType(TextField), 'carbonara');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      verify(
        () => mockRepo.exploreRecipes(query: 'carbonara', cursor: null),
      ).called(1);
      expect(find.text('Carbonara Clásica'), findsOneWidget);
      expect(find.text('Cacio e Pepe'), findsNothing);
    });

    testWidgets(
      'empty search result shows GgEmptyState with Clear button that resets search',
      (tester) async {
        when(
          () => mockRepo.exploreRecipes(query: null, cursor: null),
        ).thenAnswer(
          (_) async => Ok(
            CursorPage(
              items: [recipeCarbonara],
              nextCursor: null,
              hasMore: false,
            ),
          ),
        );

        when(
          () => mockRepo.exploreRecipes(query: 'nonexistent', cursor: null),
        ).thenAnswer(
          (_) async =>
              const Ok(CursorPage(items: [], nextCursor: null, hasMore: false)),
        );

        await tester.pumpGastro(
          const ExploreScreen(),
          overrides: [exploreRepositoryProvider.overrideWithValue(mockRepo)],
        );

        // Search for nonexistent
        await tester.enterText(find.byType(TextField), 'nonexistent');
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(find.byType(GgEmptyState), findsOneWidget);
        expect(find.text('No matching dishes'), findsOneWidget);

        // Tap clear
        await tester.tap(find.text('Clear'));
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();

        expect(find.text('Carbonara Clásica'), findsOneWidget);
      },
    );

    testWidgets('empty feed with blank query shows explore empty state', (
      tester,
    ) async {
      when(() => mockRepo.exploreRecipes(query: null, cursor: null)).thenAnswer(
        (_) async =>
            const Ok(CursorPage(items: [], nextCursor: null, hasMore: false)),
      );

      await tester.pumpGastro(
        const ExploreScreen(),
        overrides: [exploreRepositoryProvider.overrideWithValue(mockRepo)],
      );

      expect(find.byType(GgEmptyState), findsOneWidget);
      expect(find.text('No recipes found'), findsOneWidget);
    });

    testWidgets('initial error shows GgErrorState with retry button', (
      tester,
    ) async {
      when(
        () => mockRepo.exploreRecipes(query: null, cursor: null),
      ).thenAnswer((_) async => const Err(NetworkFailure('Offline')));

      await tester.pumpGastro(
        const ExploreScreen(),
        overrides: [exploreRepositoryProvider.overrideWithValue(mockRepo)],
      );

      expect(find.byType(GgErrorState), findsOneWidget);

      when(() => mockRepo.exploreRecipes(query: null, cursor: null)).thenAnswer(
        (_) async => Ok(
          CursorPage(
            items: [recipeCarbonara],
            nextCursor: null,
            hasMore: false,
          ),
        ),
      );

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Carbonara Clásica'), findsOneWidget);
    });

    testWidgets('scrolling near bottom triggers loadNextPage', (tester) async {
      when(() => mockRepo.exploreRecipes(query: null, cursor: null)).thenAnswer(
        (_) async => Ok(
          CursorPage(
            items: [recipeCarbonara, recipeCacio],
            nextCursor: 'cursor_2',
            hasMore: true,
          ),
        ),
      );

      when(
        () => mockRepo.exploreRecipes(query: null, cursor: 'cursor_2'),
      ).thenAnswer(
        (_) async => Ok(
          CursorPage(
            items: [recipeAmatriciana],
            nextCursor: null,
            hasMore: false,
          ),
        ),
      );

      await tester.pumpGastro(
        const ExploreScreen(),
        overrides: [exploreRepositoryProvider.overrideWithValue(mockRepo)],
        size: const Size(400, 400),
      );

      expect(find.text('Carbonara Clásica'), findsOneWidget);

      // Scroll down
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();

      verify(
        () => mockRepo.exploreRecipes(query: null, cursor: 'cursor_2'),
      ).called(1);
      expect(find.text('Amatriciana'), findsOneWidget);
    });

    testWidgets(
      'pagination failure keeps existing items and shows compact error with retry',
      (tester) async {
        when(
          () => mockRepo.exploreRecipes(query: null, cursor: null),
        ).thenAnswer(
          (_) async => Ok(
            CursorPage(
              items: [recipeCarbonara, recipeCacio],
              nextCursor: 'cursor_2',
              hasMore: true,
            ),
          ),
        );

        when(
          () => mockRepo.exploreRecipes(query: null, cursor: 'cursor_2'),
        ).thenAnswer((_) async => const Err(NetworkFailure('Page 2 timeout')));

        await tester.pumpGastro(
          const ExploreScreen(),
          overrides: [exploreRepositoryProvider.overrideWithValue(mockRepo)],
          size: const Size(400, 400),
        );

        // Trigger pagination
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -600),
        );
        await tester.pumpAndSettle();

        // Original items still visible
        expect(find.text('Carbonara Clásica'), findsOneWidget);
        // Compact error state visible
        expect(find.byType(GgErrorState), findsOneWidget);

        // Retry pagination
        when(
          () => mockRepo.exploreRecipes(query: null, cursor: 'cursor_2'),
        ).thenAnswer(
          (_) async => Ok(
            CursorPage(
              items: [recipeAmatriciana],
              nextCursor: null,
              hasMore: false,
            ),
          ),
        );

        await tester.ensureVisible(find.text('Retry'));
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();

        expect(find.text('Amatriciana'), findsOneWidget);
      },
    );
  });
}
