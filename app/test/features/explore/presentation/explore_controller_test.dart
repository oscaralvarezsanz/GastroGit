import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/explore/presentation/explore_controller.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:mocktail/mocktail.dart';

class MockExploreRepository extends Mock implements ExploreRepository {}

void main() {
  late MockExploreRepository mockRepo;
  late ProviderContainer container;

  final recipe1 = RecipeSummary(
    id: 'rec-1',
    ownerId: 'u1',
    ownerHandle: 'oscar',
    name: 'Carbonara Clásica',
    slug: 'carbonara-clasica',
    description: 'Roman carbonara',
    isPublic: true,
    createdAt: DateTime.utc(2026, 10, 20),
  );

  final recipe2 = RecipeSummary(
    id: 'rec-2',
    ownerId: 'u2',
    ownerHandle: 'chef_mario',
    name: 'Cacio e Pepe',
    slug: 'cacio-e-pepe',
    description: 'Simple and elegant',
    isPublic: true,
    createdAt: DateTime.utc(2026, 10, 21),
  );

  final recipe3 = RecipeSummary(
    id: 'rec-3',
    ownerId: 'u3',
    ownerHandle: 'chef_luigi',
    name: 'Amatriciana',
    slug: 'amatriciana',
    description: 'Traditional sauce',
    isPublic: true,
    createdAt: DateTime.utc(2026, 10, 22),
  );

  setUp(() {
    mockRepo = MockExploreRepository();
    container = ProviderContainer(
      overrides: [exploreRepositoryProvider.overrideWithValue(mockRepo)],
    );
  });

  tearDown(() {
    container.dispose();
  });

  group('ExploreController', () {
    test('initial build loads first page with empty query', () async {
      when(
        () => mockRepo.exploreRecipes(
          query: any(named: 'query'),
          cursor: any(named: 'cursor'),
        ),
      ).thenAnswer(
        (_) async => Ok(
          CursorPage(
            items: [recipe1, recipe2],
            nextCursor: 'cursor_p2',
            hasMore: true,
          ),
        ),
      );

      final state = await container.read(exploreControllerProvider.future);

      expect(state.query, '');
      expect(state.items, [recipe1, recipe2]);
      expect(state.nextCursor, 'cursor_p2');
      expect(state.hasMore, isTrue);
      expect(state.isLoadingMore, isFalse);
      expect(state.loadMoreFailure, isNull);
      verify(() => mockRepo.exploreRecipes(query: null)).called(1);
    });

    test(
      'setQuery resets pagination and loads dishes matching query',
      () async {
        when(
          () => mockRepo.exploreRecipes(
            query: any(named: 'query'),
            cursor: any(named: 'cursor'),
          ),
        ).thenAnswer(
          (_) async =>
              const Ok(CursorPage(items: [], nextCursor: null, hasMore: false)),
        );

        await container.read(exploreControllerProvider.future);

        when(
          () => mockRepo.exploreRecipes(query: 'carbonara', cursor: null),
        ).thenAnswer(
          (_) async => Ok(
            CursorPage(items: [recipe1], nextCursor: null, hasMore: false),
          ),
        );

        await container
            .read(exploreControllerProvider.notifier)
            .setQuery('carbonara');
        final state = container.read(exploreControllerProvider).value!;

        expect(state.query, 'carbonara');
        expect(state.items, [recipe1]);
        expect(state.hasMore, isFalse);
        verify(
          () => mockRepo.exploreRecipes(query: 'carbonara', cursor: null),
        ).called(1);
      },
    );

    test('refresh reloads current query from page 1', () async {
      when(
        () => mockRepo.exploreRecipes(
          query: any(named: 'query'),
          cursor: any(named: 'cursor'),
        ),
      ).thenAnswer(
        (_) async =>
            Ok(CursorPage(items: [recipe1], nextCursor: null, hasMore: false)),
      );

      await container.read(exploreControllerProvider.future);

      when(() => mockRepo.exploreRecipes(query: null, cursor: null)).thenAnswer(
        (_) async => Ok(
          CursorPage(
            items: [recipe1, recipe2],
            nextCursor: null,
            hasMore: false,
          ),
        ),
      );

      await container.read(exploreControllerProvider.notifier).refresh();
      final state = container.read(exploreControllerProvider).value!;

      expect(state.items, [recipe1, recipe2]);
      verify(
        () => mockRepo.exploreRecipes(query: null, cursor: null),
      ).called(2);
    });

    test(
      'loadNextPage appends items and updates nextCursor when hasMore is true',
      () async {
        when(
          () => mockRepo.exploreRecipes(query: null, cursor: null),
        ).thenAnswer(
          (_) async => Ok(
            CursorPage(items: [recipe1], nextCursor: 'cursor_2', hasMore: true),
          ),
        );

        await container.read(exploreControllerProvider.future);

        when(
          () => mockRepo.exploreRecipes(query: null, cursor: 'cursor_2'),
        ).thenAnswer(
          (_) async => Ok(
            CursorPage(
              items: [recipe2, recipe3],
              nextCursor: null,
              hasMore: false,
            ),
          ),
        );

        await container.read(exploreControllerProvider.notifier).loadNextPage();
        final state = container.read(exploreControllerProvider).value!;

        expect(state.items, [recipe1, recipe2, recipe3]);
        expect(state.nextCursor, isNull);
        expect(state.hasMore, isFalse);
        expect(state.isLoadingMore, isFalse);
      },
    );

    test('loadNextPage is no-op if hasMore is false', () async {
      when(() => mockRepo.exploreRecipes(query: null, cursor: null)).thenAnswer(
        (_) async =>
            Ok(CursorPage(items: [recipe1], nextCursor: null, hasMore: false)),
      );

      await container.read(exploreControllerProvider.future);
      verify(
        () => mockRepo.exploreRecipes(query: null, cursor: null),
      ).called(1);

      await container.read(exploreControllerProvider.notifier).loadNextPage();

      verifyNoMoreInteractions(mockRepo);
    });

    test(
      'loadNextPage handles failure by preserving existing items and setting loadMoreFailure',
      () async {
        when(
          () => mockRepo.exploreRecipes(query: null, cursor: null),
        ).thenAnswer(
          (_) async => Ok(
            CursorPage(items: [recipe1], nextCursor: 'cursor_2', hasMore: true),
          ),
        );

        await container.read(exploreControllerProvider.future);

        when(
          () => mockRepo.exploreRecipes(query: null, cursor: 'cursor_2'),
        ).thenAnswer((_) async => const Err(NetworkFailure('Connection lost')));

        await container.read(exploreControllerProvider.notifier).loadNextPage();
        final state = container.read(exploreControllerProvider).value!;

        expect(state.items, [recipe1]);
        expect(state.nextCursor, 'cursor_2');
        expect(state.hasMore, isTrue);
        expect(state.isLoadingMore, isFalse);
        expect(state.loadMoreFailure, isA<NetworkFailure>());
      },
    );
  });
}
