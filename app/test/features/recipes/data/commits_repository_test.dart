import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_history_page.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:mocktail/mocktail.dart';

class MockCommitsApi extends Mock implements CommitsApi {}

void main() {
  late MockCommitsApi mockCommitsApi;
  late CommitsRepository repository;

  final now = DateTime.utc(2026, 10, 31, 12, 0);

  final testCommitDetail = CommitDetailResponse(
    id: 'c-1',
    recipeId: 'rec-1',
    authorId: 'usr-1',
    commitHash: 'hash123',
    message: 'Second iteration — Why: Better balance',
    snapshot: RecipeSnapshot(
      ingredients: [],
      steps: [],
      metadata: CookingMetadata(
        servings: 4,
        prepTimeMinutes: 10,
        cookTimeMinutes: 15,
        difficulty: Difficulty.MEDIUM,
      ),
    ),
    createdAt: now,
  );

  setUpAll(() {
    registerFallbackValue(
      CreateCommitRequest(
        expectedHeadCommitId: 'head-0',
        message: 'dummy',
        snapshot: RecipeSnapshot(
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
  });

  setUp(() {
    mockCommitsApi = MockCommitsApi();
    repository = CommitsRepository(commitsApi: mockCommitsApi);
  });

  group('CommitsRepository.createCommit', () {
    final request = CreateCommitRequest(
      expectedHeadCommitId: 'head-0',
      message: 'Second iteration — Why: Better balance',
      snapshot: RecipeSnapshot(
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

    test('calls createCommit when branchName is null', () async {
      when(
        () => mockCommitsApi.createCommit(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          createCommitRequest: any(named: 'createCommitRequest'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: testCommitDetail,
          statusCode: 201,
          requestOptions: RequestOptions(
            path: '/recipes/oscar/carbonara/commits',
          ),
        ),
      );

      final result = await repository.createCommit(
        ownerHandle: 'oscar',
        recipeSlug: 'carbonara',
        request: request,
      );

      expect(result.isOk, isTrue);
      final commit = (result as Ok<CommitDetail, AppFailure>).value;
      expect(commit.hash, equals('hash123'));
      expect(commit.headline, equals('Second iteration'));
      expect(commit.tastingNote, equals('Better balance'));

      verify(
        () => mockCommitsApi.createCommit(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          createCommitRequest: any(named: 'createCommitRequest'),
        ),
      ).called(1);
    });

    test('calls createCommitOnBranch when branchName is provided', () async {
      when(
        () => mockCommitsApi.createCommitOnBranch(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          branchName: 'exp/spicy',
          createCommitRequest: any(named: 'createCommitRequest'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: testCommitDetail,
          statusCode: 201,
          requestOptions: RequestOptions(
            path: '/recipes/oscar/carbonara/branches/exp/spicy/commits',
          ),
        ),
      );

      final result = await repository.createCommit(
        ownerHandle: 'oscar',
        recipeSlug: 'carbonara',
        request: request,
        branchName: 'exp/spicy',
      );

      expect(result.isOk, isTrue);

      verify(
        () => mockCommitsApi.createCommitOnBranch(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          branchName: 'exp/spicy',
          createCommitRequest: any(named: 'createCommitRequest'),
        ),
      ).called(1);
    });

    test('propagates NonFastForwardFailure on 409 conflict', () async {
      final dioException = DioException(
        requestOptions: RequestOptions(
          path: '/recipes/oscar/carbonara/commits',
        ),
        response: Response(
          statusCode: 409,
          requestOptions: RequestOptions(
            path: '/recipes/oscar/carbonara/commits',
          ),
        ),
        error: const NonFastForwardFailure('Branch head has moved'),
      );

      when(
        () => mockCommitsApi.createCommit(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          createCommitRequest: any(named: 'createCommitRequest'),
        ),
      ).thenThrow(dioException);

      final result = await repository.createCommit(
        ownerHandle: 'oscar',
        recipeSlug: 'carbonara',
        request: request,
      );

      expect(result.isErr, isTrue);
      result.when(
        ok: (_) => fail('Expected Err'),
        err: (err) {
          expect(err, isA<NonFastForwardFailure>());
        },
      );
    });
  });

  group('CommitsRepository.getCommit', () {
    test('fetches commit by hash', () async {
      when(
        () => mockCommitsApi.getCommit(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          commitRef: 'hash123',
        ),
      ).thenAnswer(
        (_) async => Response(
          data: testCommitDetail,
          statusCode: 200,
          requestOptions: RequestOptions(
            path: '/recipes/oscar/carbonara/commits/hash123',
          ),
        ),
      );

      final result = await repository.getCommit(
        ownerHandle: 'oscar',
        recipeSlug: 'carbonara',
        commitHash: 'hash123',
      );

      expect(result.isOk, isTrue);
      final commit = (result as Ok<CommitDetail, AppFailure>).value;
      expect(commit.hash, equals('hash123'));
    });
  });

  group('CommitsRepository.getRecipeHistory', () {
    test(
      'fetches history DAG segment and maps branches with laneIndex',
      () async {
        final historyResponse = CommitHistoryResponse(
          commits: [
            CommitSummaryResponse(
              id: 'c-1',
              recipeId: 'rec-1',
              authorId: 'usr-1',
              commitHash: 'hash1',
              message: 'First commit',
              createdAt: now,
            ),
          ],
          branches: [
            BranchResponse(
              id: 'b-1',
              recipeId: 'rec-1',
              name: 'main',
              headCommitId: 'c-1',
              createdAt: now,
            ),
          ],
          hasMore: false,
        );

        when(
          () => mockCommitsApi.getRecipeHistory(
            ownerHandle: 'oscar',
            recipeSlug: 'carbonara',
            branch: any(named: 'branch'),
            cursor: any(named: 'cursor'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer(
          (_) async => Response(
            data: historyResponse,
            statusCode: 200,
            requestOptions: RequestOptions(
              path: '/recipes/oscar/carbonara/history',
            ),
          ),
        );

        final result = await repository.getRecipeHistory(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
        );

        expect(result.isOk, isTrue);
        final history = (result as Ok<CommitHistoryPage, AppFailure>).value;
        expect(history.commits.length, equals(1));
        expect(history.branches.first.laneIndex, equals(0));
      },
    );
  });
}
