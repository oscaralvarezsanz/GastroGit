import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/services/connected_step_parser.dart';
import 'package:gastrogit/features/recipes/domain/services/culinary_snapshot_comparator.dart';
import 'package:gastrogit/features/recipes/presentation/editor/models/recipe_editor_validation.dart';

part 'recipe_editor_state.freezed.dart';

/// State of the Recipe Editor and Commit Composer.
@freezed
class RecipeEditorState with _$RecipeEditorState {
  const factory RecipeEditorState({
    required bool isCreateMode,
    @Default('') String recipeName,
    @Default('') String recipeDescription,
    @Default(true) bool isPublic,
    @Default('Initial recipe') String initialCommitMessage,
    @Default('') String whatChanged,
    @Default('') String tastingNote,
    RecipeSnapshotView? baseSnapshot,
    required RecipeSnapshotView draftSnapshot,
    String? expectedHeadCommitId,
    @Default('main') String activeBranchName,
    @Default(false) bool isSubmitting,
    String? errorMessage,
    @Default(false) bool hasConflict,
    String? conflictSuggestedBranch,
  }) = _RecipeEditorState;

  const RecipeEditorState._();

  /// Live visual culinary diff against the base commit snapshot.
  CulinaryVisualDiff? get diff => baseSnapshot != null
      ? CulinarySnapshotComparator.compare(baseSnapshot!, draftSnapshot)
      : null;

  /// True if the working snapshot has culinary modifications vs base commit.
  bool get hasChanges => isCreateMode ? true : (diff?.hasChanges ?? false);

  /// Unreferenced ingredients across step instructions.
  List<IngredientView> get unusedIngredients =>
      ConnectedStepParser.findUnusedIngredients(
        draftSnapshot.ingredients,
        draftSnapshot.steps,
      );

  /// Live validation errors against ADR-006..ADR-009 invariants.
  List<String> get validationErrors => RecipeEditorValidation.validateSnapshot(
    draftSnapshot,
    isCreate: isCreateMode,
    recipeName: recipeName,
  );

  /// Whether current snapshot and form inputs are valid.
  bool get isValid => validationErrors.isEmpty;

  /// Whether the chef can trigger submission.
  bool get canSubmit {
    if (isSubmitting) return false;
    if (!isValid) return false;
    if (isCreateMode) return true;
    return hasChanges && whatChanged.trim().isNotEmpty;
  }
}
