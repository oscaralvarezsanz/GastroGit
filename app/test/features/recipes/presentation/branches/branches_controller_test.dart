import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/presentation/branches/branches_controller.dart';
import 'package:gastrogit_api/gastrogit_api.dart';
import 'package:mocktail/mocktail.dart';

class MockBranchesRepository extends Mock implements BranchesRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      CreateBranchRequest(name: 'fallback', sourceCommitId: 'c1'),
    );
  });

  group('BranchesController', () {
    late MockBranchesRepository mockBranchesRepo;

    const mainBranch = BranchView(name: 'main', isDefault: true, laneIndex: 0);
    const expBranch = BranchView(
      name: 'exp/more-pepper',
      isDefault: false,
      laneIndex: 1,
    );

    setUp(() {
      mockBranchesRepo = MockBranchesRepository();
    });

    ProviderContainer createContainer() {
      final container = ProviderContainer(
        overrides: [
          branchesRepositoryProvider.overrideWithValue(mockBranchesRepo),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('build loads branches successfully from repository', () async {
      when(
        () => mockBranchesRepo.listBranches(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
        ),
      ).thenAnswer(
        (_) async => const Ok([mainBranch, expBranch]),
      );

      final container = createContainer();
      final state = await container.read(
        branchesControllerProvider('oscar', 'carbonara-clasica').future,
      );

      expect(state, equals([mainBranch, expBranch]));
    });

    test('createBranch calls repository and updates local list on success', () async {
      when(
        () => mockBranchesRepo.listBranches(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
        ),
      ).thenAnswer(
        (_) async => const Ok([mainBranch]),
      );

      const created = BranchView(
        name: 'exp/spicier',
        isDefault: false,
        laneIndex: 1,
      );

      when(
        () => mockBranchesRepo.createBranch(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          request: any(named: 'request'),
        ),
      ).thenAnswer((_) async => const Ok(created));

      final container = createContainer();
      final notifier = container.read(
        branchesControllerProvider('oscar', 'carbonara-clasica').notifier,
      );

      await container.read(
        branchesControllerProvider('oscar', 'carbonara-clasica').future,
      );

      final result = await notifier.createBranch(
        branchName: 'exp/spicier',
        sourceCommitId: 'c1a2b3d',
      );

      expect(result.isOk, isTrue);
      expect((result as Ok).value, equals(created));

      final updatedState = container.read(
        branchesControllerProvider('oscar', 'carbonara-clasica'),
      );
      expect(updatedState.value, equals([mainBranch, created]));
    });

    test('createBranch preserves state on conflict failure', () async {
      when(
        () => mockBranchesRepo.listBranches(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
        ),
      ).thenAnswer(
        (_) async => const Ok([mainBranch]),
      );

      when(
        () => mockBranchesRepo.createBranch(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          request: any(named: 'request'),
        ),
      ).thenAnswer(
        (_) async => const Err(
          ConflictFailure('Branch already exists'),
        ),
      );

      final container = createContainer();
      final notifier = container.read(
        branchesControllerProvider('oscar', 'carbonara-clasica').notifier,
      );

      await container.read(
        branchesControllerProvider('oscar', 'carbonara-clasica').future,
      );

      final result = await notifier.createBranch(
        branchName: 'exp/spicier',
        sourceCommitId: 'c1a2b3d',
      );

      expect(result.isErr, isTrue);
      expect((result as Err).error, isA<ConflictFailure>());

      final state = container.read(
        branchesControllerProvider('oscar', 'carbonara-clasica'),
      );
      expect(state.value, equals([mainBranch]));
    });

    test('deleteBranch removes non-default branch on success', () async {
      when(
        () => mockBranchesRepo.listBranches(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
        ),
      ).thenAnswer(
        (_) async => const Ok([mainBranch, expBranch]),
      );

      when(
        () => mockBranchesRepo.deleteBranch(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
          branchName: 'exp/more-pepper',
        ),
      ).thenAnswer((_) async => const Ok(null));

      final container = createContainer();
      final notifier = container.read(
        branchesControllerProvider('oscar', 'carbonara-clasica').notifier,
      );

      await container.read(
        branchesControllerProvider('oscar', 'carbonara-clasica').future,
      );

      final result = await notifier.deleteBranch(branchName: 'exp/more-pepper');

      expect(result.isOk, isTrue);

      final state = container.read(
        branchesControllerProvider('oscar', 'carbonara-clasica'),
      );
      expect(state.value, equals([mainBranch]));
    });

    test('deleteBranch rejects deleting default branch', () async {
      when(
        () => mockBranchesRepo.listBranches(
          ownerHandle: 'oscar',
          recipeSlug: 'carbonara-clasica',
        ),
      ).thenAnswer(
        (_) async => const Ok([mainBranch, expBranch]),
      );

      final container = createContainer();
      final notifier = container.read(
        branchesControllerProvider('oscar', 'carbonara-clasica').notifier,
      );

      await container.read(
        branchesControllerProvider('oscar', 'carbonara-clasica').future,
      );

      final result = await notifier.deleteBranch(branchName: 'main');

      expect(result.isErr, isTrue);
      expect((result as Err).error, isA<ValidationFailure>());
      verifyNever(
        () => mockBranchesRepo.deleteBranch(
          ownerHandle: any(named: 'ownerHandle'),
          recipeSlug: any(named: 'recipeSlug'),
          branchName: any(named: 'branchName'),
        ),
      );
    });
  });
}
