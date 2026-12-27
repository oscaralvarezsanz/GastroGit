import 'package:gastrogit/core/network/media_ref_mapper.dart';
import 'package:gastrogit/core/network/recipe_summary_mapper.dart';
import 'package:gastrogit/design_system/domain/models/branch_view.dart';
import 'package:gastrogit/design_system/domain/models/commit_view.dart';
import 'package:gastrogit/design_system/domain/models/ingredient_view.dart';
import 'package:gastrogit/design_system/domain/models/quantity_view.dart';
import 'package:gastrogit/design_system/domain/models/step_view.dart';
import 'package:gastrogit/design_system/domain/models/temperature_view.dart';
import 'package:gastrogit/features/recipes/domain/graph/commit_graph_layout_models.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/commit_history_page.dart';
import 'package:gastrogit/features/recipes/domain/models/cooking_metadata_view.dart';
import 'package:gastrogit/features/recipes/domain/models/cursor_page.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_detail.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_snapshot_view.dart';
import 'package:gastrogit/features/recipes/domain/models/recipe_summary.dart';
import 'package:gastrogit/features/recipes/domain/services/slug_generators.dart';
import 'package:gastrogit/features/recipes/domain/services/tasting_note_message_codec.dart';
import 'package:gastrogit_api/gastrogit_api.dart';

export 'package:gastrogit/core/network/media_ref_mapper.dart';
export 'package:gastrogit/core/network/recipe_summary_mapper.dart';

/// Extension methods for bidirectional DTO <-> Domain Model mapping (ADR-018 §3).
extension RecipeDetailResponseMapper on RecipeDetailResponse {
  RecipeDetail toDomain() {
    return RecipeDetail(
      summary: RecipeSummary(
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
      ),
      defaultBranchName: defaultBranchName,
      headCommit: headCommit.toCommitView(authorHandle: ownerHandle),
    );
  }
}

extension CommitSummaryResponseMapper on CommitSummaryResponse {
  CommitSummaryItem toDomain({String? authorHandle}) {
    final parsed = TastingNoteMessageCodec.parse(message);
    return CommitSummaryItem(
      id: id,
      hash: commitHash,
      message: message,
      headline: parsed.headline.isNotEmpty ? parsed.headline : message,
      tastingNote: parsed.tastingNote,
      authorId: authorId,
      authorHandle: authorHandle,
      parentId: parentId,
      mergeParentId: mergeParentId,
      createdAt: createdAt,
      isMerge: mergeParentId != null,
    );
  }

  CommitView toCommitView({String? authorHandle}) {
    return CommitView(
      hash: commitHash,
      message: message,
      authorHandle: authorHandle,
      createdAt: createdAt,
      isMerge: mergeParentId != null,
    );
  }
}

extension CommitDetailResponseMapper on CommitDetailResponse {
  CommitDetail toDomain() {
    final parsed = TastingNoteMessageCodec.parse(message);
    return CommitDetail(
      id: id,
      recipeId: recipeId,
      authorId: authorId,
      parentId: parentId,
      mergeParentId: mergeParentId,
      hash: commitHash,
      rawMessage: message,
      headline: parsed.headline,
      tastingNote: parsed.tastingNote,
      snapshot: snapshot.toDomain(),
      createdAt: createdAt,
    );
  }
}

extension QuantityMapper on Quantity {
  QuantityView toDomain() {
    return QuantityView(amount: amount?.toDouble(), unitCode: unit);
  }
}

extension QuantityViewMapper on QuantityView {
  Quantity toDto() {
    return Quantity(amount: amount, unit: unitCode);
  }
}

extension RecipeIngredientMapper on RecipeIngredient {
  IngredientView toDomain() {
    final derivedSlug = slug != null && slug!.isNotEmpty
        ? slug!
        : IngredientSlugGenerator.fromName(name);

    return IngredientView(
      slug: derivedSlug,
      name: name,
      quantity: quantity.toDomain(),
      preparation: preparation,
      optional: optional ?? false,
      anchor: anchor ?? false,
    );
  }
}

extension IngredientViewMapper on IngredientView {
  RecipeIngredient toDto() {
    return RecipeIngredient(
      slug: slug,
      name: name,
      quantity: quantity.toDto(),
      preparation: preparation,
      optional: optional,
      anchor: anchor,
    );
  }
}

extension TemperatureMapper on Temperature {
  TemperatureView toDomain() {
    return TemperatureView(
      degrees: degrees,
      unit: unit == TemperatureUnit.C
          ? TemperatureUnitView.c
          : TemperatureUnitView.f,
    );
  }
}

extension TemperatureViewMapper on TemperatureView {
  Temperature toDto() {
    return Temperature(
      degrees: degrees,
      unit: unit == TemperatureUnitView.c
          ? TemperatureUnit.C
          : TemperatureUnit.F,
    );
  }
}

extension CookingStepMapper on CookingStep {
  StepView toDomain() {
    return StepView(
      id: id,
      number: stepNumber,
      instruction: instruction,
      durationSeconds: durationSeconds,
      temperature: temperature?.toDomain(),
      photo: photo?.toDomain(),
    );
  }
}

extension StepViewMapper on StepView {
  CookingStep toDto() {
    return CookingStep(
      id: id,
      stepNumber: number,
      instruction: instruction,
      durationSeconds: durationSeconds,
      temperature: temperature?.toDto(),
      photo: photo?.toDto(),
    );
  }
}

extension CookingMetadataMapper on CookingMetadata {
  CookingMetadataView toDomain() {
    return CookingMetadataView(
      servings: servings,
      prepTimeMinutes: prepTimeMinutes,
      cookTimeMinutes: cookTimeMinutes,
      difficulty: difficulty.name.toLowerCase(),
      notes: notes,
    );
  }
}

extension CookingMetadataViewMapper on CookingMetadataView {
  CookingMetadata toDto() {
    return CookingMetadata(
      servings: servings,
      prepTimeMinutes: prepTimeMinutes ?? 0,
      cookTimeMinutes: cookTimeMinutes ?? 0,
      difficulty: Difficulty.values.firstWhere(
        (d) => d.name.toLowerCase() == difficulty.toLowerCase(),
        orElse: () => Difficulty.MEDIUM,
      ),
      notes: notes,
    );
  }
}

extension RecipeSnapshotMapper on RecipeSnapshot {
  RecipeSnapshotView toDomain() {
    return RecipeSnapshotView(
      ingredients: ingredients.map((i) => i.toDomain()).toList(),
      steps: steps.map((s) => s.toDomain()).toList(),
      metadata: metadata.toDomain(),
      coverPhoto: coverPhoto?.toDomain(),
    );
  }
}

extension RecipeSnapshotViewMapper on RecipeSnapshotView {
  RecipeSnapshot toDto() {
    return RecipeSnapshot(
      ingredients: ingredients.map((i) => i.toDto()).toList(),
      steps: steps.map((s) => s.toDto()).toList(),
      metadata: metadata.toDto(),
      coverPhoto: coverPhoto?.toDto(),
    );
  }
}

extension BranchResponseMapper on BranchResponse {
  BranchView toDomain({bool isDefault = false, int laneIndex = 0}) {
    return BranchView(
      name: name,
      isDefault: isDefault,
      laneIndex: laneIndex,
      headCommitId: headCommitId,
    );
  }
}

extension RecipePageResponseMapper on RecipePageResponse {
  CursorPage<RecipeSummary> toDomain() {
    return CursorPage<RecipeSummary>(
      items: items.map((r) => r.toDomain()).toList(),
      nextCursor: nextCursor,
      hasMore: hasMore,
    );
  }
}

extension CommitHistoryResponseMapper on CommitHistoryResponse {
  CommitHistoryPage toDomain({String defaultBranchName = 'main'}) {
    // Assign deterministic laneIndex (0..5): defaultBranch gets 0, others get 1..5
    var nonDefaultCounter = 0;
    final mappedBranches = branches.map((b) {
      final isDefault = b.name == defaultBranchName;
      if (isDefault) {
        return b.toDomain(isDefault: true, laneIndex: 0);
      }
      final lane = (nonDefaultCounter % 5) + 1;
      nonDefaultCounter++;
      return b.toDomain(isDefault: false, laneIndex: lane);
    }).toList();

    return CommitHistoryPage(
      commits: commits.map((c) => c.toDomain()).toList(),
      branches: mappedBranches,
      nextCursor: nextCursor,
      hasMore: hasMore,
    );
  }
}
