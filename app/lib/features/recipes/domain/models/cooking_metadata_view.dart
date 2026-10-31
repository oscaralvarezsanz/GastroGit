import 'package:freezed_annotation/freezed_annotation.dart';

part 'cooking_metadata_view.freezed.dart';

/// Immutable domain model for cooking metadata (ADR-009).
@freezed
class CookingMetadataView with _$CookingMetadataView {
  const factory CookingMetadataView({
    required int servings,
    int? prepTimeMinutes,
    int? cookTimeMinutes,
    required String difficulty,
    String? notes,
  }) = _CookingMetadataView;
}
