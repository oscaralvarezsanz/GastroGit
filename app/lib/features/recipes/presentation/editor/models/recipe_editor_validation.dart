import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/services/slug_generators.dart';

/// Pure domain validator for recipe editor snapshot invariants (ADR-006..ADR-009).
abstract final class RecipeEditorValidation {
  static const int maxPhotosPerSnapshot = 15;
  static const int maxAltTextLength = 200;

  /// Validates [snapshot] according to culinary domain rules.
  /// If [isCreate] is true, checks that [recipeName] is non-empty.
  static List<String> validateSnapshot(
    RecipeSnapshotView snapshot, {
    bool isCreate = false,
    String? recipeName,
  }) {
    final errors = <String>[];

    void validatePhotoAltText(String? altText, String label) {
      if (altText == null) return;
      if (altText.length > maxAltTextLength) {
        errors.add(
          'Alt text must be at most $maxAltTextLength characters ($label)',
        );
      }
      if (altText.contains('|')) {
        errors.add("Character '|' is not allowed in photo alt text ($label)");
      }
    }

    if (isCreate) {
      if (recipeName == null || recipeName.trim().isEmpty) {
        errors.add('Recipe name cannot be empty');
      }
    }

    // Ingredients invariants
    if (snapshot.ingredients.isEmpty) {
      errors.add('At least one ingredient is required');
    } else {
      final seenSlugs = <String>{};
      var anchorCount = 0;

      for (final ing in snapshot.ingredients) {
        final nameTrimmed = ing.name.trim();
        if (nameTrimmed.isEmpty) {
          errors.add('Ingredient name cannot be empty');
        } else {
          String slug;
          try {
            slug = ing.slug.isNotEmpty
                ? ing.slug
                : IngredientSlugGenerator.fromName(nameTrimmed);
          } catch (_) {
            slug = nameTrimmed.toLowerCase();
          }

          if (seenSlugs.contains(slug)) {
            errors.add('Duplicate ingredient: $nameTrimmed');
          } else {
            seenSlugs.add(slug);
          }
        }

        if (ing.anchor) {
          anchorCount++;
          if (ing.optional) {
            errors.add('Anchor ingredient cannot be optional (${ing.name})');
          }
          if (ing.quantity.unitCode.toLowerCase() == 'to_taste') {
            errors.add(
              'Anchor ingredient cannot be unmeasured to_taste (${ing.name})',
            );
          }
        }

        if (ing.quantity.unitCode.toLowerCase() != 'to_taste') {
          final amt = ing.quantity.amount;
          if (amt == null || amt <= 0) {
            errors.add('Quantity must be greater than zero for ${ing.name}');
          } else {
            // max 3 decimal places
            final rounded = (amt * 1000).round() / 1000;
            if ((amt - rounded).abs() > 1e-6) {
              errors.add(
                'Quantity must have at most 3 decimal places for ${ing.name}',
              );
            }
          }
        }

        if (ing.name.contains('|') ||
            (ing.preparation?.contains('|') ?? false)) {
          errors.add("Character '|' is not allowed in ingredient fields");
        }
      }

      if (anchorCount > 1) {
        errors.add(
          'At most one anchor ingredient allowed (found $anchorCount)',
        );
      }
    }

    // Steps invariants
    if (snapshot.steps.isEmpty) {
      errors.add('At least one step is required');
    } else {
      for (final step in snapshot.steps) {
        if (step.instruction.trim().isEmpty) {
          errors.add('Step instruction cannot be empty (Step ${step.number})');
        }
        if (step.instruction.contains('|')) {
          errors.add(
            "Character '|' is not allowed in step instructions (Step ${step.number})",
          );
        }
        validatePhotoAltText(step.photo?.altText, 'Step ${step.number}');
      }
    }

    // Media invariants
    final photoCount =
        (snapshot.coverPhoto != null ? 1 : 0) +
        snapshot.steps.where((s) => s.photo != null).length;
    if (photoCount > maxPhotosPerSnapshot) {
      errors.add(
        'At most $maxPhotosPerSnapshot photos are allowed per recipe snapshot (found $photoCount)',
      );
    }
    validatePhotoAltText(snapshot.coverPhoto?.altText, 'cover photo');

    // Metadata invariants
    final meta = snapshot.metadata;
    if (meta.servings < 1 || meta.servings > 100) {
      errors.add('Servings must be between 1 and 100');
    }

    final totalTime = (meta.prepTimeMinutes ?? 0) + (meta.cookTimeMinutes ?? 0);
    if (totalTime <= 0) {
      errors.add('Total time (prep + cook) must be greater than zero');
    }

    if (meta.notes != null && meta.notes!.contains('|')) {
      errors.add("Character '|' is not allowed in recipe notes");
    }

    return errors;
  }
}
