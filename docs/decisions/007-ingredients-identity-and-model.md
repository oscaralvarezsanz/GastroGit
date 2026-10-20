# ADR-007: Ingredient identity and `RecipeIngredient` model

- **Status:** Accepted
- **Date:** 2026-10-18
- **Gate:** G1 / G2 (resolves D4)
- **Feature / Phase:** Phase 1 – Feature 2 (Ingredients)

## Context

In GastroGit, recipes must support regional, artisanal, and multilingual ingredient names without requiring a pre-populated database catalogue in the pure domain, while still providing a stable, deterministic identity so Semantic Diff (Phase 6), Three-Way Merge (Phase 7), and Scaling (Phase 8) can match the same ingredient across commits and branches.

## Decision

### 1. Domain Model (G1) — `com.gastrogit.kitchen.domain`

`IngredientSlug` and `RecipeIngredient` live in `com.gastrogit.kitchen.domain` so both `versioning` and Phase 8 scaling (`kitchen`) can use them directly without cross-module cycles.

- **`IngredientSlug` (`@Value @Builder(toBuilder = true)`):**
  - Wraps a normalised `String value` (`[a-z0-9]+(-[a-z0-9]+)*`, max 100 chars).
  - Derived deterministically from any raw string or ingredient name via `IngredientSlug.fromName(String)` / `IngredientSlug.of(String)`:
    1. Unicode NFD decomposition (`java.text.Normalizer`) and removal of combining diacritical marks (`\p{M}+`), plus mapping `ß` → `ss`, `æ` → `ae`, `œ` → `oe`, `ø` → `o`, `ł` → `l`.
    2. Lowercasing (`Locale.ROOT`).
    3. Replacing any sequence of non-`[a-z0-9]` characters with a single hyphen `-`, and stripping leading/trailing hyphens.
  - Throws `InvalidIngredientException` if the resulting slug is empty or exceeds 100 characters.
- **`RecipeIngredient` (`@Value @Builder(toBuilder = true)`):**
  - `IngredientSlug slug` — if `null` when building, automatically derived from `name` via `IngredientSlug.fromName(name)`.
  - `String name` — human-readable display name, trimmed and internal whitespace collapsed to single spaces (1–100 chars, e.g. `"Pecorino Romano"`).
  - `Quantity quantity` — non-null `Quantity` (`MeasuredQuantity` or `UnmeasuredQuantity`).
  - `String preparation` — optional preparation note (nullable; trimmed; blank strings normalised to `null`; max 200 chars, e.g. `"freshly grated"`).
  - `boolean optional` — whether the ingredient is optional/garnish.
  - `boolean anchor` — whether this ingredient is the 100 % reference anchor for Baker's Percentages / scaling (Phase 8).
- **Exceptions (`com.gastrogit.kitchen.domain.exception`):**
  - `InvalidIngredientException` (extends `RuntimeException`).

### 2. Invariants & Behaviour (G2)

1. **`name` validation:** Must not be `null` or blank; after trimming and collapsing internal whitespace (`\s+` → `" "`), length must be `1..100` characters, and must yield a non-empty `IngredientSlug`.
2. **`slug` validation:** If explicitly provided, it must match a valid normalised slug (`[a-z0-9]+(-[a-z0-9]+)*`, `1..100` chars). If omitted (`null`), it is derived from `name`.
3. **`quantity` validation:** Must not be `null`.
4. **`preparation` normalisation:** If non-null, trimmed and internal whitespace collapsed; if empty after trimming, stored as `null`; if length `> 200`, throws `InvalidIngredientException`.
5. **Anchor invariants:**
   - If `anchor == true`, `quantity` **must** be an instance of `MeasuredQuantity` (cannot be `UnmeasuredQuantity` such as `TO_TASTE`).
   - If `anchor == true`, `optional` **must** be `false` (an optional ingredient cannot be the scaling anchor of a recipe).
   - *(Snapshot-level uniqueness of `slug` and "at most one `anchor` per snapshot" are enforced in Feature 4 `RecipeSnapshot`.)*
6. **Canonical representation (`toCanonicalString()`):**
   - Format: `<slug.value>|<name>|<quantity.toCanonicalString()>|<preparation-or-empty>|opt=<optional>|anchor=<anchor>`
   - Any `|` character in `name` or `preparation` is forbidden (rejected by validation) so `|` is an unambiguous canonical field delimiter.

### 3. Concrete Examples

- **Given** `name = "  Pecorino   Romano  "`, `quantity = Quantity.of(50, Unit.GRAM)`, `preparation = " freshly grated "` **when** built **then** `slug.getValue()` is `"pecorino-romano"`, `name` is `"Pecorino Romano"`, `preparation` is `"freshly grated"`, and `toCanonicalString()` is `"pecorino-romano|Pecorino Romano|50:g|freshly grated|opt=false|anchor=false"`.
- **Given** `name = "Jalapeño Ibérico (100%)"` **when** converted to `IngredientSlug` **then** `slug.getValue()` is `"jalapeno-iberico-100"`.
- **Given** `name = "Spaghetti"`, `quantity = Quantity.of(320, Unit.GRAM)`, `anchor = true`, `optional = false` **when** built **then** it succeeds.
- **Given** `name = "Black Pepper"`, `quantity = Quantity.toTaste()`, `anchor = true` **when** built **then** `InvalidIngredientException` is thrown.
- **Given** `name = "Chili Flakes"`, `quantity = Quantity.of(1, Unit.PINCH)`, `optional = true`, `anchor = true` **when** built **then** `InvalidIngredientException` is thrown.

## Alternatives considered

- **Curated database catalogue IDs:** blocks chefs from entering custom/regional ingredients and couples the pure domain to persistence/catalogue seeding.
- **Raw un-normalised free text as identity:** `"Pecorino Romano"`, `"pecorino romano"`, and `"Pecorino-Romano"` would be treated as unrelated ingredients in diffs and merges.

## Consequences

- Deterministic `IngredientSlug` gives stable identity across commits, branches, and forks without external dependencies.
- Preserving `name` alongside `slug` keeps the chef's exact capitalization and diacritics in the UI and in the commit snapshot.
