# ADR-021: Phase 6 Semantic Diff engine, unit normalisation, hybrid step matching, and Fork lineage

- **Status:** Accepted
- **Date:** 2026-11-02
- **Gate:** G1 / G2 / G3 / G4 / D5 (Fork storage) / D6 (Step matching) / R1 (Unit normalisation)
- **Feature / Phase:** Phase 6 – Semantic Diff & Forks

## Context

With the GastroGit MVP completed in Phases 1–5, Phase 6 delivers the first post-MVP increment (`PROJECT_PLAN.md` §5):
1. **Semantic Diff Engine:** Comparing any two commits (within the same recipe or across forks) using culinary semantics rather than line-by-line text diffs — normalising compatible units (`0.15 kg ≡ 150 g`), computing absolute and percentage ingredient deltas (`+50 g / +50%`), matching cooking steps across reorders and edits, and reporting time, temperature, and metadata deltas.
2. **Recipe Forks ("Adaptations"):** Allowing a chef to adapt any public recipe into their own kitchen space with mandatory attribution, while resolving open decision **D5** (how fork commits are stored and what happens when the original recipe is deleted) and **D6** (how steps are matched in diffs).

## Decision

### 1. Fork Storage Strategy, Lineage & Survival on Upstream Deletion (G1 / G2 — Closes D5)

- **Starting from the head commit:**
  - When Chef B forks Chef A's public recipe (`{owner}/{slug}`), a new `Recipe` is created under Chef B starting from a **single root `Commit`** (`parent_id = NULL`, `tree_path = c_<newRootId>`) whose `RecipeSnapshot` is copied from the head commit of the source recipe's default branch (or an explicitly requested source branch).
  - A `main` `Branch` is created in the new recipe pointing to that root commit and bound as `default_branch_id`.
- **Survival on upstream deletion & immutable attribution:**
  - If the original recipe is later deleted (or its owner deletes their account), the fork **must remain intact and fully usable**, retaining its attribution.
  - The `repositories` table stores both nullable foreign keys (`ON DELETE SET NULL`) and an immutable attribution snapshot captured at fork time:
    - `forked_from_repo_id UUID REFERENCES repositories(id) ON DELETE SET NULL` (already present from `V2__mvp_schema.sql`)
    - `forked_from_commit_id UUID REFERENCES commits(id) ON DELETE SET NULL`
    - `forked_from_owner_handle VARCHAR(30)`
    - `forked_from_recipe_slug VARCHAR(100)`
    - `forked_from_recipe_name VARCHAR(120)`
    - `forked_from_commit_hash CHAR(64)`
  - In `com.gastrogit.versioning.domain.model`, `Recipe` holds an optional `ForkAttribution` value object (`forkedFromRecipeId`, `forkedFromCommitId`, `sourceOwnerHandle`, `sourceRecipeSlug`, `sourceRecipeName`, `sourceCommitHash`).
  - `Recipe.isFork()` returns `true` whenever `forkedFromRecipeId != null || forkAttribution != null`, so attribution survives even after `forked_from_repo_id` becomes `NULL` on upstream deletion.
- **Fork business rules:**
  - Only `PUBLIC` recipes can be forked (`PRIVATE` recipes return `404 RESOURCE_NOT_FOUND` to non-owners so existence is not leaked).
  - A chef cannot fork their own recipe (`400 VALIDATION_ERROR` via `InvalidRecipeException("Cannot fork your own recipe")`; use branches/variants within your own recipe instead).
  - If the forking chef does not specify a custom `name` and already owns a recipe with the same slug, the service auto-suffixes the name/slug (`"<Name> (Fork)"` → `<slug>-fork`, `<slug>-fork-2`, …). If an explicit custom `name` collides with an existing recipe owned by that chef, `DuplicateRecipeException` (`409 RESOURCE_CONFLICT`) is thrown.

### 2. Unit Normalisation & Semantic Diff Engine (G1 / G2 — Closes D6 & R1)

#### 2.1 Same-Dimension Unit Normalisation (`com.gastrogit.kitchen.domain.service.UnitNormalisationService`)
- `Unit` already defines `Dimension` (`MASS`, `VOLUME`, `COUNT`, `NONE`) and `scaleFactorToBase` ([ADR-006](006-quantities-and-units.md)).
- Two `Quantity` instances are **arithmetically comparable** if and only if:
  1. Both are `MeasuredQuantity` in `Dimension.MASS` → converted to `Unit.GRAM` (`amount * scaleFactorToBase`).
  2. Both are `MeasuredQuantity` in `Dimension.VOLUME` → converted to `Unit.MILLILITER` (`amount * scaleFactorToBase`).
  3. Both are `MeasuredQuantity` in `Dimension.COUNT` **with the same `Unit`** (`UNIT`, `PIECE`, `CLOVE`, `SLICE`, `PINCH`).
- When arithmetically comparable:
  - If `normalizedBaseAmount.compareTo(normalizedTargetAmount) == 0` (e.g., `0.15 kg` vs `150 g`), the quantities are **semantically equal** (`deltaAmount = 0`, `percentageChange = 0`). If nothing else on the ingredient changed (`name`, `preparation`, `optional`, `anchor`), the ingredient is **omitted** from `ingredientDeltas` (no-op unit display change, or flagged only if display unit changed when requested). Specifically: if `0.15 kg` vs `150 g` has identical normalised amount and identical metadata, `quantityDelta.isSemanticallyEqual()` is `true` and no quantity shift is emitted.
  - If `normalizedBaseAmount.compareTo(normalizedTargetAmount) != 0`:
    - When `base.unit == target.unit`, `comparisonUnit = target.unit` and `deltaAmount = target.amount - base.amount`.
    - When `base.unit != target.unit` (e.g. `0.1 kg` → `150 g`), `comparisonUnit` is the dimension's base unit (`g` for `MASS`, `ml` for `VOLUME`) and `deltaAmount = normalizedTargetAmount - normalizedBaseAmount` (`+50 g`).
    - `percentageChange` is `((normalizedTargetAmount - normalizedBaseAmount) / normalizedBaseAmount) * 100`, rounded to at most 1 decimal place (`RoundingMode.HALF_UP`, trailing zeros stripped).
- Cross-dimension changes (e.g. `100 g` → `2 tbsp`, `1 clove` → `5 g`, or `5 g` → `to_taste`) are **not** converted across dimensions (`R1`); they produce a `QuantityDelta` with `dimensionOrUnitIncompatible = true` and `deltaAmount = null`, `percentageChange = null`.

#### 2.2 Ingredient Matching & Deltas (`com.gastrogit.versioning.domain.model.diff`)
- Ingredients are matched deterministically by `IngredientSlug` ([ADR-007](007-ingredients-identity-and-model.md)).
- Each changed ingredient produces an `IngredientDelta`:
  - `ADDED`: present only in `target`.
  - `REMOVED`: present only in `base`.
  - `MODIFIED`: present in both `base` and `target`, and at least one semantic property changed (`!quantityDelta.isSemanticallyEqual()`, `preparationChanged`, `optionalChanged`, or `anchorChanged`).

#### 2.3 Hybrid Step Matching (`D6`) & Step Deltas
- `SemanticRecipeDiffService` matches `base.steps` and `target.steps` in two passes:
  1. **Pass 1 — Exact `StepId` match (`StepMatchStrategy.STEP_ID`, `matchConfidence = 1.0`):**
     - Pairs any `baseStep` and `targetStep` with the same `StepId` ([ADR-008](008-cooking-steps-and-temperature.md)).
  2. **Pass 2 — Normalised text similarity on unmatched steps (`StepMatchStrategy.TEXT_SIMILARITY`):**
     - For steps remaining unmatched after Pass 1, normalises instructions (lowercase, NFD diacritic removal, non-alphanumeric runs collapsed to single spaces) and computes normalised Levenshtein similarity:
       $$\text{similarity}(a, b) = 1 - \frac{\text{levenshtein}(a, b)}{\max(|a|, |b|)}$$
     - Greedily pairs unmatched `(baseStep, targetStep)` in descending order of similarity where $\text{similarity} \ge 0.75$ (tie-breaking by closest `stepNumber`).
- Classification of matched pairs:
  - Content changed (`instructionChanged || durationDeltaSeconds != null || temperatureDelta != null`) → `StepChangeType.MODIFIED` (with `reordered = (baseStep.stepNumber != targetStep.stepNumber)`).
  - Content identical but `baseStep.stepNumber != targetStep.stepNumber` → `StepChangeType.REORDERED`.
  - Content and `stepNumber` identical → unchanged (not emitted in `stepDeltas`).
- Unmatched `base` steps → `StepChangeType.REMOVED`; unmatched `target` steps → `StepChangeType.ADDED`.
- **Temperature comparison (`TemperatureDelta`):**
  - If `base.unit == target.unit`, `deltaDegreesInTargetUnit = target.degrees - base.degrees`.
  - If `base.unit != target.unit` (`°C` ↔ `°F`), converts `base` to `target.unit` (`C → F: round(C * 9/5 + 32)`, `F → C: round((F - 32) * 5/9)`) to compute `deltaDegreesInTargetUnit` and sets `unitChanged = true`.

#### 2.4 Metadata Deltas (`MetadataDelta`)
- Compares `CookingMetadata`: `servingsDelta` (`target - base` when changed), `prepTimeDeltaMinutes`, `cookTimeDeltaMinutes`, `difficultyChanged`, and `notesChanged`.

### 3. REST API Contract (G3 — `api/openapi.yaml`)

1. **`POST /api/v1/recipes/{ownerHandle}/{recipeSlug}/forks`** (`operationId: forkRecipe`, authenticated):
   - Optional body `ForkRecipeRequest`: `name` (`string`, optional), `branch` (`string`, optional; defaults to source default branch), `description` (`string`, optional), `visibility` (`RecipeVisibility`, optional; defaults to `PUBLIC`).
   - Returns `201 Created` → `RecipeDetailResponse` (with `forkAttribution` and `forkCount`).
2. **`GET /api/v1/recipes/{ownerHandle}/{recipeSlug}/forks`** (`operationId: listRecipeForks`, public / optional auth):
   - Query params: `cursor`, `limit` (`1..50`, default `20`).
   - Returns `200 OK` → `RecipePageResponse` of public forks ordered by `createdAt DESC, id DESC`.
3. **`GET /api/v1/recipes/{ownerHandle}/{recipeSlug}/diff`** (`operationId: compareCommits`, public / optional auth):
   - Query params:
     - `base` (required): commit hash (`64` hex), commit UUID, branch name in `{ownerHandle}/{recipeSlug}`, or cross-recipe reference `<otherOwner>/<otherSlug>@<hashOrBranch>`.
     - `target` (required): commit hash (`64` hex), commit UUID, branch name in `{ownerHandle}/{recipeSlug}`, or `<otherOwner>/<otherSlug>@<hashOrBranch>`.
   - Enforces visibility (`Recipe.isVisibleTo(requesterId)`) on both `base` and `target` recipes.
   - Returns `200 OK` → `RecipeDiffResponse`.

### 4. App UX: Culinary Comparator & Fork Attribution (G4)

- **Fork ("Adapt Recipe") flow & attribution:**
  - Public recipes owned by another chef display an **"Adapt recipe (Fork)"** button (`🍴`) on `RecipeDetailScreen`, opening `AdaptRecipeSheet` (customisable name, source variant selector, visibility).
  - Forked recipes display a `ForkAttributionBanner` under the recipe title (*"Adapted from `@oscar/carbonara-clasica` (`a3f8a80`)"*) with a one-tap **"Compare with original"** button and graceful fallback when the upstream recipe has been deleted.
- **Dedicated Culinary Comparator (`/:owner/:slug/compare?base=...&target=...`):**
  - **Wide screens (`>= 840 px`):** Side-by-side two-column layout (`Base` on left, `Target` on right) with aligned ingredient and step delta rows.
  - **Compact/Medium screens (`< 840 px`):** Stacked unified delta cards.
  - **Accessibility ("red rule", [ADR-017](017-brand-identity-and-design-system.md)):** Every delta pairs colour (Basil green / Tomato red / Saffron amber) with explicit symbols (`+`, `−`, `⇄`, `🌡`, `⏱`, `↕`, `✎`) and screen-reader labels.
  - **Entry points:** `RecipeDetailScreen` (*"Compare…"*), `CommitDetailScreen` (*"Open in Comparator"*), `RecipeHistoryScreen` (*"Compare with head"* or two-node selection), and `ForkAttributionBanner` (*"Compare with original"*).

## Alternatives considered

- **Cloning all historical commits into a fork (`D5` alternative):** Rejected by developer decision. Starting the fork from the source head commit keeps fork creation $O(1)$, avoids duplicating arbitrarily long commit histories, and cleanly decouples the fork's DAG if the original recipe is later deleted.
- **Sharing a global `commits` table across repositories without `repo_id` (`D5` alternative):** Rejected because `commits.repo_id` is part of the `ON DELETE CASCADE` boundary when a user deletes a single recipe; if commits were shared across repositories, deleting the original recipe would either break foreign keys in forks or leave orphaned commits.
- **Matching steps by `StepId` only (`D6` alternative):** Misses cases where a chef deletes a step and re-adds an equivalent step in the UI (generating a new `StepId`). The two-pass hybrid (`StepId` first, `>= 0.75` normalised Levenshtein similarity second) handles both ID-preserving edits/reorders and re-typed steps.

## Consequences

- Closes **D5**, **D6**, and **R1** in `PROJECT_PLAN.md` §10.
- Prepares the exact `SemanticRecipeDiffService` and `ForkAttribution` (`sourceCommitHash`) needed by **Phase 7 (Three-Way Merge & Improvement Proposals)**.
- Phase 6 is decomposed into 6 self-contained, executable tasks in `docs/tasks/phase-6/`.
