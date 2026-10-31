import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:mocktail/mocktail.dart';

class MockBranchesApi extends Mock implements BranchesApi {}

void main() {
  late MockBranchesApi mockBranchesApi;
  late BranchesRepository repository;

  final now = DateTime.utc(2026, 10, 31, 12, 0);

  final testBranchResponse = BranchResponse(
    id: 'br-1',
    recipeId: 'rec-1',
    name: 'exp/spicy',
    headCommitId: 'c-1',
    createdAt: now,
  );

  setUpAll(() {
    registerFallbackValue(
      CreateBranchRequest(name: 'dummy', sourceCommitId: 'dummy'),
    );
  });

  setUp(() {
    mockBranchesApi = MockBranchesApi();
    repository = BranchesRepository(branchesApi: mockBranchesApi);
  });

  group('BranchesRepository.listBranches', () {
    test('returns Ok with List of BranchView', () async {
      when(
        () => mockBranchesApi.listBranches(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
        ),
      ).thenAnswer(
        (_) async => Response(
          data: [testBranchResponse],
          statusCode: 200,
          requestOptions: RequestOptions(
            path: '/recipes/oscar/carbonara/branches',
          ),
        ),
      );

      final result = await repository.listBranches(
        ownerHandle: 'oscar',
        recipeSlug: 'carbonara',
      );

      expect(result.isOk, isTrue);
      final branches = (result as Ok<List<BranchView>, AppFailure>).value;
      expect(branches.length, equals(1));
      expect(branches.first.name, equals('exp/spicy'));
    });
  });

  group('BranchesRepository.createBranch', () {
    test('returns Ok with created BranchView', () async {
      final request = CreateBranchRequest(
        name: 'exp/spicy',
        sourceCommitId: 'c-1',
      );

      when(
        () => mockBranchesApi.createBranch(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          createBranchRequest: any(named: 'createBranchRequest'),
        ),
      ).thenAnswer(
        (_) async => Response(
          data: testBranchResponse,
          statusCode: 201,
          requestOptions: RequestOptions(
            path: '/recipes/oscar/carbonara/branches',
          ),
        ),
      );

      final result = await repository.createBranch(
        ownerHandle: 'oscar',
        recipeSlug: 'carbonara',
        request: request,
      );

      expect(result.isOk, isTrue);
      final branch = (result as Ok<BranchView, AppFailure>).value;
      expect(branch.name, equals('exp/spicy'));
    });
  });

  group('BranchesRepository.deleteBranch', () {
    test('calls deleteBranch on API', () async {
      when(
        () => mockBranchesApi.deleteBranch(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          name: 'exp/spicy',
        ),
      ).thenAnswer(
        (_) async => Response(
          statusCode: 204,
          requestOptions: RequestOptions(
            path: '/recipes/oscar/carbonara/branches/exp/spicy',
          ),
        ),
      );

      final result = await repository.deleteBranch(
        ownerHandle: 'oscar',
        recipeSlug: 'carbonara',
        branchName: 'exp/spicy',
      );

      expect(result.isOk, isTrue);
    });

    test('propagates AppFailure when deleting default branch fails', () async {
      final dioException = DioException(
        requestOptions: RequestOptions(
          path: '/recipes/oscar/carbonara/branches/main',
        ),
        response: Response(
          statusCode: 400,
          requestOptions: RequestOptions(
            path: '/recipes/oscar/carbonara/branches/main',
          ),
        ),
        error: const ConflictFailure('Cannot delete default branch'),
      );

      when(
        () => mockBranchesApi.deleteBranch(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara',
          name: 'main',
        ),
      ).thenThrow(dioException);

      final result = await repository.deleteBranch(
        ownerHandle: 'oscar',
        recipeSlug: 'carbonara',
        branchName: 'main',
      );

      expect(result.isErr, isTrue);
      result.when(
        ok: (_) => fail('Expected Err'),
        err: (err) {
          expect(err, isA<ConflictFailure>());
        },
      );
    });
  });
}
