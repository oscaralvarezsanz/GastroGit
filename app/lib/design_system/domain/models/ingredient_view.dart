import 'package:freezed_annotation/freezed_annotation.dart';
import 'quantity_view.dart';

part 'ingredient_view.freezed.dart';

/// Immutable presentation model for a recipe ingredient (ADR-007).
@freezed
class IngredientView with _$IngredientView {
  const factory IngredientView({
    required String slug,
    required String name,
    required QuantityView quantity,
    String? preparation,
    @Default(false) bool optional,
    @Default(false) bool anchor,
  }) = _IngredientView;
}
