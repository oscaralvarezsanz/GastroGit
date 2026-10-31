# Task 01 — Culinary Domain Services, Mappers & Repositories

- **Phase:** Phase 4 — MVP Features in the App
- **Area:** `app/lib/features/recipes/{domain,data}`, `app/lib/features/explore/data`, `app/lib/features/profile/data`
- **Decision Record:** [ADR-006](../../decisions/006-quantities-and-units.md)–[ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)
- **Depends On:** Phase 3 ([Task 06](../phase-3/06-domain-components.md), [Task 07](../phase-3/07-api-client-networking-offline.md))
- **Suggested Branch:** `feat/app-culinary-domain-and-repos`

---

## 1. Objective

Build the pure-Dart culinary domain services and typed data repositories that power every Phase 4 screen while respecting the strict architectural boundary from [ADR-018 §1 & §3](../../decisions/018-flutter-app-shell-architecture.md) (widgets and controllers never import `package:gastrogit_api`):

1. **Immutable Feature Domain Models** (`RecipeSummary`, `RecipeDetail`, `CookingMetadataView`, `RecipeSnapshotView`, `CommitDetail`, `CommitHistoryPage`, `CursorPage<T>`, `ChefProfile`).
2. **Pure Culinary Domain Services ([ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)):**
   - `IngredientSlugGenerator` & `RecipeSlugGenerator` & `BranchSlugGenerator` (matching backend NFD + ligature normalisation rules in ADR-007, ADR-010, ADR-012).
   - `TastingNoteMessageCodec` (encodes and parses the two-prompt *"What changed?"* + *"Why? / Tasting Note"* commit message within the 500-char whitespace-normalised `Commit.message` contract).
   - `ConnectedStepParser` (parses `@<ingredient-slug>`, `[10 min]` duration tokens, and `180°C` / `350°F` temperature tokens in `CookingStep.instruction`, resolves live ingredient quantities, and computes unused-ingredient coverage).
   - `CulinarySnapshotComparator` (compares a working or child `RecipeSnapshotView` against its base `RecipeSnapshotView` to produce **Ingredient Shift Chips** and **Technique Delta Highlights**, and detects no-op snapshots).
   - `DisplayScalingService` (computes read-only scaled `QuantityView` amounts for `0.5×`, `1×`, `2×`, or custom servings, plus **Baker's Percentages** relative to the `anchor` mass ingredient).
3. **Data Repositories (`ExploreRepository`, `RecipesRepository`, `CommitsRepository`, `BranchesRepository`, `ProfileRepository`):** wrap `GastroGitApi` with `guardApiCall` (`Result<T, AppFailure>`) and map generated DTOs to domain models.

---

## 2. Constraints

1. **Strict Import Hygiene (`test/architecture/import_rules_test.dart`):**
   - Only `lib/core/network/` and `lib/features/*/data/` may import `package:gastrogit_api/gastrogit_api.dart`.
   - `lib/features/*/domain/` is pure Dart + `freezed_annotation` + `lib/design_system/domain/models/` (`QuantityView`, `IngredientView`, `StepView`, `TemperatureView`, `CommitView`, `BranchView`).
2. **Exact Backend Invariant Parity:**
   - Slug normalisation (`IngredientSlugGenerator.fromName`) must strip combining marks, map `ß→ss`, `æ→ae`, `œ→oe`, `ø→o`, `ł→l`, lowercase, collapse non-`[a-z0-9]` runs to `-`, and trim leading/trailing `-` (ADR-007).
   - `TastingNoteMessageCodec.encode(whatChanged: ..., tastingNote: ...)` collapses internal whitespace (`\s+` → `" "`), joins non-empty `tastingNote` with `" — Why: "`, and enforces total length `1..500` chars (ADR-011, ADR-019 §3).
   - `CulinarySnapshotComparator` must never rely on colour alone: every delta carries a semantic kind (`increased`, `decreased`, `added`, `removed`, `swapped`, `tempChanged`, `durationChanged`, `reordered`, `instructionRefined`) that maps to an explicit icon/sign (`+`, `−`, `⇄`, `🌡`, `⏱`, `↕`, `✎`).

---

## 3. Files to Create

```text
app/lib/features/
├── recipes/
│   ├── domain/
│   │   ├── models/
│   │   │   ├── cursor_page.dart                  # @freezed generic CursorPage<T> {items, nextCursor, hasMore}
│   │   │   ├── cooking_metadata_view.dart        # @freezed {servings, prepTimeMinutes, cookTimeMinutes, difficulty, notes}
│   │   │   ├── recipe_snapshot_view.dart         # @freezed {ingredients, steps, metadata}
│   │   │   ├── recipe_summary.dart               # @freezed {id, ownerId, ownerHandle, name, slug, description, isPublic, defaultBranchId, createdAt}
│   │   │   ├── recipe_detail.dart                # @freezed {summary, defaultBranchName, headCommit}
│   │   │   ├── commit_detail.dart                # @freezed {id, recipeId, authorId, parentId, mergeParentId, hash, rawMessage, headline, tastingNote, snapshot, createdAt}
│   │   │   └── commit_history_page.dart          # @freezed {commits, branches, nextCursor, hasMore}
│   │   └── services/
│   │       ├── slug_generators.dart              # IngredientSlugGenerator, RecipeSlugGenerator, BranchSlugGenerator
│   │       ├── tasting_note_message_codec.dart   # encode / parse "What changed? — Why: Tasting note"
│   │       ├── connected_step_parser.dart        # parses @slug mentions, [10 min] timers, 180°C temps & unused ingredients
│   │       ├── culinary_snapshot_comparator.dart # produces CulinaryVisualDiff (IngredientShift + TechniqueDelta)
│   │       └── display_scaling_service.dart      # read-only servings multiplier + Baker's % relative to anchor
│   └── data/
│       ├── mappers/
│       │   └── recipe_dto_mapper.dart            # pure DTO <-> domain model conversions
│       ├── recipes_repository.dart               # createRecipe, listMyRecipes, listUserRecipes, getRecipe, updateVisibility, deleteRecipe
│       ├── commits_repository.dart               # createCommit, getCommit, getRecipeHistory
│       └── branches_repository.dart              # listBranches, createBranch, deleteBranch
├── explore/
│   └── data/
│       └── explore_repository.dart               # exploreRecipes({query, cursor, limit})
└── profile/
    ├── domain/
    │   └── chef_profile.dart                     # @freezed {id, handle, displayName, email?, createdAt}
    └── data/
        └── profile_repository.dart               # getMyProfile, getPublicProfile(handle)

app/test/features/recipes/
├── domain/services/
│   ├── slug_generators_test.dart
│   ├── tasting_note_message_codec_test.dart
│   ├── connected_step_parser_test.dart
│   ├── culinary_snapshot_comparator_test.dart
│   └── display_scaling_service_test.dart
└── data/
    ├── recipe_dto_mapper_test.dart
    ├── recipes_repository_test.dart
    ├── commits_repository_test.dart
    └── branches_repository_test.dart
```

---

## 4. Detailed Specifications

### 4.1 `TastingNoteMessageCodec` (ADR-019 §3)
- Constant delimiter: `static const String delimiter = ' — Why: ';`
- `ParsedCommitMessage parse(String rawMessage)`:
  - Trims `rawMessage`.
  - If `rawMessage` contains `delimiter`, splits at the **first** occurrence into `headline` (trimmed) and `tastingNote` (trimmed; `null` if empty).
  - Otherwise `headline = rawMessage`, `tastingNote = null`.
- `String encode({required String whatChanged, String? tastingNote})`:
  - Collapses whitespace (`RegExp(r'\s+')` → `' '`) and trims both inputs.
  - Throws `FormatException` if `whatChanged` is empty.
  - If `tastingNote` is null or empty → returns `whatChanged` (validates length `<= 500`).
  - Otherwise returns `'$whatChanged$delimiter$tastingNote'` (validates total length `<= 500`).
- `int remainingCharacters({required String whatChanged, String? tastingNote})`: returns how many characters remain out of `500` (accounting for the `8`-char delimiter when `tastingNote` is non-empty).

### 4.2 `ConnectedStepParser` (ADR-019 §4)
- Parses `StepView.instruction` into an ordered list of `StepToken`s:
  - `TextToken(String text)`
  - `IngredientMentionToken(String rawToken, String slug, IngredientView? resolvedIngredient)` — matches `@([a-z0-9]+(?:-[a-z0-9]+)*)` (case-insensitive, normalized to lowercase slug) and resolves against the current `List<IngredientView>`.
  - `TimerToken(String rawToken, int durationSeconds)` — matches bracketed durations like `[35 min]`, `[8 m]`, `[45 s]`, `[1 h 30 min]`, `[1h 15m]`.
  - `TemperatureToken(String rawToken, TemperatureView temperature)` — matches inline temperatures like `180°C`, `180 °C`, `-18°C`, `350°F`, `350 °F` within valid ADR-008 bounds (`-50..500 °C`, `-58..932 °F`).
- Helper methods for the Recipe Editor:
  - `Set<String> extractMentionedSlugs(Iterable<StepView> steps)`
  - `List<IngredientView> findUnusedIngredients(List<IngredientView> ingredients, List<StepView> steps)` — returns ingredients whose `slug` does not appear in any step's `@<slug>` tokens (or exact case-insensitive name match as fallback for legacy un-tagged steps).
  - `int? inferDurationSeconds(String instruction)` — returns the first `TimerToken.durationSeconds` found in `instruction` so typing `[8 min]` can auto-populate `StepView.durationSeconds`.
  - `TemperatureView? inferTemperature(String instruction)` — returns the first `TemperatureToken.temperature` found in `instruction` so typing `180°C` can auto-populate `StepView.temperature`.

### 4.3 `CulinarySnapshotComparator` (ADR-019 §2)
- `CulinaryVisualDiff compare(RecipeSnapshotView base, RecipeSnapshotView target)`:
  - **Ingredients (`List<IngredientShift>`):**
    - Index `base.ingredients` and `target.ingredients` by `slug`.
    - If ` removedSlugs.length == 1 && addedSlugs.length == 1`: emit a single `IngredientShift.swapped(from: removedIngredient, to: addedIngredient)` (`⇄`).
    - Also detect **partial blend/swap**: if one ingredient's amount decreased while a new ingredient was added in the same unit dimension (e.g. `Pecorino Romano 50 g → 30 g` and `+ Grana Padano 20 g`), emit `IngredientShift.blended(reducedFrom: baseIng, reducedTo: targetIng, added: addedIng)` (`⇄`).
    - For remaining common slugs:
      - Compare `quantity` (normalising within the same metric dimension via base factors from ADR-006: `mg=0.001, g=1, kg=1000`; `ml=1, cl=10, dl=100, l=1000, tsp=5, tbsp=15, cup=240`) and `preparation` / `optional` / `anchor`.
      - Emit `IngredientShift.quantityChanged(before, after, deltaPercent, noteChanged)` (`+` when increased, `−` when decreased) or `IngredientShift.noteChanged(before, after)`.
    - For remaining added slugs: `IngredientShift.added(ingredient)` (`+`).
    - For remaining removed slugs: `IngredientShift.removed(ingredient)` (`−`).
  - **Steps (`List<TechniqueDelta>`):**
    - Match steps by `StepView.id`.
    - For matched steps, collect badges:
      - `TempDelta(TemperatureView? from, TemperatureView? to)` (`🌡`) if temperature changed.
      - `TimingDelta(int? fromSeconds, int? toSeconds)` (`⏱`) if `durationSeconds` changed.
      - `OrderDelta(int fromNumber, int toNumber)` (`↕`) if `number` changed.
      - `InstructionDelta(String before, String after)` (`✎`) if `instruction` changed.
    - For unmatched steps in `target`: `StepAddedDelta(StepView step)` (`+`).
    - For unmatched steps in `base`: `StepRemovedDelta(StepView step)` (`−`).
  - **Metadata (`List<MetadataDelta>`):**
    - Changes to `servings`, `prepTimeMinutes`, `cookTimeMinutes`, `difficulty`, or `notes`.
  - **`bool get hasChanges`:** returns `false` if and only if the canonical representation of `base` and `target` are identical (matching ADR-009 / ADR-011 no-op guard, where cosmetic ingredient reordering alone is **not** a semantic change).

### 4.4 `DisplayScalingService` (ADR-019 §5)
- `RecipeSnapshotView scaleByMultiplier(RecipeSnapshotView snapshot, double multiplier)`:
  - Validates `multiplier > 0`.
  - Scales `CookingMetadataView.servings` (rounded to nearest integer `>= 1`) and every `IngredientView` with a numeric `amount` (`amount * multiplier`, rounded to at most 3 decimals with trailing zeros stripped per ADR-006). `to_taste` (`amount == null`) stays unchanged.
- `Map<String, double> computeBakersPercentages(List<IngredientView> ingredients)`:
  - Finds the single `anchor == true` ingredient.
  - If no anchor exists or the anchor's unit is not in `MASS` (`mg`, `g`, `kg`), returns `{}`.
  - Converts anchor mass to grams (`anchorGrams`). For every ingredient in `ingredients` whose unit is in `MASS`, computes `(ingredientGrams / anchorGrams) * 100.0` (so the anchor itself is `100.0`).

### 4.5 Repositories & Riverpod Providers
- `ExploreRepository` (`exploreRepositoryProvider`): wraps `ExploreApi.exploreRecipes`.
- `RecipesRepository` (`recipesRepositoryProvider`): wraps `RecipesApi` (`createRecipe`, `listMyRecipes`, `listUserRecipes`, `getRecipe`, `updateRecipeVisibility`, `deleteRecipe`).
- `CommitsRepository` (`commitsRepositoryProvider`): wraps `CommitsApi` (`createCommit`, `getCommit`, `getRecipeHistory`), automatically decoding `Commit.message` via `TastingNoteMessageCodec.parse` and assigning deterministic `laneIndex` (`0..5`) to returned `BranchView`s (`defaultBranch` always gets `laneIndex = 0`).
- `BranchesRepository` (`branchesRepositoryProvider`): wraps `BranchesApi` (`listBranches`, `createBranch`, `deleteBranch`).
- `ProfileRepository` (`profileRepositoryProvider`): wraps `IdentityApi` (`getCurrentUser`, `getUserByHandle`).

---

## 5. Required Tests

1. **`slug_generators_test`:**
   - `"  Pecorino   Romano  "` → `"pecorino-romano"`, `"Jalapeño Ibérico (100%)"` → `"jalapeno-iberico-100"`, `"Soß & Æbleskiver"` → `"soss-aebleskiver"`.
   - `BranchSlugGenerator.fromExperimentTitle("🌶 Spicier & Extra Pepper!")` → `"exp/spicier-extra-pepper"` (valid under ADR-012 regex, ≤ 50 chars).
2. **`tasting_note_message_codec_test`:**
   - Round-trip encode & parse with both `whatChanged` and `tastingNote`.
   - Encode without `tastingNote` produces plain `whatChanged`; parsing a plain seed message (`"Initial recipe: traditional Roman Carbonara"`) returns `headline` and `tastingNote == null`.
   - Rejects total encoded length `> 500` chars.
3. **`connected_step_parser_test`:**
   - Parses `"Crisp @guanciale at 160°C for [8 min]"` into `[TextToken, IngredientMentionToken(guanciale, 150 g), TextToken, TemperatureToken(160 °C), TextToken, TimerToken(480s)]`.
   - `findUnusedIngredients` returns `[pecorino-romano]` when `@pecorino-romano` is absent from all steps.
4. **`culinary_snapshot_comparator_test`:**
   - Carbonara `c1 → c2`: detects `Guanciale: 100 g → 150 g (+50%)`, `Whole egg removed`, `Egg yolk: ×3 → ×4`.
   - Detects `⇄` blend when `Pecorino Romano` drops from `50 g` to `30 g` and `Grana Padano 20 g` is added.
   - Detects `🌡 TempDelta` (`180 °C → 160 °C`) and `⏱ TimingDelta` (`60 s → 180 s`) on matched `StepId`.
   - Returns `hasChanges == false` when two snapshots have identical content or only cosmetically reordered ingredients (ADR-009).
5. **`display_scaling_service_test`:**
   - `2.0×` scales `320 g Spaghetti` → `640 g`, `4 servings` → `8 servings`, leaves `Black pepper (to_taste)` unchanged.
   - `computeBakersPercentages` with `Spaghetti 320 g [anchor]` and `Guanciale 160 g` returns `{'spaghetti': 100.0, 'guanciale': 50.0}`.
6. **Repository & mapper unit tests** with `mocktail` verifying DTO mapping and `AppFailure` propagation.

---

## 6. Verification Checklist

```powershell
cd app
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test test/features/recipes/ test/architecture/import_rules_test.dart
```

- [ ] All domain service, mapper, repository, and architecture import tests pass with zero warnings.
