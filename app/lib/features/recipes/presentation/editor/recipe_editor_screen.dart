import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gastrogit/core/errors/app_failure.dart';
import 'package:gastrogit/core/errors/app_failure_l10n.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations.dart';
import 'package:gastrogit/core/network/api_call_guard.dart';
import 'package:gastrogit/design_system/components/buttons/gg_button.dart';
import 'package:gastrogit/design_system/components/containers/gg_card.dart';
import 'package:gastrogit/design_system/components/feedback/gg_snackbar.dart';
import 'package:gastrogit/design_system/components/gg_tone.dart';
import 'package:gastrogit/design_system/components/inputs/gg_segmented_control.dart';
import 'package:gastrogit/design_system/components/inputs/gg_text_field.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import 'package:gastrogit/design_system/components/states/gg_loading_indicator.dart';
import 'package:gastrogit/design_system/domain/branch_pill.dart';
import 'package:gastrogit/design_system/domain/formatters/branch_label_formatter.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/photo_picker_tile.dart';
import 'package:gastrogit/design_system/domain/photo_source_sheet.dart';
import 'package:gastrogit/design_system/theme/theme_context_ext.dart';
import 'package:gastrogit/design_system/tokens/gastro_breakpoints.dart';
import 'package:gastrogit/design_system/tokens/gastro_spacing.dart';
import 'package:gastrogit/features/moderation/presentation/client_policy_controller.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_detail.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_args.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_state.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_validation.dart';
import 'package:gastrogit/features/recipes/presentation/editor/recipe_editor_controller.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/connected_step_editor_card.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/ingredient_coverage_bar.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/ingredient_editor_row.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/non_fast_forward_recovery_sheet.dart';
import 'package:gastrogit/features/recipes/presentation/editor/widgets/tasting_note_commit_card.dart';
import 'package:gastrogit/features/recipes/presentation/widgets/culinary_visual_diff_card.dart';
import 'package:image_picker/image_picker.dart';

/// Screen for creating a recipe or recording a new iteration commit (ADR-011, ADR-016, ADR-019).
class RecipeEditorScreen extends ConsumerStatefulWidget {
  const RecipeEditorScreen({required this.args, this.imagePicker, super.key});

  final RecipeEditorArgs args;
  final ImagePicker? imagePicker;

  @override
  ConsumerState<RecipeEditorScreen> createState() => _RecipeEditorScreenState();
}

class _RecipeEditorScreenState extends ConsumerState<RecipeEditorScreen> {
  TextEditingController? _nameController;
  TextEditingController? _descController;
  TextEditingController? _servingsController;
  TextEditingController? _prepController;
  TextEditingController? _cookController;

  @override
  void dispose() {
    _nameController?.dispose();
    _descController?.dispose();
    _servingsController?.dispose();
    _prepController?.dispose();
    _cookController?.dispose();
    super.dispose();
  }

  void _initControllers(RecipeEditorState state) {
    _nameController ??= TextEditingController(text: state.recipeName);
    _descController ??= TextEditingController(text: state.recipeDescription);
    _servingsController ??= TextEditingController(
      text: state.draftSnapshot.metadata.servings.toString(),
    );
    _prepController ??= TextEditingController(
      text: state.draftSnapshot.metadata.prepTimeMinutes.toString(),
    );
    _cookController ??= TextEditingController(
      text: state.draftSnapshot.metadata.cookTimeMinutes.toString(),
    );
  }

  Future<void> _handleSubmit(RecipeEditorState state) async {
    final controller = ref.read(
      recipeEditorControllerProvider(widget.args).notifier,
    );

    if (state.isCreateMode) {
      final res = await controller.submitRecipe();
      if (res is Ok<RecipeDetail, AppFailure> && mounted) {
        unawaited(Navigator.of(context).maybePop());
      }
    } else {
      final res = await controller.submitCommit();
      if (res is Ok<CommitDetail, AppFailure> && mounted) {
        unawaited(Navigator.of(context).maybePop());
      }
    }
  }

  Future<void> _pickAndUploadPhoto({
    required bool hasExistingPhoto,
    required Future<void> Function(Uint8List bytes) onPicked,
    required VoidCallback onRemove,
  }) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showPhotoSourceSheet(
      context,
      showRemove: hasExistingPhoto,
    );
    if (!mounted || choice == null) return;
    if (choice == PhotoSourceChoice.remove) {
      onRemove();
      return;
    }

    final source = choice == PhotoSourceChoice.camera
        ? ImageSource.camera
        : ImageSource.gallery;
    final picker = widget.imagePicker ?? ImagePicker();
    try {
      final file = await picker.pickImage(source: source);
      if (!mounted || file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      await onPicked(bytes);
    } on PlatformException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        'camera_access_denied' => l10n.recipeEditorCameraPermissionDenied,
        'photo_access_denied' => l10n.recipeEditorPhotoLibraryPermissionDenied,
        _ => l10n.recipeEditorPhotoPickFailed,
      };
      showGgSnackbar(context, message: message, tone: GgTone.warning);
    } catch (_) {
      if (!mounted) return;
      showGgSnackbar(
        context,
        message: l10n.recipeEditorPhotoPickFailed,
        tone: GgTone.warning,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final windowSize = WindowSize.of(context);

    // Listen for 409 Non-Fast-Forward conflicts
    ref.listen<AsyncValue<RecipeEditorState>>(
      recipeEditorControllerProvider(widget.args),
      (prev, next) {
        final nextState = next.value;
        final prevState = prev?.value;
        if (nextState != null &&
            nextState.hasConflict &&
            (prevState == null || !prevState.hasConflict)) {
          NonFastForwardRecoverySheet.show(
            context: context,
            whatChanged: nextState.whatChanged,
            onSaveAsVariant: (newBranch) async {
              final controller = ref.read(
                recipeEditorControllerProvider(widget.args).notifier,
              );
              final res = await controller.saveAsNewVariant(newBranch);
              if (res is Ok && context.mounted) {
                unawaited(Navigator.of(context).maybePop());
              }
            },
            onReviewLatest: () {
              ref
                  .read(recipeEditorControllerProvider(widget.args).notifier)
                  .refreshLatestBaseCommit();
            },
          );
        }
      },
    );

    final editorAsync = ref.watch(recipeEditorControllerProvider(widget.args));

    return Scaffold(
      body: Column(
        children: [
          GgFloatingTopBar(
            title: Text(
              widget.args.isCreate
                  ? l10n.recipeEditorNewTitle
                  : l10n.recipeEditorEditTitle,
            ),
          ),
          Expanded(
            child: editorAsync.when(
              loading: () => const Center(child: GgLoadingIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(GastroSpacing.xlValue),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(height: GastroSpacing.lgValue),
                      Text(
                        err.toString(),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: GastroSpacing.lgValue),
                      GgButton(
                        label: l10n.actionRetry,
                        onPressed: () => ref.invalidate(
                          recipeEditorControllerProvider(widget.args),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              data: (state) {
                _initControllers(state);
                final formContent = _buildFormContent(context, state);
                final stagingContent = _buildStagingContent(context, state);

                if (windowSize == WindowSize.expanded) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(GastroSpacing.xlValue),
                          child: formContent,
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: theme.colorScheme.outlineVariant,
                      ),
                      Expanded(
                        flex: 2,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(GastroSpacing.xlValue),
                          child: stagingContent,
                        ),
                      ),
                    ],
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(GastroSpacing.lgValue),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      formContent,
                      const SizedBox(height: GastroSpacing.xlValue),
                      stagingContent,
                      const SizedBox(height: GastroSpacing.xxxlValue),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormContent(BuildContext context, RecipeEditorState state) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mediaEnabled = ref.watch(mediaEnabledProvider);
    final controller = ref.read(
      recipeEditorControllerProvider(widget.args).notifier,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(GastroSpacing.mdValue),
            decoration: BoxDecoration(
              color: context.colors.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              state.errorMessage!,
              style: TextStyle(color: context.colors.onErrorContainer),
            ),
          ),
          const SizedBox(height: GastroSpacing.lgValue),
        ],

        // Editing Variant Context Banner (Edit Mode Only)
        if (!state.isCreateMode) ...[
          Container(
            key: const Key('recipe_editor_variant_banner'),
            padding: const EdgeInsets.symmetric(
              horizontal: GastroSpacing.mdValue,
              vertical: GastroSpacing.smValue,
            ),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(context.tokens.radius.sm),
              border: Border.all(color: context.colors.outlineVariant),
            ),
            child: Wrap(
              spacing: GastroSpacing.smValue,
              runSpacing: GastroSpacing.xsValue,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  l10n.recipeEditorEditingVariantBanner(
                    BranchLabelFormatter.displayName(
                      state.activeBranchName,
                      l10n,
                      isDefault: state.activeBranchName == 'main',
                    ),
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                BranchPill(
                  branch: BranchView(
                    name: state.activeBranchName,
                    isDefault: state.activeBranchName == 'main',
                  ),
                  compactGitOnly: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: GastroSpacing.lgValue),
        ],

        // Basic Info Card (Create Mode Only)
        if (state.isCreateMode) ...[
          GgCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GgTextField(
                  label: l10n.recipeEditorNameLabel,
                  hint: l10n.recipeEditorNameHint,
                  controller: _nameController,
                  onChanged: controller.updateRecipeName,
                ),
                const SizedBox(height: GastroSpacing.lgValue),
                GgTextField(
                  label: l10n.recipeEditorDescLabel,
                  hint: l10n.recipeEditorDescHint,
                  controller: _descController,
                  maxLines: 3,
                  onChanged: controller.updateRecipeDescription,
                ),
                const SizedBox(height: GastroSpacing.lgValue),
                GgSegmentedControl<bool>(
                  label: l10n.recipeEditorVisibilityLabel,
                  selectedValue: state.isPublic,
                  options: [
                    GgSegmentedOption(
                      value: true,
                      label: l10n.visibilityPublic,
                      semanticLabel: l10n.recipeEditorVisibilityPublic,
                      icon: const Icon(Icons.public_rounded, size: 16),
                    ),
                    GgSegmentedOption(
                      value: false,
                      label: l10n.visibilityPrivate,
                      semanticLabel: l10n.recipeEditorVisibilityPrivate,
                      icon: const Icon(Icons.lock_outline_rounded, size: 16),
                    ),
                  ],
                  onChanged: controller.updateVisibility,
                ),
              ],
            ),
          ),
          const SizedBox(height: GastroSpacing.xlValue),
        ],

        // Cover Photo (Create & Edit modes, policy-gated)
        if (mediaEnabled) ...[
          GgCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.recipeEditorCoverPhotoLabel,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: GastroSpacing.smValue),
                PhotoPickerTile(
                  media: state.draftSnapshot.coverPhoto,
                  isUploading: state.coverUploadStatus.isUploading,
                  uploadProgress: state.coverUploadStatus.progress,
                  errorMessage: state.coverUploadStatus.isPhotoLimitError
                      ? l10n.recipeEditorPhotoCountLimit(
                          RecipeEditorValidation.maxPhotosPerSnapshot,
                        )
                      : state.coverUploadStatus.errorFailure?.message(l10n),
                  emptyLabel: l10n.recipeEditorAddCoverPhoto,
                  onPickTap: () => _pickAndUploadPhoto(
                    hasExistingPhoto: state.draftSnapshot.coverPhoto != null,
                    onPicked: controller.attachCoverPhoto,
                    onRemove: controller.removeCoverPhoto,
                  ),
                  onRemoveTap: controller.removeCoverPhoto,
                  onRetryTap: controller.retryCoverPhoto,
                  onAltTextChanged: controller.updateCoverAltText,
                ),
              ],
            ),
          ),
          const SizedBox(height: GastroSpacing.xlValue),
        ],

        // Cooking Metadata
        GgCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: GgTextField(
                      label: l10n.recipeEditorServingsLabel,
                      controller: _servingsController,
                      keyboardType: TextInputType.number,
                      onChanged: (val) {
                        final parsed = int.tryParse(val.trim());
                        if (parsed != null) {
                          controller.updateMetadata(
                            state.draftSnapshot.metadata.copyWith(
                              servings: parsed,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: GastroSpacing.mdValue),
                  Expanded(
                    child: GgTextField(
                      label: l10n.recipeEditorPrepMinutesLabel,
                      controller: _prepController,
                      keyboardType: TextInputType.number,
                      onChanged: (val) {
                        final parsed = int.tryParse(val.trim());
                        if (parsed != null) {
                          controller.updateMetadata(
                            state.draftSnapshot.metadata.copyWith(
                              prepTimeMinutes: parsed,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: GastroSpacing.mdValue),
                  Expanded(
                    child: GgTextField(
                      label: l10n.recipeEditorCookMinutesLabel,
                      controller: _cookController,
                      keyboardType: TextInputType.number,
                      onChanged: (val) {
                        final parsed = int.tryParse(val.trim());
                        if (parsed != null) {
                          controller.updateMetadata(
                            state.draftSnapshot.metadata.copyWith(
                              cookTimeMinutes: parsed,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: GastroSpacing.lgValue),
              GgSegmentedControl<String>(
                label: l10n.recipeEditorDifficultyLabel,
                selectedValue: state.draftSnapshot.metadata.difficulty,
                options: const [
                  GgSegmentedOption(value: 'easy', label: 'Easy'),
                  GgSegmentedOption(value: 'medium', label: 'Medium'),
                  GgSegmentedOption(value: 'hard', label: 'Hard'),
                ],
                onChanged: (val) {
                  controller.updateMetadata(
                    state.draftSnapshot.metadata.copyWith(difficulty: val),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: GastroSpacing.xlValue),

        // Ingredients Section
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: GastroSpacing.xsValue,
          children: [
            Text(
              l10n.recipeEditorIngredientsSection,
              style: theme.textTheme.titleMedium,
            ),
            GgButton(
              label: l10n.recipeEditorAddIngredient,
              variant: GgButtonVariant.ghost,
              icon: const Icon(Icons.add),
              onPressed: () => controller.addIngredient(),
            ),
          ],
        ),
        const SizedBox(height: GastroSpacing.smValue),
        for (var i = 0; i < state.draftSnapshot.ingredients.length; i++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: GastroSpacing.smValue),
            child: IngredientEditorRow(
              ingredient: state.draftSnapshot.ingredients[i],
              isDuplicateSlug: state.draftSnapshot.ingredients
                  .where(
                    (x) =>
                        x.slug == state.draftSnapshot.ingredients[i].slug &&
                        x != state.draftSnapshot.ingredients[i],
                  )
                  .isNotEmpty,
              hasOtherAnchor: state.draftSnapshot.ingredients.any(
                (x) => x.anchor && x != state.draftSnapshot.ingredients[i],
              ),
              onChanged: (updated) => controller.updateIngredient(i, updated),
              onDelete: () => controller.removeIngredient(i),
            ),
          ),
        ],
        const SizedBox(height: GastroSpacing.xlValue),

        // Steps Section
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: GastroSpacing.xsValue,
          children: [
            Text(
              l10n.recipeEditorStepsSection,
              style: theme.textTheme.titleMedium,
            ),
            GgButton(
              label: l10n.recipeEditorAddStep,
              variant: GgButtonVariant.ghost,
              icon: const Icon(Icons.add),
              onPressed: () => controller.addStep(),
            ),
          ],
        ),
        const SizedBox(height: GastroSpacing.smValue),
        IngredientCoverageBar(
          ingredients: state.draftSnapshot.ingredients,
          steps: state.draftSnapshot.steps,
        ),
        const SizedBox(height: GastroSpacing.mdValue),
        for (var i = 0; i < state.draftSnapshot.steps.length; i++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: GastroSpacing.mdValue),
            child: ConnectedStepEditorCard(
              key: ValueKey(state.draftSnapshot.steps[i].id),
              step: state.draftSnapshot.steps[i],
              availableIngredients: state.draftSnapshot.ingredients,
              canMoveUp: i > 0,
              canMoveDown: i < state.draftSnapshot.steps.length - 1,
              showPhotoPicker: mediaEnabled,
              photoUploadStatus:
                  state.stepUploadStatuses[state.draftSnapshot.steps[i].id],
              onChanged: (updated) => controller.updateStep(i, updated),
              onDelete: () => controller.removeStep(i),
              onMoveUp: i > 0 ? () => controller.reorderSteps(i, i - 1) : null,
              onMoveDown: i < state.draftSnapshot.steps.length - 1
                  ? () => controller.reorderSteps(i, i + 2)
                  : null,
              onPickPhoto: mediaEnabled
                  ? () {
                      final step = state.draftSnapshot.steps[i];
                      _pickAndUploadPhoto(
                        hasExistingPhoto: step.photo != null,
                        onPicked: (bytes) =>
                            controller.attachStepPhoto(step.id, bytes),
                        onRemove: () => controller.removeStepPhoto(step.id),
                      );
                    }
                  : null,
              onRemovePhoto: () =>
                  controller.removeStepPhoto(state.draftSnapshot.steps[i].id),
              onRetryPhoto: () =>
                  controller.retryStepPhoto(state.draftSnapshot.steps[i].id),
              onPhotoAltTextChanged: (val) => controller.updateStepAltText(
                state.draftSnapshot.steps[i].id,
                val,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStagingContent(BuildContext context, RecipeEditorState state) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(
      recipeEditorControllerProvider(widget.args).notifier,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Live Visual Culinary Diff Card (Edit Mode)
        if (!state.isCreateMode && state.diff != null) ...[
          CulinaryVisualDiffCard(
            diff: state.diff!,
            parentShortHash:
                state.expectedHeadCommitId != null &&
                    state.expectedHeadCommitId!.length >= 7
                ? state.expectedHeadCommitId!.substring(0, 7)
                : state.expectedHeadCommitId,
          ),
          const SizedBox(height: GastroSpacing.lgValue),
        ],

        if (state.hasActiveUploads) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: GastroSpacing.smValue),
            child: Text(
              l10n.recipeEditorWaitForUploads,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ],

        // Tasting Note Commit Card
        TastingNoteCommitCard(
          isCreateMode: state.isCreateMode,
          whatChanged: state.whatChanged,
          tastingNote: state.tastingNote,
          onWhatChangedChanged: controller.setWhatChanged,
          onTastingNoteChanged: controller.setTastingNote,
          canSubmit: state.canSubmit,
          isSubmitting: state.isSubmitting,
          onSubmit: () => _handleSubmit(state),
          hasChanges: state.hasChanges,
        ),
      ],
    );
  }
}
