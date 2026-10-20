# ADR-010: `Recipe` (Repository) domain model and visibility rules

- **Status:** Accepted
- **Date:** 2026-10-18
- **Gate:** G1 / G2
- **Feature / Phase:** Phase 1 – Feature 5 (Recipe / Repository)

## Context

In GastroGit's ubiquitous language ([PROJECT_PLAN.md §1.1](../../PROJECT_PLAN.md#11-domain-glossary-git--kitchen)), a Git repository corresponds to a **Recipe (Dish)** addressed as `owner/recipe-slug`. We need an immutable pure-domain representation in `com.gastrogit.versioning.domain` that captures ownership, display title, URL-safe slug, optional description, public/private visibility, default branch pointer, and fork attribution (`forkedFromRecipeId`), without colliding with the `*Repository` naming convention reserved by ArchUnit for outgoing persistence ports.

## Decision

### 1. Domain Model (G1) — `com.gastrogit.versioning.domain`

- **Class naming & ID types:**
  - The domain entity is named **`Recipe`** (avoiding collision with outgoing `*Repository` ports).
  - Entity identifiers (`id`, `ownerId`, `defaultBranchId`, `forkedFromRecipeId`) use standard `java.util.UUID`.
- **`RecipeVisibility` (`enum`):** `PUBLIC`, `PRIVATE`.
- **`RecipeSlug` (`@Value @Builder(toBuilder = true)`):**
  - Wraps a normalised URL-safe `String value` (`[a-z0-9]+(-[a-z0-9]+)*`, 1–100 chars).
  - Normalises diacritics, ligatures (`ß`, `æ`, `œ`, `ø`, `ł`), casing (`Locale.ROOT`), and non-alphanumeric runs into single hyphens `-`.
- **`Recipe` (`@Value @Builder(toBuilder = true)`):**
  - `UUID id` (required).
  - `UUID ownerId` (required).
  - `String name` (required display title, trimmed & whitespace-collapsed, 1–120 chars).
  - `RecipeSlug slug` (required; auto-derived via `RecipeSlug.fromName(name)` when `null` in builder).
  - `String description` (optional; nullable; trimmed & whitespace-collapsed; max `500` chars).
  - `RecipeVisibility visibility` (required).
  - `UUID defaultBranchId` (nullable during initial creation before the default branch row is bound; updated via `withDefaultBranchId(UUID)`).
  - `UUID forkedFromRecipeId` (nullable; set when the recipe is a fork, must not equal `id`).
  - `Instant createdAt` (required).
- **Exceptions (`com.gastrogit.versioning.domain.exception`):**
  - `InvalidRecipeException` (extends `RuntimeException`).

### 2. Invariants & Behaviour (G2)

1. `id`, `ownerId`, `visibility`, and `createdAt` must not be `null`.
2. `name` must not be `null` or blank; after trimming and collapsing internal whitespace, length must be `1..120` chars and must yield a valid `RecipeSlug`.
3. `slug`: if omitted (`null`), derived from `name`; if explicitly provided, validated as a non-empty `RecipeSlug` (`1..100` chars).
4. `description`: if non-null, trimmed and internal whitespace collapsed; blank strings become `null`; max `500` chars.
5. **Self-fork guard:** if `forkedFromRecipeId != null`, it must not equal `id`.
6. **Domain helper & state-transition methods:**
   - `boolean isPublic()` → `visibility == RecipeVisibility.PUBLIC`.
   - `boolean isOwnedBy(UUID userId)` → `userId != null && ownerId.equals(userId)`.
   - `boolean isVisibleTo(UUID requesterId)` → `isPublic() || isOwnedBy(requesterId)`.
   - `boolean isFork()` → `forkedFromRecipeId != null`.
   - `Recipe withVisibility(RecipeVisibility newVisibility)` → returns new `Recipe` (rejects `null`).
   - `Recipe withDefaultBranchId(UUID branchId)` → returns new `Recipe` (rejects `null`).

### 3. Concrete Examples

- **Given** `ownerId = oscarId`, `name = "  Carbonara   Clásica "`, `visibility = PUBLIC`, `defaultBranchId = null` **when** built **then** `name` is `"Carbonara Clásica"`, `slug.getValue()` is `"carbonara-clasica"`, `isPublic()` is `true`, and `withDefaultBranchId(mainBranchId)` returns a new `Recipe` with `defaultBranchId = mainBranchId`.
- **Given** a `PRIVATE` recipe owned by `oscarId` **when** `isVisibleTo(otherUserId)` is called **then** it returns `false` (and `isVisibleTo(null)` returns `false`), whereas `isVisibleTo(oscarId)` returns `true`.
- **Given** `forkedFromRecipeId` equal to `id` **when** built **then** `InvalidRecipeException` is thrown.

## Alternatives considered

- **Naming the class `RecipeRepository`:** rejected to avoid confusion with Hexagonal outgoing port interfaces (`*Repository`).
- **Requiring `defaultBranchId` on initial construction:** rejected because `repositories` and `branches` have a mutual reference in the DDL (`repositories.default_branch_id` ↔ `branches.repo_id`).

## Consequences

- Clean separation between display title (`name`) and URL-safe identifier (`slug`).
- Visibility and ownership checks live directly on the `Recipe` aggregate.
