import 'package:flutter/material.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
import 'package:gastrogit/features/auth/domain/auth_state.dart';
import 'package:gastrogit/features/auth/domain/authenticated_user.dart';
import 'package:gastrogit/features/auth/presentation/auth_controller.dart';
import 'package:gastrogit/features/explore/data/explore_repository.dart';
import 'package:gastrogit/features/profile/data/profile_repository.dart';
import 'package:gastrogit/features/profile/domain/chef_profile.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_history_page.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/domain/services/culinary_snapshot_comparator.dart';
import 'package:gastrogit_api/gastrogit_api.dart'
    show CreateRecipeRequest, CreateBranchRequest, CreateCommitRequest;

final testChefOscar = AuthenticatedUser(
  id: 'usr-1',
  handle: 'oscar',
  displayName: 'Chef Oscar',
  createdAt: DateTime.utc(2026, 1, 1),
);

final carbonaraSummary = RecipeSummary(
  id: 'rec-1',
  ownerId: 'usr-1',
  ownerHandle: 'oscar',
  name: 'Carbonara Clásica',
  slug: 'carbonara-clasica',
  description: 'Authentic Roman Carbonara',
  isPublic: true,
  createdAt: DateTime.utc(2026, 1, 1),
);

final cacioSummary = RecipeSummary(
  id: 'rec-2',
  ownerId: 'usr-2',
  ownerHandle: 'mario',
  name: 'Cacio e Pepe',
  slug: 'cacio-e-pepe',
  description: 'Pecorino Romano and black pepper',
  isPublic: true,
  createdAt: DateTime.utc(2026, 1, 2),
);

const spaghettiIng = IngredientView(
  slug: 'spaghetti',
  name: 'Spaghetti',
  quantity: QuantityView(amount: 320, unitCode: 'g'),
  anchor: true,
);

const guancialeIng = IngredientView(
  slug: 'guanciale',
  name: 'Guanciale',
  quantity: QuantityView(amount: 150, unitCode: 'g'),
);

const pecorinoIng = IngredientView(
  slug: 'pecorino-romano',
  name: 'Pecorino Romano',
  quantity: QuantityView(amount: 80, unitCode: 'g'),
);

const step1 = StepView(
  id: 'step-1',
  number: 1,
  instruction: 'Crisp @Guanciale · 150 g slowly in a pan until golden.',
  durationSeconds: 480,
  temperature: TemperatureView(degrees: 160, unit: TemperatureUnitView.c),
);

const step2 = StepView(
  id: 'step-2',
  number: 2,
  instruction: 'Boil @Spaghetti · 320 g in salted water for ⏱ 8 min until al dente.',
  durationSeconds: 480,
  temperature: TemperatureView(degrees: 100, unit: TemperatureUnitView.c),
);

const carbonaraSnapshot = RecipeSnapshotView(
  ingredients: [spaghettiIng, guancialeIng, pecorinoIng],
  steps: [step1, step2],
  metadata: CookingMetadataView(
    servings: 4,
    prepTimeMinutes: 15,
    cookTimeMinutes: 15,
    difficulty: 'medium',
  ),
);

final commitView1 = CommitView(
  hash: 'a3f8a80123456789abcdef0123456789abcdef01',
  message: 'feat: authentic Roman carbonara\n\nTraditional preparation without cream',
  authorHandle: 'oscar',
  createdAt: DateTime.utc(2026, 1, 1),
);

final carbonaraDetail = RecipeDetail(
  summary: carbonaraSummary,
  defaultBranchName: 'main',
  headCommit: commitView1,
);

final carbonaraCommitDetail = CommitDetail(
  id: 'cmt-1',
  recipeId: 'rec-1',
  authorId: 'usr-1',
  hash: 'a3f8a80123456789abcdef0123456789abcdef01',
  rawMessage: 'feat: authentic Roman carbonara\n\nTraditional preparation without cream',
  headline: 'feat: authentic Roman carbonara',
  tastingNote: 'Traditional preparation without cream',
  snapshot: carbonaraSnapshot,
  createdAt: DateTime.utc(2026, 1, 1),
);

const branchMain = BranchView(name: 'main', isDefault: true, laneIndex: 0);
const branchSpicier = BranchView(name: 'exp/spicier', isDefault: false, laneIndex: 1);

final carbonaraHistoryPage = CommitHistoryPage(
  commits: [
    CommitSummaryItem(
      id: 'cmt-1',
      hash: 'a3f8a80123456789abcdef0123456789abcdef01',
      message: 'feat: authentic Roman carbonara',
      headline: 'feat: authentic Roman carbonara',
      tastingNote: 'Traditional preparation without cream',
      authorHandle: 'oscar',
      createdAt: DateTime.utc(2026, 1, 1),
    ),
  ],
  branches: const [branchMain, branchSpicier],
  hasMore: false,
);

final sampleCulinaryDiff = CulinaryVisualDiff(
  ingredientShifts: [
    IngredientShift.quantityChanged(
      before: guancialeIng,
      after: guancialeIng.copyWith(quantity: const QuantityView(amount: 180, unitCode: 'g')),
      deltaPercent: 20.0,
    ),
  ],
  techniqueDeltas: [
    TechniqueDelta.modified(
      stepId: 'step-1',
      stepNumber: 1,
      badges: const [
        TempDelta(
          TemperatureView(degrees: 160, unit: TemperatureUnitView.c),
          TemperatureView(degrees: 150, unit: TemperatureUnitView.c),
        ),
      ],
    ),
  ],
);

class FakeExploreRepository implements ExploreRepository {
  List<RecipeSummary> items = [carbonaraSummary, cacioSummary];

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> exploreRecipes({
    String? query,
    String? cursor,
    int? limit,
  }) async {
    final filtered = query == null || query.isEmpty
        ? items
        : items.where((r) => r.name.toLowerCase().contains(query.toLowerCase())).toList();
    return Ok(CursorPage(items: filtered, nextCursor: null, hasMore: false));
  }
}

class FakeRecipesRepository implements RecipesRepository {
  List<RecipeSummary> myRecipes = [carbonaraSummary];
  RecipeDetail detail = carbonaraDetail;

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listMyRecipes({
    String? cursor,
    int? limit,
  }) async => Ok(CursorPage(items: myRecipes, nextCursor: null, hasMore: false));

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listUserRecipes({
    required String ownerHandle,
    String? cursor,
    int? limit,
  }) async => Ok(CursorPage(items: myRecipes, nextCursor: null, hasMore: false));

  @override
  Future<Result<RecipeDetail, AppFailure>> getRecipe({
    required String ownerHandle,
    required String recipeSlug,
  }) async => Ok(detail);

  @override
  Future<Result<RecipeDetail, AppFailure>> createRecipe({
    CreateRecipeRequest? request,
    String? name,
    String? description,
    bool? isPublic,
    String? initialCommitMessage,
    RecipeSnapshotView? initialSnapshot,
  }) async => Ok(detail);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeBranchesRepository implements BranchesRepository {
  List<BranchView> branches = [branchMain, branchSpicier];

  @override
  Future<Result<List<BranchView>, AppFailure>> listBranches({
    required String ownerHandle,
    required String recipeSlug,
  }) async => Ok(branches);

  @override
  Future<Result<BranchView, AppFailure>> createBranch({
    required String ownerHandle,
    required String recipeSlug,
    CreateBranchRequest? request,
    String? branchName,
    String? sourceCommitId,
  }) async {
    final effectiveName = branchName ?? request?.name ?? 'unnamed';
    final created = BranchView(name: effectiveName, isDefault: false, laneIndex: branches.length);
    branches.add(created);
    return Ok(created);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeCommitsRepository implements CommitsRepository {
  CommitDetail detail = carbonaraCommitDetail;
  CommitHistoryPage history = carbonaraHistoryPage;

  @override
  Future<Result<CommitDetail, AppFailure>> getCommit({
    required String ownerHandle,
    required String recipeSlug,
    required String commitHash,
  }) async => Ok(detail);

  @override
  Future<Result<CommitHistoryPage, AppFailure>> getRecipeHistory({
    required String ownerHandle,
    required String recipeSlug,
    String? branch,
    String? cursor,
    int? limit,
  }) async => Ok(history);

  @override
  Future<Result<CommitHistoryPage, AppFailure>> listHistory({
    required String ownerHandle,
    required String recipeSlug,
    String? cursor,
    int? limit,
  }) async => Ok(history);

  @override
  Future<Result<CommitDetail, AppFailure>> createCommit({
    required String ownerHandle,
    required String recipeSlug,
    CreateCommitRequest? request,
    String? expectedHeadCommitId,
    String? message,
    RecipeSnapshotView? snapshot,
    String? branchName,
  }) async => Ok(detail);

  @override
  Future<Result<CommitDetail, AppFailure>> recordIteration({
    required String ownerHandle,
    required String recipeSlug,
    required String branchName,
    required String expectedHeadHash,
    required RecipeSnapshotView snapshot,
    required String whatChanged,
    String? whyOrTastingNote,
  }) async => Ok(detail);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeProfileRepository implements ProfileRepository {
  @override
  Future<Result<ChefProfile, AppFailure>> getMyProfile() async => Ok(
    ChefProfile(
      id: 'usr-1',
      handle: 'oscar',
      displayName: 'Chef Oscar',
      createdAt: DateTime.utc(2026, 1, 1),
    ),
  );

  @override
  Future<Result<ChefProfile, AppFailure>> getPublicProfile(String handle) async => Ok(
    ChefProfile(
      id: 'usr-2',
      handle: handle,
      displayName: 'Chef $handle',
      createdAt: DateTime.utc(2026, 1, 1),
    ),
  );

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listMyRecipes({
    String? cursor,
    int? limit,
  }) async => Ok(CursorPage(items: [carbonaraSummary], nextCursor: null, hasMore: false));

  @override
  Future<Result<CursorPage<RecipeSummary>, AppFailure>> listUserRecipes({
    required String ownerHandle,
    String? cursor,
    int? limit,
  }) async => Ok(CursorPage(items: [carbonaraSummary], nextCursor: null, hasMore: false));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FixedAuthController extends AuthController {
  FixedAuthController(this._initialState);
  final AuthState _initialState;

  @override
  AuthState build() => _initialState;
}
