import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';

/// Pure domain service for read-only servings multiplier and Baker's percentages (ADR-019 §5).
abstract final class DisplayScalingService {
  static const Set<String> _massUnits = {'mg', 'g', 'kg'};

  static const Map<String, double> _massToGramFactors = {
    'mg': 0.001,
    'g': 1.0,
    'kg': 1000.0,
  };

  /// Scales [snapshot] by [multiplier] without mutating the underlying commit.
  ///
  /// Throws [ArgumentError] if [multiplier] is less than or equal to zero.
  static RecipeSnapshotView scaleByMultiplier(
    RecipeSnapshotView snapshot,
    double multiplier,
  ) {
    if (multiplier <= 0) {
      throw ArgumentError.value(
        multiplier,
        'multiplier',
        'Scaling multiplier must be greater than zero',
      );
    }

    final originalServings = snapshot.metadata.servings;
    final newServings = (originalServings * multiplier).round().clamp(1, 9999);

    final scaledIngredients = snapshot.ingredients.map((ing) {
      final currentAmount = ing.quantity.amount;
      if (currentAmount == null) {
        // to_taste remains unscaled
        return ing;
      }

      final rawScaled = currentAmount * multiplier;
      // Round to at most 3 decimals with trailing zeros stripped per ADR-006
      final scaledAmount = double.parse(rawScaled.toStringAsFixed(3));

      return ing.copyWith(
        quantity: ing.quantity.copyWith(amount: scaledAmount),
      );
    }).toList();

    return snapshot.copyWith(
      metadata: snapshot.metadata.copyWith(servings: newServings),
      ingredients: scaledIngredients,
    );
  }

  /// Computes Baker's Percentages relative to the single [anchor] ingredient.
  ///
  /// Returns empty map `{}` if no anchor exists or if anchor is not measured in a mass unit (`mg`, `g`, `kg`).
  static Map<String, double> computeBakersPercentages(
    List<IngredientView> ingredients,
  ) {
    final anchorList = ingredients.where((ing) => ing.anchor).toList();
    if (anchorList.isEmpty) return const {};

    final anchor = anchorList.first;
    final anchorUnit = anchor.quantity.unitCode.toLowerCase();
    final anchorAmount = anchor.quantity.amount;

    if (!_massUnits.contains(anchorUnit) ||
        anchorAmount == null ||
        anchorAmount <= 0) {
      return const {};
    }

    final anchorFactor = _massToGramFactors[anchorUnit]!;
    final anchorGrams = anchorAmount * anchorFactor;
    if (anchorGrams <= 0) return const {};

    final result = <String, double>{};

    for (final ing in ingredients) {
      final unit = ing.quantity.unitCode.toLowerCase();
      final amount = ing.quantity.amount;

      if (_massUnits.contains(unit) && amount != null && amount > 0) {
        final factor = _massToGramFactors[unit]!;
        final grams = amount * factor;
        final percent = (grams / anchorGrams) * 100.0;
        // Clean rounding to at most 2 decimals
        final roundedPercent = double.parse(percent.toStringAsFixed(2));
        result[ing.slug] = roundedPercent;
      }
    }

    return result;
  }
}
