import 'dart:async';
import 'dart:typed_data';

import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/media/media_purpose_type.dart';
import 'package:gastrogit/core/media/media_upload_service.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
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
import 'package:gastrogit/features/recipes/domain/services/slug_generators.dart';
import 'package:gastrogit/features/recipes/domain/services/tasting_note_message_codec.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_args.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_state.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_validation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recipe_editor_controller.g.dart';

/// Riverpod family notifier managing create recipe and edit iteration (ADR-011, ADR-016, ADR-019).
@riverpod
class RecipeEditorController extends _$RecipeEditorController {
  bool _disposed = false;
  int _generation = 0;
  int _coverUploadToken = 0;
  final Map<String, int> _stepUploadTokens = {};

  @override
  FutureOr<RecipeEditorState> build(RecipeEditorArgs args) async {
    _disposed = false;
    _generation++;
    ref.onDispose(() {
      _disposed = true;
      _generation++;
    });
    if (args.isCreate) {
      return const RecipeEditorState(
        isCreateMode: true,
        recipeName: '',
        recipeDescription: '',
        isPublic: true,
        draftSnapshot: RecipeSnapshotView(
          metadata: CookingMetadataView(
            servings: 4,
            prepTimeMinutes: 10,
            cookTimeMinutes: 20,
            difficulty: 'medium',
          ),
          ingredients: [
            IngredientView(
              slug: 'ingredient-1',
              name: '',
              quantity: QuantityView(amount: 100, unitCode: 'g'),
              anchor: true,
            ),
          ],
          steps: [StepView(id: 'step-1', number: 1, instruction: '')],
        ),
      );
    }

    final recipesRepo = ref.watch(recipesRepositoryProvider);
    final branchesRepo = ref.watch(branchesRepositoryProvider);
    final commitsRepo = ref.watch(commitsRepositoryProvider);

    final recipeRes = await recipesRepo.getRecipe(
      ownerHandle: args.owner!,
      recipeSlug: args.slug!,
    );
    final recipe = switch (recipeRes) {
      Ok(:final value) => value,
      Err(:final error) => throw error,
    };

    final branchesRes = await branchesRepo.listBranches(
      ownerHandle: args.owner!,
      recipeSlug: args.slug!,
    );
    final rawBranches = switch (branchesRes) {
      Ok(:final value) => value,
      Err(:final error) => throw error,
    };
    final branches = rawBranches.map((b) {
      final isDefault = b.isDefault || b.name == recipe.defaultBranchName;
      return isDefault ? b.copyWith(isDefault: true) : b;
    }).toList();

    final branchName = args.branch ?? recipe.defaultBranchName;
    final activeBranch = branches.firstWhere(
      (b) => b.name == branchName,
      orElse: () => branches.firstWhere(
        (b) => b.isDefault || b.name == recipe.defaultBranchName,
        orElse: () => branches.first,
      ),
    );

    final targetCommitRef =
        (activeBranch.isDefault ||
            activeBranch.name == recipe.defaultBranchName)
        ? recipe.headCommit.hash
        : (activeBranch.headCommitId ?? recipe.headCommit.hash);

    final commitRes = await commitsRepo.getCommit(
      ownerHandle: args.owner!,
      recipeSlug: args.slug!,
      commitHash: targetCommitRef,
    );
    final commit = switch (commitRes) {
      Ok(:final value) => value,
      Err(:final error) => throw error,
    };

    return RecipeEditorState(
      isCreateMode: false,
      recipeName: recipe.summary.name,
      recipeDescription: recipe.summary.description ?? '',
      isPublic: recipe.summary.isPublic,
      baseSnapshot: commit.snapshot,
      draftSnapshot: commit.snapshot,
      expectedHeadCommitId: commit.id,
      activeBranchName: activeBranch.name,
    );
  }

  void updateRecipeName(String name) {
    state = state.whenData((s) => s.copyWith(recipeName: name));
  }

  void updateRecipeDescription(String desc) {
    state = state.whenData((s) => s.copyWith(recipeDescription: desc));
  }

  void updateVisibility(bool isPublic) {
    state = state.whenData((s) => s.copyWith(isPublic: isPublic));
  }

  void updateMetadata(CookingMetadataView metadata) {
    state = state.whenData(
      (s) => s.copyWith(
        draftSnapshot: s.draftSnapshot.copyWith(metadata: metadata),
      ),
    );
  }

  void addIngredient({IngredientView? ingredient}) {
    state = state.whenData((s) {
      final current = s.draftSnapshot.ingredients;
      final newIng =
          ingredient ??
          const IngredientView(
            slug: '',
            name: '',
            quantity: QuantityView(amount: 100, unitCode: 'g'),
          );
      return s.copyWith(
        draftSnapshot: s.draftSnapshot.copyWith(
          ingredients: [...current, newIng],
        ),
      );
    });
  }

  void updateIngredient(int index, IngredientView updated) {
    state = state.whenData((s) {
      final current = [...s.draftSnapshot.ingredients];
      if (index < 0 || index >= current.length) return s;

      IngredientView effectiveUpdated = updated;
      if (updated.quantity.unitCode == 'to_taste') {
        effectiveUpdated = updated.copyWith(
          anchor: false,
          quantity: updated.quantity.copyWith(amount: null),
        );
      }

      final mapped = <IngredientView>[];
      for (var i = 0; i < current.length; i++) {
        if (i == index) {
          mapped.add(effectiveUpdated);
        } else {
          // If updated row is set as anchor, clear anchor on all other rows
          if (effectiveUpdated.anchor) {
            mapped.add(current[i].copyWith(anchor: false));
          } else {
            mapped.add(current[i]);
          }
        }
      }

      return s.copyWith(
        draftSnapshot: s.draftSnapshot.copyWith(ingredients: mapped),
      );
    });
  }

  void removeIngredient(int index) {
    state = state.whenData((s) {
      final current = [...s.draftSnapshot.ingredients];
      if (index < 0 || index >= current.length) return s;
      current.removeAt(index);
      return s.copyWith(
        draftSnapshot: s.draftSnapshot.copyWith(ingredients: current),
      );
    });
  }

  void addStep({StepView? step}) {
    state = state.whenData((s) {
      final current = s.draftSnapshot.steps;
      final nextNum = current.length + 1;
      final newStep =
          step ??
          StepView(
            id: 'step-${DateTime.now().millisecondsSinceEpoch}-$nextNum',
            number: nextNum,
            instruction: '',
          );
      return s.copyWith(
        draftSnapshot: s.draftSnapshot.copyWith(steps: [...current, newStep]),
      );
    });
  }

  void updateStep(int index, StepView updated) {
    state = state.whenData((s) {
      final current = [...s.draftSnapshot.steps];
      if (index < 0 || index >= current.length) return s;
      current[index] = updated;
      return s.copyWith(
        draftSnapshot: s.draftSnapshot.copyWith(steps: current),
      );
    });
  }

  void removeStep(int index) {
    state = state.whenData((s) {
      final current = [...s.draftSnapshot.steps];
      if (index < 0 || index >= current.length) return s;
      final removedStep = current.removeAt(index);
      _stepUploadTokens[removedStep.id] =
          (_stepUploadTokens[removedStep.id] ?? 0) + 1;
      final nextStatuses = {...s.stepUploadStatuses}..remove(removedStep.id);
      final renumbered = [
        for (var i = 0; i < current.length; i++)
          current[i].copyWith(number: i + 1),
      ];
      return s.copyWith(
        draftSnapshot: s.draftSnapshot.copyWith(steps: renumbered),
        stepUploadStatuses: nextStatuses,
      );
    });
  }

  int _attachedPhotoCount(RecipeSnapshotView snapshot) =>
      (snapshot.coverPhoto != null ? 1 : 0) +
      snapshot.steps.where((step) => step.photo != null).length;

  Future<void> attachCoverPhoto(Uint8List bytes) async {
    if (_disposed) return;
    final gen = _generation;
    final s = state.valueOrNull;
    if (s == null) return;
    if (s.draftSnapshot.coverPhoto == null &&
        _attachedPhotoCount(s.draftSnapshot) >=
            RecipeEditorValidation.maxPhotosPerSnapshot) {
      state = state.whenData(
        (cur) => cur.copyWith(
          coverUploadStatus: PhotoUploadSlotState(
            status: PhotoUploadStatus.error,
            isPhotoLimitError: true,
            lastSourceBytes: bytes,
          ),
        ),
      );
      return;
    }

    final token = ++_coverUploadToken;
    state = state.whenData(
      (cur) => cur.copyWith(
        coverUploadStatus: PhotoUploadSlotState(
          status: PhotoUploadStatus.uploading,
          progress: 0.0,
          lastSourceBytes: bytes,
        ),
      ),
    );

    final uploadService = ref.read(mediaUploadServiceProvider);
    final res = await uploadService.uploadBytes(
      sourceBytes: bytes,
      purpose: MediaPurposeType.recipePhoto,
      onProgress: (progress) {
        if (_disposed || gen != _generation || token != _coverUploadToken) {
          return;
        }
        state = state.whenData(
          (cur) => cur.copyWith(
            coverUploadStatus: cur.coverUploadStatus.copyWith(
              status: PhotoUploadStatus.uploading,
              progress: progress,
            ),
          ),
        );
      },
    );

    if (_disposed || gen != _generation || token != _coverUploadToken) return;
    switch (res) {
      case Ok(:final value):
        state = state.whenData(
          (cur) => cur.copyWith(
            draftSnapshot: cur.draftSnapshot.copyWith(
              coverPhoto: MediaRefView(
                mediaId: value.mediaId,
                sha256: value.sha256,
                width: value.width,
                height: value.height,
                url: value.url,
                expiresAt: value.expiresAt,
              ),
            ),
            coverUploadStatus: const PhotoUploadSlotState(),
          ),
        );
      case Err(:final error):
        state = state.whenData(
          (cur) => cur.copyWith(
            coverUploadStatus: PhotoUploadSlotState(
              status: PhotoUploadStatus.error,
              errorFailure: error,
              lastSourceBytes: bytes,
            ),
          ),
        );
    }
  }

  Future<void> retryCoverPhoto() async {
    final bytes = state.valueOrNull?.coverUploadStatus.lastSourceBytes;
    if (bytes == null) return;
    await attachCoverPhoto(bytes);
  }

  void removeCoverPhoto() {
    _coverUploadToken++;
    state = state.whenData(
      (cur) => cur.copyWith(
        draftSnapshot: cur.draftSnapshot.copyWith(coverPhoto: null),
        coverUploadStatus: const PhotoUploadSlotState(),
      ),
    );
  }

  void updateCoverAltText(String altText) {
    state = state.whenData((cur) {
      final cover = cur.draftSnapshot.coverPhoto;
      if (cover == null) return cur;
      return cur.copyWith(
        draftSnapshot: cur.draftSnapshot.copyWith(
          coverPhoto: cover.copyWith(altText: altText.isEmpty ? null : altText),
        ),
      );
    });
  }

  Future<void> attachStepPhoto(String stepId, Uint8List bytes) async {
    if (_disposed) return;
    final gen = _generation;
    final s = state.valueOrNull;
    if (s == null) return;
    final stepIndex = s.draftSnapshot.steps.indexWhere((st) => st.id == stepId);
    if (stepIndex == -1) return;

    if (s.draftSnapshot.steps[stepIndex].photo == null &&
        _attachedPhotoCount(s.draftSnapshot) >=
            RecipeEditorValidation.maxPhotosPerSnapshot) {
      state = state.whenData(
        (cur) => cur.copyWith(
          stepUploadStatuses: {
            ...cur.stepUploadStatuses,
            stepId: PhotoUploadSlotState(
              status: PhotoUploadStatus.error,
              isPhotoLimitError: true,
              lastSourceBytes: bytes,
            ),
          },
        ),
      );
      return;
    }

    final token = (_stepUploadTokens[stepId] ?? 0) + 1;
    _stepUploadTokens[stepId] = token;
    state = state.whenData(
      (cur) => cur.copyWith(
        stepUploadStatuses: {
          ...cur.stepUploadStatuses,
          stepId: PhotoUploadSlotState(
            status: PhotoUploadStatus.uploading,
            progress: 0.0,
            lastSourceBytes: bytes,
          ),
        },
      ),
    );

    final uploadService = ref.read(mediaUploadServiceProvider);
    final res = await uploadService.uploadBytes(
      sourceBytes: bytes,
      purpose: MediaPurposeType.recipePhoto,
      onProgress: (progress) {
        if (_disposed ||
            gen != _generation ||
            _stepUploadTokens[stepId] != token) {
          return;
        }
        state = state.whenData((cur) {
          final existing =
              cur.stepUploadStatuses[stepId] ?? const PhotoUploadSlotState();
          return cur.copyWith(
            stepUploadStatuses: {
              ...cur.stepUploadStatuses,
              stepId: existing.copyWith(
                status: PhotoUploadStatus.uploading,
                progress: progress,
              ),
            },
          );
        });
      },
    );

    if (_disposed || gen != _generation || _stepUploadTokens[stepId] != token) {
      return;
    }
    switch (res) {
      case Ok(:final value):
        state = state.whenData((cur) {
          final steps = [...cur.draftSnapshot.steps];
          final idx = steps.indexWhere((st) => st.id == stepId);
          if (idx == -1) return cur;
          steps[idx] = steps[idx].copyWith(
            photo: MediaRefView(
              mediaId: value.mediaId,
              sha256: value.sha256,
              width: value.width,
              height: value.height,
              url: value.url,
              expiresAt: value.expiresAt,
            ),
          );
          final nextStatuses = {...cur.stepUploadStatuses}..remove(stepId);
          return cur.copyWith(
            draftSnapshot: cur.draftSnapshot.copyWith(steps: steps),
            stepUploadStatuses: nextStatuses,
          );
        });
      case Err(:final error):
        state = state.whenData(
          (cur) => cur.copyWith(
            stepUploadStatuses: {
              ...cur.stepUploadStatuses,
              stepId: PhotoUploadSlotState(
                status: PhotoUploadStatus.error,
                errorFailure: error,
                lastSourceBytes: bytes,
              ),
            },
          ),
        );
    }
  }

  Future<void> retryStepPhoto(String stepId) async {
    final bytes =
        state.valueOrNull?.stepUploadStatuses[stepId]?.lastSourceBytes;
    if (bytes == null) return;
    await attachStepPhoto(stepId, bytes);
  }

  void removeStepPhoto(String stepId) {
    _stepUploadTokens[stepId] = (_stepUploadTokens[stepId] ?? 0) + 1;
    state = state.whenData((cur) {
      final steps = [...cur.draftSnapshot.steps];
      final idx = steps.indexWhere((st) => st.id == stepId);
      if (idx == -1) return cur;
      steps[idx] = steps[idx].copyWith(photo: null);
      final nextStatuses = {...cur.stepUploadStatuses}..remove(stepId);
      return cur.copyWith(
        draftSnapshot: cur.draftSnapshot.copyWith(steps: steps),
        stepUploadStatuses: nextStatuses,
      );
    });
  }

  void updateStepAltText(String stepId, String altText) {
    state = state.whenData((cur) {
      final steps = [...cur.draftSnapshot.steps];
      final idx = steps.indexWhere((st) => st.id == stepId);
      if (idx == -1) return cur;
      final photo = steps[idx].photo;
      if (photo == null) return cur;
      steps[idx] = steps[idx].copyWith(
        photo: photo.copyWith(altText: altText.isEmpty ? null : altText),
      );
      return cur.copyWith(
        draftSnapshot: cur.draftSnapshot.copyWith(steps: steps),
      );
    });
  }

  void reorderSteps(int oldIndex, int newIndex) {
    state = state.whenData((s) {
      final current = [...s.draftSnapshot.steps];
      if (oldIndex < 0 || oldIndex >= current.length) return s;
      var target = newIndex;
      if (target > oldIndex) {
        target -= 1;
      }
      final item = current.removeAt(oldIndex);
      current.insert(target, item);

      // Renumber contiguously while preserving each step's ID
      final renumbered = [
        for (var i = 0; i < current.length; i++)
          current[i].copyWith(number: i + 1),
      ];

      return s.copyWith(
        draftSnapshot: s.draftSnapshot.copyWith(steps: renumbered),
      );
    });
  }

  void setWhatChanged(String val) {
    state = state.whenData((s) => s.copyWith(whatChanged: val));
  }

  void setTastingNote(String val) {
    state = state.whenData((s) => s.copyWith(tastingNote: val));
  }

  Future<Result<RecipeDetail, AppFailure>> submitRecipe() async {
    final s = state.value;
    if (s == null) {
      return const Err(ValidationFailure([], 'Editor state not ready'));
    }

    if (s.hasActiveUploads) {
      return const Err(
        ValidationFailure(
          [],
          'Wait for photo uploads to finish before saving.',
        ),
      );
    }

    final validationErrors = s.validationErrors;
    if (validationErrors.isNotEmpty) {
      return Err(ValidationFailure([], validationErrors.first));
    }

    state = AsyncData(s.copyWith(isSubmitting: true, errorMessage: null));

    final recipesRepo = ref.read(recipesRepositoryProvider);
    final commitMessage = TastingNoteMessageCodec.encode(
      whatChanged: s.whatChanged.trim().isNotEmpty
          ? s.whatChanged
          : s.initialCommitMessage,
      tastingNote: s.tastingNote,
    );

    final res = await recipesRepo.createRecipe(
      name: s.recipeName.trim(),
      description: s.recipeDescription.trim().isNotEmpty
          ? s.recipeDescription.trim()
          : null,
      isPublic: s.isPublic,
      initialCommitMessage: commitMessage,
      initialSnapshot: s.draftSnapshot,
    );
    state = AsyncData(
      s.copyWith(
        isSubmitting: false,
        errorMessage: switch (res) {
          Err(:final error) => error.detail,
          _ => null,
        },
      ),
    );
    return res;
  }

  Future<Result<CommitDetail, AppFailure>> submitCommit() async {
    final s = state.value;
    if (s == null) {
      return const Err(ValidationFailure([], 'Editor state not ready'));
    }

    if (s.hasActiveUploads) {
      return const Err(
        ValidationFailure(
          [],
          'Wait for photo uploads to finish before saving.',
        ),
      );
    }

    if (!s.canSubmit) {
      return const Err(
        ValidationFailure(
          [],
          'Make at least one change and specify what changed to record an iteration.',
        ),
      );
    }

    state = AsyncData(s.copyWith(isSubmitting: true, errorMessage: null));
    final commitsRepo = ref.read(commitsRepositoryProvider);

    final message = TastingNoteMessageCodec.encode(
      whatChanged: s.whatChanged,
      tastingNote: s.tastingNote,
    );

    final res = await commitsRepo.createCommit(
      ownerHandle: args.owner!,
      recipeSlug: args.slug!,
      expectedHeadCommitId: s.expectedHeadCommitId!,
      message: message,
      snapshot: s.draftSnapshot,
      branchName: s.activeBranchName,
    );

    switch (res) {
      case Ok():
        state = AsyncData(
          s.copyWith(
            isSubmitting: false,
            errorMessage: null,
            hasConflict: false,
          ),
        );
      case Err(error: final err):
        String? conflictBranch;
        final isConflict = err is NonFastForwardFailure;
        if (isConflict) {
          try {
            conflictBranch = s.whatChanged.trim().isNotEmpty
                ? BranchSlugGenerator.fromExperimentTitle(s.whatChanged)
                : 'exp/new-variant';
          } catch (_) {
            conflictBranch = 'exp/new-variant';
          }
        }
        state = AsyncData(
          s.copyWith(
            isSubmitting: false,
            errorMessage: err.detail,
            hasConflict: isConflict,
            conflictSuggestedBranch: conflictBranch,
          ),
        );
    }

    return res;
  }

  Future<Result<CommitDetail, AppFailure>> saveAsNewVariant(
    String variantName,
  ) async {
    final s = state.value;
    if (s == null) {
      return const Err(ValidationFailure([], 'Editor state not ready'));
    }

    state = AsyncData(s.copyWith(isSubmitting: true, errorMessage: null));
    final branchesRepo = ref.read(branchesRepositoryProvider);
    final commitsRepo = ref.read(commitsRepositoryProvider);

    final branchRes = await branchesRepo.createBranch(
      ownerHandle: args.owner!,
      recipeSlug: args.slug!,
      branchName: variantName,
      sourceCommitId: s.expectedHeadCommitId!,
    );

    switch (branchRes) {
      case Err(:final error):
        state = AsyncData(
          s.copyWith(isSubmitting: false, errorMessage: error.detail),
        );
        return Err(error);
      case Ok():
        break;
    }

    final message = TastingNoteMessageCodec.encode(
      whatChanged: s.whatChanged.trim().isNotEmpty
          ? s.whatChanged
          : 'Iteration on $variantName',
      tastingNote: s.tastingNote,
    );

    final commitRes = await commitsRepo.createCommit(
      ownerHandle: args.owner!,
      recipeSlug: args.slug!,
      expectedHeadCommitId: s.expectedHeadCommitId!,
      message: message,
      snapshot: s.draftSnapshot,
      branchName: variantName,
    );

    state = AsyncData(
      s.copyWith(
        isSubmitting: false,
        hasConflict: false,
        activeBranchName: variantName,
        errorMessage: switch (commitRes) {
          Err(:final error) => error.detail,
          _ => null,
        },
      ),
    );

    return commitRes;
  }

  Future<void> refreshLatestBaseCommit() async {
    final s = state.value;
    if (s == null) return;

    state = AsyncData(s.copyWith(isSubmitting: true));
    final recipesRepo = ref.read(recipesRepositoryProvider);
    final commitsRepo = ref.read(commitsRepositoryProvider);

    final recipeRes = await recipesRepo.getRecipe(
      ownerHandle: args.owner!,
      recipeSlug: args.slug!,
    );

    if (recipeRes is Ok<RecipeDetail, AppFailure>) {
      final recipe = recipeRes.value;
      final commitRes = await commitsRepo.getCommit(
        ownerHandle: args.owner!,
        recipeSlug: args.slug!,
        commitHash: recipe.headCommit.hash,
      );

      if (commitRes is Ok<CommitDetail, AppFailure>) {
        final commit = commitRes.value;
        state = AsyncData(
          s.copyWith(
            isSubmitting: false,
            hasConflict: false,
            expectedHeadCommitId: commit.id,
            baseSnapshot: commit.snapshot,
          ),
        );
        return;
      }
    }

    state = AsyncData(s.copyWith(isSubmitting: false, hasConflict: false));
  }
}
