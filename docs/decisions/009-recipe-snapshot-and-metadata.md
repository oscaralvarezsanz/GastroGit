# ADR-009: `RecipeSnapshot`, `CookingMetadata`, and canonical SHA-256 hashing

- **Status:** Accepted
- **Date:** 2026-10-18
- **Gate:** G1 / G2
- **Feature / Phase:** Phase 1 – Feature 4 (Recipe Snapshot & Metadata)

## Context

Each recipe iteration (commit) captures a complete, immutable culinary state (`RecipeSnapshot`) consisting of ingredients, ordered cooking steps, and cooking metadata. To support content-addressable commits without external JSON serialisation libraries in the pure domain, `RecipeSnapshot` needs strict aggregate-level invariants (unique ingredient slugs, single scaling anchor, unique step IDs, contiguous step numbers `1..N`) and a deterministic canonical representation hashed with SHA-256.

Furthermore, placing `RecipeSnapshot`, `CookingMetadata`, and `Difficulty` in `com.gastrogit.kitchen.domain` allows Phase 8 Scaling (which lives in `kitchen`) to accept and return a scaled `RecipeSnapshot` directly without creating a cyclic dependency between `kitchen` and `versioning`.

## Decision

### 1. Domain Model (G1) — `com.gastrogit.kitchen.domain`

- **`Difficulty` (`enum`):** `EASY`, `MEDIUM`, `HARD`.
- **`CookingMetadata` (`@Value @Builder(toBuilder = true)`):**
  - `int servings` (`1..100`).
  - `int prepTimeMinutes` (`0..10_080`, i.e. up to 7 days).
  - `int cookTimeMinutes` (`0..10_080`, with `prepTimeMinutes + cookTimeMinutes > 0`).
  - `Difficulty difficulty` (non-null).
  - `String notes` (optional chef's headnote/summary; nullable; trimmed & whitespace-collapsed; max `1000` chars; must not contain `"|"`).
  - `int getTotalTimeMinutes()` → `prepTimeMinutes + cookTimeMinutes`.
  - `String toCanonicalString()` → `<servings>|<prepTimeMinutes>|<cookTimeMinutes>|<difficulty.name()>|<notes-or-empty>`.
- **`RecipeSnapshot` (`@Value @Builder(toBuilder = true)`):**
  - `List<RecipeIngredient> ingredients` (unmodifiable list preserving the chef's authored display order).
  - `List<CookingStep> steps` (unmodifiable list in `1..N` step order).
  - `CookingMetadata metadata` (non-null).
  - `Optional<RecipeIngredient> findAnchorIngredient()` — returns the single anchor ingredient if present.
  - `Optional<RecipeIngredient> findIngredient(IngredientSlug slug)` — looks up an ingredient by slug.
  - `String toCanonicalString()` — deterministic multi-line string used for hashing.
  - `String calculateHash()` — 64-character lowercase hexadecimal SHA-256 of `toCanonicalString()` (`StandardCharsets.UTF_8`).
- **Exceptions (`com.gastrogit.kitchen.domain.exception`):**
  - `InvalidRecipeSnapshotException` (extends `RuntimeException`).

### 2. Invariants & Behaviour (G2)

1. **Metadata validation:**
   - `servings` in `1..100`.
   - `prepTimeMinutes` in `0..10_080` and `cookTimeMinutes` in `0..10_080`.
   - `prepTimeMinutes + cookTimeMinutes > 0` (at least 1 minute of total time).
   - `difficulty != null`.
   - `notes`: if non-null, trimmed and internal whitespace collapsed (`\s+` → `" "`); empty string becomes `null`; max `1000` chars; must not contain `"|"`.
2. **Ingredients collection invariants:**
   - `ingredients` must not be `null` or empty (`>= 1` ingredient), and must contain no `null` elements.
   - **Unique `IngredientSlug`:** No two ingredients in the snapshot may have the same `slug`.
   - **At most one anchor:** At most one ingredient in the snapshot may have `anchor == true` (`0` or `1` allowed; `>= 2` throws `InvalidRecipeSnapshotException`).
   - Stored as `List.copyOf(ingredients)` so the authored display order is preserved and unmodifiable.
3. **Steps collection invariants:**
   - `steps` must not be `null` or empty (`>= 1` step), and must contain no `null` elements.
   - **Unique `StepId`:** No two steps in the snapshot may share the same `StepId`.
   - **Contiguous 1-based numbering (`1..N`):** For every index `i` in `0..steps.size()-1`, `steps.get(i).getStepNumber()` must equal `i + 1`.
   - Stored as `List.copyOf(steps)`.
4. **Canonical serialisation & SHA-256 (`toCanonicalString()` / `calculateHash()`):**
   - Uses LF (`\n`) line endings, starting with format version header `"v1"`:
     ```text
     v1
     META|<metadata.toCanonicalString()>
     ING|<ingredient_1.toCanonicalString()>
     ...
     STEP|<step_1.toCanonicalString()>
     ...
     ```
   - In `toCanonicalString()`, `ING|` lines are sorted lexicographically by `ingredient.getSlug().getValue()` (`Comparator.comparing(i -> i.getSlug().getValue())`), while `getIngredients()` preserves the chef's display order. Thus, cosmetically reordering ingredients in the list does not change the semantic snapshot hash.
   - `STEP|` lines appear in `1..N` step order.
   - `calculateHash()` hashes `toCanonicalString().getBytes(StandardCharsets.UTF_8)` with `MessageDigest.getInstance("SHA-256")` and formats it with `HexFormat.of().formatHex(digest)`.

### 3. Concrete Examples

- **Given** a Carbonara `RecipeSnapshot` with `[spaghetti (anchor), guanciale, pecorino-romano, egg-yolk, black-pepper]`, steps `1..3`, and metadata `4 servings, 10m prep, 15m cook, MEDIUM` **when** built **then** `getIngredients()` preserves that exact 5-element order, `findAnchorIngredient()` returns `spaghetti`, and `calculateHash()` returns a 64-char lowercase hex string.
- **Given** a second `RecipeSnapshot` with the exact same ingredients passed in reverse list order **when** `calculateHash()` is called on both **then** both snapshots produce the exact same SHA-256 hash.
- **Given** a snapshot with two `anchor = true` ingredients, duplicate `"guanciale"` slug, duplicate `StepId`, or steps with `stepNumber = [1, 3]` **when** built **then** `InvalidRecipeSnapshotException` is thrown.

## Alternatives considered

- **Placing `RecipeSnapshot` in `versioning.domain`:** rejected because Phase 8 scaling in `kitchen.domain` needs to scale a `RecipeSnapshot` without introducing a `kitchen -> versioning` dependency cycle.
- **Preserving ingredient list order in `toCanonicalString()`:** rejected because ingredient list order is display preference, not a semantic recipe change.

## Consequences

- `kitchen.domain` now contains the complete culinary snapshot model (`Quantity`, `RecipeIngredient`, `CookingStep`, `CookingMetadata`, `RecipeSnapshot`), ready to be versioned by `com.gastrogit.versioning.domain` in Features 5–8.
