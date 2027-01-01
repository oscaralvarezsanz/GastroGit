import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:mocktail/mocktail.dart';

class MockExploreApi extends Mock implements ExploreApi {}

void main() {
  late MockExploreApi mockExploreApi;
  late ExploreRepository repository;

  final now = DateTime.utc(2026, 10, 31, 12, 0);

  setUp(() {
    mockExploreApi = MockExploreApi();
    repository = ExploreRepository(exploreApi: mockExploreApi);
  });

  group('ExploreRepository.exploreRecipes', () {
    test(
      'returns Ok with CursorPage of RecipeSummary including media',
      () async {
        final pageResponse = RecipePageResponse(
          items: [
            RecipeSummaryResponse(
              id: 'rec-1',
              ownerId: 'usr-1',
              ownerHandle: 'oscar',
              ownerAvatar: MediaRef(
                mediaId: 'avatar-1',
                url: 'https://cdn.example.com/avatar.webp',
              ),
              name: 'Carbonara',
              slug: 'carbonara',
              visibility: RecipeVisibility.PUBLIC,
              defaultBranchId: 'br-1',
              coverPhoto: MediaRef(
                mediaId: 'cover-1',
                url: 'https://cdn.example.com/cover.webp',
                altText: 'Creamy Roman carbonara',
              ),
              createdAt: now,
            ),
          ],
          hasMore: false,
        );

        when(
          () => mockExploreApi.exploreRecipes(
            q: any(named: 'q'),
            cursor: any(named: 'cursor'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer(
          (_) async => Response(
            data: pageResponse,
            statusCode: 200,
            requestOptions: RequestOptions(path: '/recipes/explore'),
          ),
        );

        final result = await repository.exploreRecipes(query: 'pasta');

        expect(result.isOk, isTrue);
        final page =
            (result as Ok<CursorPage<RecipeSummary>, AppFailure>).value;
        expect(page.items.length, equals(1));
        expect(page.items.first.slug, equals('carbonara'));
        expect(page.items.first.ownerAvatar?.mediaId, equals('avatar-1'));
        expect(
          page.items.first.ownerAvatar?.url,
          equals('https://cdn.example.com/avatar.webp'),
        );
        expect(page.items.first.coverPhoto?.mediaId, equals('cover-1'));
        expect(
          page.items.first.coverPhoto?.altText,
          equals('Creamy Roman carbonara'),
        );
        expect(page.hasMore, isFalse);
      },
    );

    test('propagates AppFailure when API throws', () async {
      when(
        () => mockExploreApi.exploreRecipes(
          q: any(named: 'q'),
          cursor: any(named: 'cursor'),
          limit: any(named: 'limit'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/recipes/explore'),
          response: Response(
            statusCode: 500,
            requestOptions: RequestOptions(path: '/recipes/explore'),
          ),
        ),
      );

      final result = await repository.exploreRecipes();
      expect(result.isErr, isTrue);
    });
  });
}
