import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'cooking_metadata_view.dart';

part 'recipe_snapshot_view.freezed.dart';

/// Immutable domain model for a recipe snapshot (ADR-009).
@freezed
class RecipeSnapshotView with _$RecipeSnapshotView {
  const factory RecipeSnapshotView({
    required List<IngredientView> ingredients,
    required List<StepView> steps,
    required CookingMetadataView metadata,
    MediaRefView? coverPhoto,
  }) = _RecipeSnapshotView;
}
