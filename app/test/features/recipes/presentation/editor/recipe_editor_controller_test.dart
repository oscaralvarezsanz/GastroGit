import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/errors/app_failure_l10n.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/media/media_purpose_type.dart';
import 'package:gastrogit/core/media/media_upload_service.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/features/recipes/data/branches_repository.dart';
import 'package:gastrogit/features/recipes/data/commits_repository.dart';
import 'package:gastrogit/features/recipes/data/recipes_repository.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_args.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_state.dart';
import 'package:gastrogit/features/recipes/presentation/editor/recipe_editor_controller.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

class _FakeRecipesRepo implements RecipesRepository {
  late RecipeDetail recipeDetail;

  @override
  Future<Result<RecipeDetail, AppFailure>> getRecipe({
    required String ownerHandle,
    required String recipeSlug,
  }) async {
    return Ok(recipeDetail);
  }

  @override
  Future<Result<RecipeDetail, AppFailure>> createRecipe({
    CreateRecipeRequest? request,
    String? name,
    String? description,
    bool? isPublic,
    String? initialCommitMessage,
    RecipeSnapshotView? initialSnapshot,
  }) async {
    return Ok(recipeDetail);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBranchesRepo implements BranchesRepository {
  List<BranchView> branches = const [
    BranchView(name: 'main', isDefault: true, laneIndex: 0),
  ];
  String? createdBranchName;
  String? lastSourceCommitId;

  @override
  Future<Result<List<BranchView>, AppFailure>> listBranches({
    required String ownerHandle,
    required String recipeSlug,
  }) async {
    return Ok(branches);
  }

  @override
  Future<Result<BranchView, AppFailure>> createBranch({
    required String ownerHandle,
    required String recipeSlug,
    CreateBranchRequest? request,
    String? branchName,
    String? sourceCommitId,
  }) async {
    createdBranchName = branchName ?? request?.name;
    lastSourceCommitId = sourceCommitId ?? request?.sourceCommitId;
    return Ok(
      BranchView(name: createdBranchName!, isDefault: false, laneIndex: 1),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCommitsRepo implements CommitsRepository {
  late CommitDetail commitDetail;
  bool shouldFailWithConflict = false;
  String? lastExpectedHeadId;
  String? lastBranchName;

  @override
  Future<Result<CommitDetail, AppFailure>> getCommit({
    required String ownerHandle,
    required String recipeSlug,
    required String commitHash,
  }) async {
    return Ok(commitDetail);
  }

  @override
  Future<Result<CommitDetail, AppFailure>> createCommit({
    required String ownerHandle,
    required String recipeSlug,
    CreateCommitRequest? request,
    String? expectedHeadCommitId,
    String? message,
    RecipeSnapshotView? snapshot,
    String? branchName,
  }) async {
    lastExpectedHeadId = expectedHeadCommitId ?? request?.expectedHeadCommitId;
    lastBranchName = branchName;
    lastSnapshot = snapshot;
    if (shouldFailWithConflict) {
      return const Err(NonFastForwardFailure('Branch head has moved'));
    }
    return Ok(commitDetail);
  }

  RecipeSnapshotView? lastSnapshot;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeMediaUploadService implements MediaUploadService {
  int uploadCalls = 0;
  Future<Result<MediaUploadResult, AppFailure>> Function(
    Uint8List sourceBytes,
    MediaPurposeType purpose,
    void Function(double progress)? onProgress,
  )?
  handler;

  @override
  Future<Result<MediaUploadResult, AppFailure>> uploadBytes({
    required Uint8List sourceBytes,
    required MediaPurposeType purpose,
    void Function(double progress)? onProgress,
  }) async {
    uploadCalls++;
    if (handler != null) {
      return handler!(sourceBytes, purpose, onProgress);
    }
    onProgress?.call(0.5);
    onProgress?.call(1.0);
    return Ok(
      MediaUploadResult(
        mediaId: 'uploaded-$uploadCalls',
        sha256: 'sha-$uploadCalls',
        width: 1200,
        height: 800,
        url: 'https://cdn.example.com/uploaded-$uploadCalls.webp',
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('RecipeEditorController', () {
    const ing1 = IngredientView(
      slug: 'guanciale',
      name: 'Guanciale',
      quantity: QuantityView(amount: 150, unitCode: 'g'),
      anchor: true,
    );

    const ing2 = IngredientView(
      slug: 'pecorino',
      name: 'Pecorino Romano',
      quantity: QuantityView(amount: 50, unitCode: 'g'),
      anchor: false,
    );

    const step1 = StepView(
      id: 'step-1',
      number: 1,
      instruction: 'Cut @guanciale into strips.',
    );

    const step2 = StepView(
      id: 'step-2',
      number: 2,
      instruction: 'Grate @pecorino into egg yolks.',
    );

    const snapshot = RecipeSnapshotView(
      metadata: CookingMetadataView(
        servings: 4,
        prepTimeMinutes: 10,
        cookTimeMinutes: 15,
        difficulty: 'medium',
      ),
      ingredients: [ing1, ing2],
      steps: [step1, step2],
    );

    final testCommit = CommitDetail(
      id: 'commit-1',
      recipeId: 'rec-1',
      authorId: 'user-1',
      hash: 'a1b2c3d4e5f6',
      rawMessage: 'Initial recipe',
      headline: 'Initial recipe',
      snapshot: snapshot,
      createdAt: DateTime.parse('2026-11-01T12:00:00Z'),
    );

    final testRecipe = RecipeDetail(
      summary: RecipeSummary(
        id: 'rec-1',
        ownerId: 'user-1',
        ownerHandle: 'oscar',
        name: 'Classic Carbonara',
        slug: 'classic-carbonara',
        isPublic: true,
        defaultBranchId: 'b-1',
        createdAt: DateTime.parse('2026-11-01T12:00:00Z'),
      ),
      defaultBranchName: 'main',
      headCommit: CommitView(
        hash: 'a1b2c3d4e5f6',
        message: 'Initial recipe',
        authorHandle: 'oscar',
        createdAt: DateTime.parse('2026-11-01T12:00:00Z'),
      ),
    );

    late _FakeRecipesRepo fakeRecipesRepo;
    late _FakeBranchesRepo fakeBranchesRepo;
    late _FakeCommitsRepo fakeCommitsRepo;
    late _FakeMediaUploadService fakeUploadService;
    late ProviderContainer container;

    setUp(() {
      fakeRecipesRepo = _FakeRecipesRepo()..recipeDetail = testRecipe;
      fakeBranchesRepo = _FakeBranchesRepo();
      fakeCommitsRepo = _FakeCommitsRepo()..commitDetail = testCommit;
      fakeUploadService = _FakeMediaUploadService();

      container = ProviderContainer(
        overrides: [
          recipesRepositoryProvider.overrideWithValue(fakeRecipesRepo),
          branchesRepositoryProvider.overrideWithValue(fakeBranchesRepo),
          commitsRepositoryProvider.overrideWithValue(fakeCommitsRepo),
          mediaUploadServiceProvider.overrideWithValue(fakeUploadService),
        ],
      );
    });

    tearDown(() => container.dispose());

    test(
      'Create mode initializes with empty baseSnapshot and isCreateMode true',
      () async {
        const args = RecipeEditorArgs();
        final state = await container.read(
          recipeEditorControllerProvider(args).future,
        );

        expect(state.isCreateMode, isTrue);
        expect(state.baseSnapshot, isNull);
        expect(state.draftSnapshot.ingredients, isNotEmpty);
        expect(state.draftSnapshot.steps, isNotEmpty);
      },
    );

    test(
      'Edit mode loads existing recipe snapshot and expectedHeadCommitId',
      () async {
        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        final state = await container.read(
          recipeEditorControllerProvider(args).future,
        );

        expect(state.isCreateMode, isFalse);
        expect(state.baseSnapshot, snapshot);
        expect(state.draftSnapshot, snapshot);
        expect(state.expectedHeadCommitId, 'commit-1');
        expect(state.hasChanges, isFalse);
      },
    );

    test(
      'Toggling anchor on ingredient B clears anchor on ingredient A',
      () async {
        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        await container.read(recipeEditorControllerProvider(args).future);
        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );

        // Make ingredient 2 the anchor
        notifier.updateIngredient(1, ing2.copyWith(anchor: true));

        final updatedState = container
            .read(recipeEditorControllerProvider(args))
            .value!;
        expect(updatedState.draftSnapshot.ingredients[0].anchor, isFalse);
        expect(updatedState.draftSnapshot.ingredients[1].anchor, isTrue);
      },
    );

    test(
      'Reordering step 2 and step 1 preserves their StepIds while updating contiguous stepNumber',
      () async {
        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        await container.read(recipeEditorControllerProvider(args).future);
        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );

        // Move index 1 (step-2) to index 0
        notifier.reorderSteps(1, 0);

        final updatedState = container
            .read(recipeEditorControllerProvider(args))
            .value!;
        final steps = updatedState.draftSnapshot.steps;

        expect(steps[0].id, 'step-2');
        expect(steps[0].number, 1);
        expect(steps[1].id, 'step-1');
        expect(steps[1].number, 2);
      },
    );

    test(
      'Handles 409 conflict: sets hasConflict and preserves draft edits and tasting note',
      () async {
        fakeCommitsRepo.shouldFailWithConflict = true;
        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        await container.read(recipeEditorControllerProvider(args).future);
        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );

        // Make a change
        notifier.updateIngredient(
          0,
          ing1.copyWith(
            quantity: const QuantityView(amount: 200, unitCode: 'g'),
          ),
        );
        notifier.setWhatChanged('More guanciale');
        notifier.setTastingNote('Much richer flavor');

        final result = await notifier.submitCommit();
        expect(result.isErr, isTrue);

        final state = container
            .read(recipeEditorControllerProvider(args))
            .value!;
        expect(state.hasConflict, isTrue);
        expect(state.whatChanged, 'More guanciale');
        expect(state.tastingNote, 'Much richer flavor');
        expect(state.draftSnapshot.ingredients[0].quantity.amount, 200);
        expect(state.conflictSuggestedBranch, 'exp/more-guanciale');
      },
    );

    test(
      'saveAsNewVariant creates branch from originalExpectedHeadId and commits',
      () async {
        fakeCommitsRepo.shouldFailWithConflict = false;
        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        await container.read(recipeEditorControllerProvider(args).future);
        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );

        notifier.setWhatChanged('More guanciale');
        final res = await notifier.saveAsNewVariant('exp/more-guanciale');

        expect(res.isOk, isTrue);
        expect(fakeBranchesRepo.createdBranchName, 'exp/more-guanciale');
        expect(fakeBranchesRepo.lastSourceCommitId, 'commit-1');
        expect(fakeCommitsRepo.lastBranchName, 'exp/more-guanciale');
        expect(fakeCommitsRepo.lastExpectedHeadId, 'commit-1');
      },
    );

    test(
      'Loading recipe for editing stores commit UUID in expectedHeadCommitId and submits it',
      () async {
        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        final state = await container.read(
          recipeEditorControllerProvider(args).future,
        );
        expect(state.expectedHeadCommitId, 'commit-1');

        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );
        notifier.updateIngredient(
          0,
          ing1.copyWith(
            quantity: const QuantityView(amount: 200, unitCode: 'g'),
          ),
        );
        notifier.setWhatChanged('More guanciale');
        final res = await notifier.submitCommit();

        expect(res.isOk, isTrue);
        expect(fakeCommitsRepo.lastExpectedHeadId, 'commit-1');
      },
    );

    test(
      'blocks canSubmit while cover or step upload is in-flight and clears on finish',
      () async {
        final completer = Completer<Result<MediaUploadResult, AppFailure>>();
        fakeUploadService.handler = (bytes, purpose, onProgress) {
          onProgress?.call(0.4);
          return completer.future;
        };

        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        await container.read(recipeEditorControllerProvider(args).future);
        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );

        notifier.setWhatChanged('Add cover photo');
        final uploadFuture = notifier.attachCoverPhoto(
          Uint8List.fromList([1, 2, 3]),
        );

        final inFlightState = container
            .read(recipeEditorControllerProvider(args))
            .value!;
        expect(
          inFlightState.coverUploadStatus.status,
          PhotoUploadStatus.uploading,
        );
        expect(inFlightState.coverUploadStatus.progress, 0.4);
        expect(inFlightState.hasActiveUploads, isTrue);
        expect(inFlightState.canSubmit, isFalse);

        completer.complete(
          const Ok(
            MediaUploadResult(
              mediaId: 'cover-new',
              sha256: 'sha-cover',
              width: 1200,
              height: 800,
              url: 'https://cdn.example.com/cover-new.webp',
            ),
          ),
        );
        await uploadFuture;

        final doneState = container
            .read(recipeEditorControllerProvider(args))
            .value!;
        expect(doneState.coverUploadStatus.status, PhotoUploadStatus.idle);
        expect(doneState.hasActiveUploads, isFalse);
        expect(doneState.draftSnapshot.coverPhoto?.mediaId, 'cover-new');
        expect(doneState.hasChanges, isTrue);
        expect(doneState.canSubmit, isTrue);
      },
    );

    test(
      'preserves inherited coverPhoto and step.photo mediaIds without re-uploading',
      () async {
        const existingCover = MediaRefView(
          mediaId: 'existing-cover',
          altText: 'Original dish',
          url: 'https://cdn.example.com/existing-cover.webp',
        );
        const existingStepPhoto = MediaRefView(
          mediaId: 'existing-step-1',
          altText: 'Original step',
          url: 'https://cdn.example.com/existing-step-1.webp',
        );
        final commitWithMedia = testCommit.copyWith(
          snapshot: snapshot.copyWith(
            coverPhoto: existingCover,
            steps: [
              step1.copyWith(photo: existingStepPhoto),
              step2,
            ],
          ),
        );
        fakeCommitsRepo.commitDetail = commitWithMedia;

        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        final state = await container.read(
          recipeEditorControllerProvider(args).future,
        );
        expect(state.draftSnapshot.coverPhoto?.mediaId, 'existing-cover');
        expect(
          state.draftSnapshot.steps.first.photo?.mediaId,
          'existing-step-1',
        );
        expect(fakeUploadService.uploadCalls, 0);

        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );
        notifier.updateIngredient(
          0,
          ing1.copyWith(
            quantity: const QuantityView(amount: 180, unitCode: 'g'),
          ),
        );
        notifier.setWhatChanged('Slightly more guanciale');
        final res = await notifier.submitCommit();

        expect(res.isOk, isTrue);
        expect(fakeUploadService.uploadCalls, 0);
        expect(
          fakeCommitsRepo.lastSnapshot?.coverPhoto?.mediaId,
          'existing-cover',
        );
        expect(
          fakeCommitsRepo.lastSnapshot?.steps.first.photo?.mediaId,
          'existing-step-1',
        );
      },
    );

    test('allows caption-only commits for coverPhoto and step.photo', () async {
      const existingCover = MediaRefView(
        mediaId: 'existing-cover',
        altText: 'Old caption',
      );
      fakeCommitsRepo.commitDetail = testCommit.copyWith(
        snapshot: snapshot.copyWith(coverPhoto: existingCover),
      );

      const args = RecipeEditorArgs(owner: 'oscar', slug: 'classic-carbonara');
      await container.read(recipeEditorControllerProvider(args).future);
      final notifier = container.read(
        recipeEditorControllerProvider(args).notifier,
      );

      notifier.updateCoverAltText('Updated crisp caption');
      notifier.setWhatChanged('Improve photo caption');

      final updatedState = container
          .read(recipeEditorControllerProvider(args))
          .value!;
      expect(updatedState.hasChanges, isTrue);
      expect(updatedState.canSubmit, isTrue);

      final res = await notifier.submitCommit();
      expect(res.isOk, isTrue);
      expect(
        fakeCommitsRepo.lastSnapshot?.coverPhoto?.altText,
        'Updated crisp caption',
      );
      expect(fakeUploadService.uploadCalls, 0);
    });

    test(
      'supports retry on cover and step upload failure and remove clears error',
      () async {
        var shouldFail = true;
        fakeUploadService.handler = (bytes, purpose, onProgress) async {
          if (shouldFail) {
            return const Err(NetworkFailure('Upload timed out'));
          }
          return const Ok(
            MediaUploadResult(
              mediaId: 'recovered-id',
              sha256: 'sha-ok',
              url: 'https://cdn.example.com/recovered.webp',
            ),
          );
        };

        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        await container.read(recipeEditorControllerProvider(args).future);
        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );

        final sourceBytes = Uint8List.fromList([7, 8, 9]);
        await notifier.attachCoverPhoto(sourceBytes);

        var s = container.read(recipeEditorControllerProvider(args)).value!;
        expect(s.coverUploadStatus.status, PhotoUploadStatus.error);
        expect(
          s.coverUploadStatus.errorFailure,
          const NetworkFailure('Upload timed out'),
        );
        expect(s.coverUploadStatus.isPhotoLimitError, isFalse);

        shouldFail = false;
        await notifier.retryCoverPhoto();

        s = container.read(recipeEditorControllerProvider(args)).value!;
        expect(s.coverUploadStatus.status, PhotoUploadStatus.idle);
        expect(s.draftSnapshot.coverPhoto?.mediaId, 'recovered-id');

        notifier.removeCoverPhoto();
        s = container.read(recipeEditorControllerProvider(args)).value!;
        expect(s.draftSnapshot.coverPhoto, isNull);

        shouldFail = true;
        await notifier.attachStepPhoto('step-1', sourceBytes);
        s = container.read(recipeEditorControllerProvider(args)).value!;
        expect(s.stepUploadStatuses['step-1']?.status, PhotoUploadStatus.error);
        expect(s.hasActiveUploads, isFalse);

        shouldFail = false;
        await notifier.retryStepPhoto('step-1');
        s = container.read(recipeEditorControllerProvider(args)).value!;
        expect(s.stepUploadStatuses.containsKey('step-1'), isFalse);
        expect(s.draftSnapshot.steps.first.photo?.mediaId, 'recovered-id');

        notifier.updateStepAltText('step-1', 'Golden edges');
        s = container.read(recipeEditorControllerProvider(args)).value!;
        expect(s.draftSnapshot.steps.first.photo?.altText, 'Golden edges');

        notifier.removeStepPhoto('step-1');
        s = container.read(recipeEditorControllerProvider(args)).value!;
        expect(s.draftSnapshot.steps.first.photo, isNull);
      },
    );

    test('blocks canSubmit while a step photo upload is in-flight', () async {
      final completer = Completer<Result<MediaUploadResult, AppFailure>>();
      fakeUploadService.handler = (bytes, purpose, onProgress) {
        return completer.future;
      };

      const args = RecipeEditorArgs(owner: 'oscar', slug: 'classic-carbonara');
      await container.read(recipeEditorControllerProvider(args).future);
      final notifier = container.read(
        recipeEditorControllerProvider(args).notifier,
      );

      notifier.setWhatChanged('Add step photo');
      final uploadFuture = notifier.attachStepPhoto(
        'step-1',
        Uint8List.fromList([4, 5, 6]),
      );

      final inFlight = container
          .read(recipeEditorControllerProvider(args))
          .value!;
      expect(
        inFlight.stepUploadStatuses['step-1']?.status,
        PhotoUploadStatus.uploading,
      );
      expect(inFlight.hasActiveUploads, isTrue);
      expect(inFlight.canSubmit, isFalse);

      completer.complete(
        const Ok(
          MediaUploadResult(
            mediaId: 'step-photo-ok',
            sha256: 'sha-step',
            url: 'https://cdn.example.com/step.webp',
          ),
        ),
      );
      await uploadFuture;

      final done = container.read(recipeEditorControllerProvider(args)).value!;
      expect(done.hasActiveUploads, isFalse);
      expect(done.canSubmit, isTrue);
      expect(done.draftSnapshot.steps.first.photo?.mediaId, 'step-photo-ok');
    });

    test(
      'stores typed AppFailure when detail is null and resolves localized message',
      () async {
        fakeUploadService.handler = (bytes, purpose, onProgress) async {
          return const Err(NetworkFailure());
        };
        final l10n = lookupAppLocalizations(const Locale('en'));

        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        await container.read(recipeEditorControllerProvider(args).future);
        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );

        await notifier.attachCoverPhoto(Uint8List.fromList([1, 2, 3]));
        final coverSlot = container
            .read(recipeEditorControllerProvider(args))
            .value!
            .coverUploadStatus;
        expect(coverSlot.hasError, isTrue);
        expect(coverSlot.errorFailure, const NetworkFailure());
        expect(coverSlot.errorFailure!.detail, isNull);
        expect(coverSlot.isPhotoLimitError, isFalse);
        expect(coverSlot.errorFailure!.message(l10n), l10n.errorNetwork);
        expect(coverSlot.errorFailure!.message(l10n), isNotEmpty);

        await notifier.attachStepPhoto('step-1', Uint8List.fromList([4, 5, 6]));
        final stepSlot = container
            .read(recipeEditorControllerProvider(args))
            .value!
            .stepUploadStatuses['step-1']!;
        expect(stepSlot.hasError, isTrue);
        expect(stepSlot.errorFailure, const NetworkFailure());
        expect(stepSlot.isPhotoLimitError, isFalse);
        expect(stepSlot.errorFailure!.message(l10n), l10n.errorNetwork);
      },
    );

    test(
      'sets and clears isPhotoLimitError when snapshot photo limit is reached',
      () async {
        final fullSteps = List.generate(
          15,
          (i) => StepView(
            id: 'step-${i + 1}',
            number: i + 1,
            instruction: 'Step ${i + 1}',
            photo: MediaRefView(mediaId: 'med-${i + 1}'),
          ),
        );
        fakeCommitsRepo.commitDetail = testCommit.copyWith(
          snapshot: snapshot.copyWith(steps: fullSteps),
        );

        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        await container.read(recipeEditorControllerProvider(args).future);
        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );

        await notifier.attachCoverPhoto(Uint8List.fromList([1, 2, 3]));
        var s = container.read(recipeEditorControllerProvider(args)).value!;
        expect(s.coverUploadStatus.hasError, isTrue);
        expect(s.coverUploadStatus.isPhotoLimitError, isTrue);
        expect(s.coverUploadStatus.errorFailure, isNull);

        notifier.removeCoverPhoto();
        s = container.read(recipeEditorControllerProvider(args)).value!;
        expect(s.coverUploadStatus.isIdle, isTrue);
        expect(s.coverUploadStatus.isPhotoLimitError, isFalse);
      },
    );

    test(
      'ignores stale cover and step uploads after controller invalidation/rebuild',
      () async {
        final coverCompleter =
            Completer<Result<MediaUploadResult, AppFailure>>();
        final stepCompleter =
            Completer<Result<MediaUploadResult, AppFailure>>();
        void Function(double progress)? staleCoverProgress;
        void Function(double progress)? staleStepProgress;
        var callIndex = 0;

        fakeUploadService.handler = (bytes, purpose, onProgress) {
          callIndex++;
          if (callIndex == 1) {
            staleCoverProgress = onProgress;
            return coverCompleter.future;
          }
          staleStepProgress = onProgress;
          return stepCompleter.future;
        };

        const args = RecipeEditorArgs(
          owner: 'oscar',
          slug: 'classic-carbonara',
        );
        final sub = container.listen(
          recipeEditorControllerProvider(args),
          (_, _) {},
        );
        addTearDown(sub.close);

        await container.read(recipeEditorControllerProvider(args).future);
        final notifier = container.read(
          recipeEditorControllerProvider(args).notifier,
        );

        final staleCoverFuture = notifier.attachCoverPhoto(
          Uint8List.fromList([1, 2, 3]),
        );
        final staleStepFuture = notifier.attachStepPhoto(
          'step-1',
          Uint8List.fromList([4, 5, 6]),
        );

        // Invalidate and rebuild controller while both uploads are in-flight.
        container.invalidate(recipeEditorControllerProvider(args));
        final rebuiltState = await container.read(
          recipeEditorControllerProvider(args).future,
        );
        expect(rebuiltState.draftSnapshot.coverPhoto, isNull);
        expect(rebuiltState.coverUploadStatus.isIdle, isTrue);
        expect(rebuiltState.stepUploadStatuses, isEmpty);

        // Fire stale progress callbacks and complete stale futures.
        staleCoverProgress?.call(0.6);
        staleStepProgress?.call(0.8);

        final midState = container
            .read(recipeEditorControllerProvider(args))
            .value!;
        expect(midState.coverUploadStatus.isIdle, isTrue);
        expect(midState.coverUploadStatus.progress, isNull);
        expect(midState.stepUploadStatuses, isEmpty);

        coverCompleter.complete(
          const Ok(
            MediaUploadResult(
              mediaId: 'stale-cover',
              sha256: 'sha-stale-cover',
              url: 'https://cdn.example.com/stale-cover.webp',
            ),
          ),
        );
        stepCompleter.complete(
          const Ok(
            MediaUploadResult(
              mediaId: 'stale-step',
              sha256: 'sha-stale-step',
              url: 'https://cdn.example.com/stale-step.webp',
            ),
          ),
        );
        await Future.wait([staleCoverFuture, staleStepFuture]);

        final afterState = container
            .read(recipeEditorControllerProvider(args))
            .value!;
        expect(afterState.draftSnapshot.coverPhoto, isNull);
        expect(afterState.coverUploadStatus.isIdle, isTrue);
        expect(afterState.draftSnapshot.steps.first.photo, isNull);
        expect(afterState.stepUploadStatuses, isEmpty);
      },
    );
  });
}
