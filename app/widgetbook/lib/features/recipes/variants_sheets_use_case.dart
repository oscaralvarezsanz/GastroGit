import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/presentation/branches/create_variant_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/branches/variant_switcher_sheet.dart';
import 'package:mocktail/mocktail.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

class _MockBranchesRepo extends Mock implements BranchesRepository {}

const _sampleBranches = [
  BranchView(name: 'main', isDefault: true, laneIndex: 0),
  BranchView(name: 'exp/more-pepper', isDefault: false, laneIndex: 1),
  BranchView(name: 'exp/grana-padano-40', isDefault: false, laneIndex: 2),
];

@widgetbook.UseCase(
  name: 'VariantSwitcherSheet - Owner',
  type: VariantSwitcherSheet,
  path: '[Features]/Recipes',
)
Widget variantSwitcherSheetOwnerUseCase(BuildContext context) {
  final mockRepo = _MockBranchesRepo();
  when(
    () => mockRepo.listBranches(
      ownerHandle: any(named: 'ownerHandle'),
      recipeSlug: any(named: 'recipeSlug'),
    ),
  ).thenAnswer((_) async => const Ok(_sampleBranches));

  return ProviderScope(
    overrides: [branchesRepositoryProvider.overrideWithValue(mockRepo)],
    child: Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: const VariantSwitcherSheet(
            owner: 'oscar',
            slug: 'carbonara-clasica',
            activeBranch: _sampleBranches[0],
            isOwner: true,
            currentCommitHash: 'a3f8a80',
          ),
        ),
      ),
    ),
  );
}

@widgetbook.UseCase(
  name: 'VariantSwitcherSheet - Guest',
  type: VariantSwitcherSheet,
  path: '[Features]/Recipes',
)
Widget variantSwitcherSheetGuestUseCase(BuildContext context) {
  final mockRepo = _MockBranchesRepo();
  when(
    () => mockRepo.listBranches(
      ownerHandle: any(named: 'ownerHandle'),
      recipeSlug: any(named: 'recipeSlug'),
    ),
  ).thenAnswer((_) async => const Ok(_sampleBranches));

  return ProviderScope(
    overrides: [branchesRepositoryProvider.overrideWithValue(mockRepo)],
    child: Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: const VariantSwitcherSheet(
            owner: 'oscar',
            slug: 'carbonara-clasica',
            activeBranch: _sampleBranches[0],
            isOwner: false,
            currentCommitHash: 'a3f8a80',
          ),
        ),
      ),
    ),
  );
}

@widgetbook.UseCase(
  name: 'CreateVariantSheet',
  type: CreateVariantSheet,
  path: '[Features]/Recipes',
)
Widget createVariantSheetUseCase(BuildContext context) {
  final mockRepo = _MockBranchesRepo();
  when(
    () => mockRepo.listBranches(
      ownerHandle: any(named: 'ownerHandle'),
      recipeSlug: any(named: 'recipeSlug'),
    ),
  ).thenAnswer((_) async => const Ok(_sampleBranches));

  return ProviderScope(
    overrides: [branchesRepositoryProvider.overrideWithValue(mockRepo)],
    child: Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: const CreateVariantSheet(
            owner: 'oscar',
            slug: 'carbonara-clasica',
            sourceCommitId: 'a3f8a80123456789',
            sourceBranchName: 'main',
          ),
        ),
      ),
    ),
  );
}
