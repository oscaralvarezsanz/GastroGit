import 'package:freezed_annotation/freezed_annotation.dart';

part 'recipe_editor_args.freezed.dart';

/// Arguments identifying create mode vs edit mode for the recipe editor.
@freezed
class RecipeEditorArgs with _$RecipeEditorArgs {
  const factory RecipeEditorArgs({
    String? owner,
    String? slug,
    String? branch,
  }) = _RecipeEditorArgs;

  const RecipeEditorArgs._();

  /// True when creating a brand-new recipe (`/recipes/new`).
  bool get isCreate => owner == null || slug == null;
}
