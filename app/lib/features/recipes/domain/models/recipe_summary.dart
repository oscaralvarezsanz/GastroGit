import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gastrogit/design_system/domain/models/media_ref_view.dart';

part 'recipe_summary.freezed.dart';

/// Immutable domain model for a recipe summary in listing/cards (ADR-010).
@freezed
class RecipeSummary with _$RecipeSummary {
  const factory RecipeSummary({
    required String id,
    required String ownerId,
    required String ownerHandle,
    MediaRefView? ownerAvatar,
    required String name,
    required String slug,
    String? description,
    required bool isPublic,
    String? defaultBranchId,
    MediaRefView? coverPhoto,
    required DateTime createdAt,
  }) = _RecipeSummary;
}
