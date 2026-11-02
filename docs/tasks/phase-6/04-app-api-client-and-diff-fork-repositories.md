# Task 04 — App OpenAPI Client Regeneration, Diff/Fork Domain Models, Normalized Comparator & Repositories

- **Phase:** Phase 6 — Semantic Diff & Forks
- **Area:** `app/packages/gastrogit_api`, `app/lib/features/recipes/{domain,data}`, `app/lib/features/explore/data`
- **Decision Record:** [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md), [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md)
- **Depends On:** [Task 03](03-diff-and-fork-openapi-and-backend-api.md)
- **Suggested Branch:** `feat/app-diff-and-fork-data-layer`

---

## 1. Objective

Update the Flutter data and domain layers to consume the Phase 6 OpenAPI contract and keep client-side staging diffs 100 % consistent with the backend semantic diff engine ([ADR-021 §§2–4](../../decisions/021-phase-6-semantic-diff-and-forks.md)):

1. **Regenerate `app/packages/gastrogit_api`** from `api/openapi.yaml` (`forkRecipe`, `listRecipeForks`, `compareCommits`, `ForkAttributionResponse`, `RecipeDiffResponse`).
2. **Fork Attribution & Diff Domain Models (`@freezed`):**
   - Add `ForkAttributionView` and `int forkCount` to `RecipeSummary` and `RecipeDetail`.
   - Create `RecipeDiffView` and its child value objects (`DiffCommitRefView`, `DiffSummaryView`, `IngredientDeltaView`, `QuantityDeltaView`, `StepDeltaView`, `TemperatureDeltaView`, `MetadataDeltaView`) in `app/lib/features/recipes/domain/models/diff/`.
3. **Upgrade Client-Side `CulinarySnapshotComparator`:**
   - Enhance `CulinarySnapshotComparator` in `app/lib/features/recipes/domain/services/culinary_snapshot_comparator.dart` with:
     - **Same-dimension unit normalisation** (`0.15 kg ≡ 150 g`, `2 tbsp ≡ 30 ml`) so changing `150 g` to `0.15 kg` in the Recipe Editor is recognised as semantically equal (`0` quantity delta), while `0.1 kg → 150 g` displays `+50 g (+50%)`.
     - **Hybrid step matching (`D6`):** `StepId` match pass followed by normalised Levenshtein text similarity (`>= 0.75`) pass on unmatched steps.
4. **Repository Methods (`RecipesRepository` & `CommitsRepository`):**
   - `RecipesRepository.forkRecipe(...)` and `RecipesRepository.listRecipeForks(...)`.
   - `CommitsRepository.compareCommits({required String owner, required String slug, required String base, required String target})`.

---

## 2. Constraints

1. **Strict Import Hygiene (`test/architecture/import_rules_test.dart`):**
   - Only `lib/core/network/` and `lib/features/*/data/` may import `package:gastrogit_api/gastrogit_api.dart`.
   - All domain models in `lib/features/recipes/domain/` use `@freezed` and pure Dart types.
2. **Parity Between Backend & Client Unit Normalisation:**
   - Mass scale factors to `g`: `mg = 0.001`, `g = 1`, `kg = 1000`.
   - Volume scale factors to `ml`: `ml = 1`, `cl = 10`, `dl = 100`, `l = 1000`, `tsp = 5`, `tbsp = 15`, `cup = 240`.

---

## 3. Files to Create / Modify

```text
app/packages/gastrogit_api/                                           (REGENERATE via tool/openapi/generate_api.ps1)

app/lib/features/
├── recipes/
│   ├── domain/
│   │   ├── models/
│   │   │   ├── fork_attribution_view.dart                            (CREATE)
│   │   │   ├── recipe_summary.dart                                   (MODIFY — add forkAttribution?)
│   │   │   ├── recipe_detail.dart                                    (MODIFY — add forkCount)
│   │   │   └── diff/
│   │   │       ├── diff_commit_ref_view.dart                         (CREATE)
│   │   │       ├── recipe_diff_view.dart                             (CREATE)
│   │   │       ├── ingredient_delta_view.dart                        (CREATE)
│   │   │       ├── step_delta_view.dart                              (CREATE)
│   │   │       └── metadata_delta_view.dart                          (CREATE)
│   │   └── services/
│   │       ├── culinary_unit_normalizer.dart                         (CREATE)
│   │       └── culinary_snapshot_comparator.dart                     (MODIFY)
│   └── data/
│       ├── mappers/
│       │   └── recipe_dto_mapper.dart                                (MODIFY)
│       ├── recipes_repository.dart                                   (MODIFY)
│       └── commits_repository.dart                                   (MODIFY)
└── explore/
    └── data/
        └── explore_repository.dart                                   (MODIFY — map forkAttribution on summary if present)

app/test/features/recipes/
├── domain/services/
│   ├── culinary_unit_normalizer_test.dart                            (CREATE)
│   └── culinary_snapshot_comparator_test.dart                        (MODIFY)
└── data/
    ├── recipe_dto_mapper_test.dart                                   (MODIFY)
    ├── recipes_repository_test.dart                                  (MODIFY)
    └── commits_repository_test.dart                                  (MODIFY)
```

---

## 4. Detailed Specifications

### 4.1 `ForkAttributionView` (`app/lib/features/recipes/domain/models/fork_attribution_view.dart`)
- `@freezed class ForkAttributionView`:
  - `String? forkedFromRecipeId`
  - `String? forkedFromCommitId`
  - `required String sourceOwnerHandle`
  - `required String sourceRecipeSlug`
  - `required String sourceRecipeName`
  - `required String sourceCommitHash`
- Helper getters:
  - `bool get isSourceRecipeDeleted => forkedFromRecipeId == null;`
  - `String get shortSourceCommitHash => sourceCommitHash.length > 7 ? sourceCommitHash.substring(0, 7) : sourceCommitHash;`
  - `String get sourceAddress => '$sourceOwnerHandle/$sourceRecipeSlug';`

### 4.2 `RecipeDiffView` & Child Models (`app/lib/features/recipes/domain/models/diff/`)
- `DiffCommitRefView`: `{ownerHandle, recipeSlug, recipeId, commitId, commitHash, rawMessage, headline, tastingNote, createdAt}` (parsed via `TastingNoteMessageCodec.parse(rawMessage)`).
- `DiffSummaryView`: `{addedIngredients, removedIngredients, modifiedIngredients, addedSteps, removedSteps, modifiedSteps, reorderedSteps, metadataChanged}`.
- `IngredientDeltaView`: `{slug, changeType (added|removed|modified), baseIngredient?, targetIngredient?, quantityDelta?, nameChanged, preparationChanged, optionalChanged, anchorChanged}`.
- `QuantityDeltaView`: `{normalizedBaseAmount?, normalizedTargetAmount?, deltaAmount?, comparisonUnit?, percentageChange?, semanticallyEqual, dimensionOrUnitIncompatible}`.
- `StepDeltaView`: `{stepId, changeType (added|removed|modified|reordered), matchStrategy (stepId|textSimilarity|unmatched), matchConfidence, baseStep?, targetStep?, instructionChanged, reordered, durationChanged, durationDeltaSeconds?, temperatureChanged, temperatureDelta?}`.
- `TemperatureDeltaView`: `{baseTemperature?, targetTemperature?, deltaDegreesInTargetUnit?, unitChanged}`.
- `MetadataDeltaView`: `{baseMetadata, targetMetadata, servingsDelta?, prepTimeDeltaMinutes?, cookTimeDeltaMinutes?, difficultyChanged, notesChanged, hasChanges}`.
- `RecipeDiffView`: `{baseCommit, targetCommit, hasChanges, summary, ingredientDeltas, stepDeltas, metadataDelta}`.

### 4.3 `CulinaryUnitNormalizer` & `CulinarySnapshotComparator`
- `CulinaryUnitNormalizer`:
  - Pure-Dart equivalent of backend `UnitNormalisationService`:
    - `bool areSemanticallyEqual(QuantityView a, QuantityView b)`
    - `NormalizedQuantityComparison compare(QuantityView base, QuantityView target)`
- Update `CulinarySnapshotComparator.compare(RecipeSnapshotView base, RecipeSnapshotView target)`:
  - Use `CulinaryUnitNormalizer.compare(...)` so `0.15 kg` vs `150 g` is treated as equal and `0.1 kg → 150 g` produces `+50 g (+50%)`.
  - Add Pass 2 normalised Levenshtein similarity (`>= 0.75`) on unmatched steps after Pass 1 (`StepId`).

### 4.4 `RecipesRepository` & `CommitsRepository` Additions
1. `RecipesRepository`:
   - `Future<Result<RecipeDetail, AppFailure>> forkRecipe({required String owner, required String slug, String? name, String? branch, String? description, bool? isPublic})`
   - `Future<Result<CursorPage<RecipeSummary>, AppFailure>> listRecipeForks({required String owner, required String slug, String? cursor, int limit = 20})`
2. `CommitsRepository`:
   - `Future<Result<RecipeDiffView, AppFailure>> compareCommits({required String owner, required String slug, required String base, required String target})`

---

## 5. Required Test Scenarios

1. **`culinary_unit_normalizer_test.dart` & `culinary_snapshot_comparator_test.dart`:**
   - `0.15 kg` vs `150 g` produces `hasChanges == false` in `CulinarySnapshotComparator`.
   - `0.1 kg` → `150 g` produces an `increased` shift of `+50 g (+50%)`.
   - Unmatched step IDs with `>= 0.75` text similarity pair as a modified step instead of removed + added.
2. **`recipe_dto_mapper_test.dart`, `recipes_repository_test.dart` & `commits_repository_test.dart`:**
   - Maps `WebForkAttributionResponse` (both with live `forkedFromRecipeId` and with `null` `forkedFromRecipeId` when upstream is deleted) to `ForkAttributionView`.
   - Maps `WebRecipeDiffResponse` to `RecipeDiffView` (including `TastingNoteMessageCodec` headline/tastingNote extraction on `baseCommit` and `targetCommit`).
   - `forkRecipe`, `listRecipeForks`, and `compareCommits` return `Success` on `200`/`201` and typed `AppFailure` on `403`/`404`/`409`.

---

## 6. Verification Checklist

Run from `app/`:

```powershell
.\tool\openapi\generate_api.ps1
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --exclude-tags golden
```

- [ ] `app/packages/gastrogit_api` regenerates cleanly.
- [ ] All unit tests and `test/architecture/import_rules_test.dart` pass with zero analyzer issues.
