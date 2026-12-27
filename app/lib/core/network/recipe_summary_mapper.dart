import 'package:gastrogit/core/network/media_ref_mapper.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

/// Shared mapping from [RecipeSummaryResponse] DTO to [RecipeSummary] domain
/// model so multiple feature data layers reuse one definition without violating
/// cross-feature data import rules.
extension RecipeSummaryResponseMapper on RecipeSummaryResponse {
  RecipeSummary toDomain() {
    return RecipeSummary(
      id: id,
      ownerId: ownerId,
      ownerHandle: ownerHandle,
      ownerAvatar: ownerAvatar?.toDomain(),
      name: name,
      slug: slug,
      description: description,
      isPublic: visibility == RecipeVisibility.PUBLIC,
      defaultBranchId: defaultBranchId,
      coverPhoto: coverPhoto?.toDomain(),
      createdAt: createdAt,
    );
  }
}
