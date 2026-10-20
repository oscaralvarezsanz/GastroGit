# ADR-012: `Branch` domain model, naming rules, and fast-forward semantics

- **Status:** Accepted
- **Date:** 2026-10-18
- **Gate:** G1 / G2
- **Feature / Phase:** Phase 1 – Feature 7 (Branch)

## Context

In GastroGit, a **Branch (Variant)** is a movable pointer to a `Commit` within a `Recipe` (e.g. `main`, `exp/more-pepper`, `exp/lactose-free`). When a chef records a new commit on a branch, the branch head must advance only if the caller's expected head matches the current head (optimistic locking) and the new commit is a direct child of the current head (fast-forward rule). Furthermore, the recipe's default branch must be protected from deletion.

## Decision

### 1. Domain Model (G1) — `com.gastrogit.versioning.domain`

- **`BranchName` (`@Value @Builder(toBuilder = true)`):**
  - Wraps a validated `String value` (`1..50` characters).
  - Supports lowercase alphanumeric segments separated by `-` and optional `/` hierarchy:
    `^[a-z0-9]+(-[a-z0-9]+)*(/[a-z0-9]+(-[a-z0-9]+)*)*$`
  - Rejects `"head"` (case-insensitive) to avoid Git ref ambiguity.
  - Exposes `public static final BranchName MAIN = BranchName.of("main");`.
- **`Branch` (`@Value @Builder(toBuilder = true)`):**
  - `UUID id` (required).
  - `UUID recipeId` (required).
  - `BranchName name` (required).
  - `UUID headCommitId` (required).
  - `Instant createdAt` (required).
- **Exceptions (`com.gastrogit.versioning.domain.exception`):**
  - `InvalidBranchException` (extends `RuntimeException`) — invalid branch state, name, cross-recipe operation, or attempting to delete the default branch.
  - `NonFastForwardException` (extends `RuntimeException`) — stale expected head or target commit is not a fast-forward descendant of the current head (maps to HTTP 409 `NON_FAST_FORWARD` in Phase 2).

### 2. Invariants & Behaviour (G2)

1. `id`, `recipeId`, `name`, `headCommitId`, and `createdAt` must not be `null`.
2. **`Branch.create(id, recipeId, name, startCommit, createdAt)`:**
   - Verifies `startCommit != null` and `startCommit.getRecipeId().equals(recipeId)` (throws `InvalidBranchException` otherwise).
   - Creates the branch pointing to `startCommit.getId()`.
3. **`branch.advanceHead(UUID expectedHeadCommitId, Commit newHeadCommit)`:**
   - Verifies `expectedHeadCommitId != null` and `newHeadCommit != null` (`InvalidBranchException`).
   - Verifies `newHeadCommit.getRecipeId().equals(this.recipeId)` (`InvalidBranchException`).
   - **Optimistic lock check:** If `!this.headCommitId.equals(expectedHeadCommitId)`, throws `NonFastForwardException`.
   - **Single-step fast-forward check:** If `!this.headCommitId.equals(newHeadCommit.getParentId())`, throws `NonFastForwardException`. *(Multi-commit ancestry fast-forward over a commit graph is handled in Feature 8 `History`.)*
   - Returns `this.toBuilder().headCommitId(newHeadCommit.getId()).build()`.
4. **`branch.ensureCanBeDeleted(Recipe recipe)`:**
   - Verifies `recipe != null` and `recipe.getId().equals(this.recipeId)` (`InvalidBranchException`).
   - If `this.id.equals(recipe.getDefaultBranchId())`, throws `InvalidBranchException("Cannot delete the default branch of a recipe")`.

### 3. Concrete Examples

- **Given** `BranchName.of("exp/more-pepper")` **when** constructed **then** `value` is `"exp/more-pepper"`.
- **Given** `BranchName.of("HEAD")`, `BranchName.of("exp//pepper")`, or `BranchName.of("/main")` **when** constructed **then** `InvalidBranchException` is thrown.
- **Given** `main` branch pointing to `c1` and child commit `c2` (`parentId = c1.id`) **when** `main.advanceHead(c1.getId(), c2)` is called **then** it returns a new `Branch` with `headCommitId = c2.getId()`.
- **Given** `main` pointing to `c2` and a concurrent request calling `main.advanceHead(c1.getId(), c3)` **when** executed **then** `NonFastForwardException` is thrown.
- **Given** `main` is the `defaultBranchId` of `recipe` **when** `main.ensureCanBeDeleted(recipe)` is called **then** `InvalidBranchException` is thrown.

## Alternatives considered

- **Disallowing `/` in `BranchName`:** rejected because `PROJECT_PLAN.md` §1.1 explicitly uses hierarchical branch names (`exp/more-pepper`, `exp/lactose-free`).

## Consequences

- `NonFastForwardException` is explicitly separated from `InvalidBranchException`, allowing the Phase 2 controller advice to map it directly to HTTP 409 Conflict with Problem Details code `NON_FAST_FORWARD`.
