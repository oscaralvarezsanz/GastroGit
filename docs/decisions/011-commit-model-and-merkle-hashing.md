# ADR-011: `Commit` domain model and Merkle DAG SHA-256 hashing

- **Status:** Accepted
- **Date:** 2026-10-18
- **Gate:** G1 / G2
- **Feature / Phase:** Phase 1 – Feature 6 (Commit)

## Context

In GastroGit, every iteration of a recipe is an immutable `Commit` arranged in a content-addressable Directed Acyclic Graph (Merkle DAG). Each commit must cryptographically chain its `RecipeSnapshot` with its parent commit hash(es), enforce lineage invariants, and prevent accidental no-op iterations when a chef tries to commit an unchanged recipe on a branch.

## Decision

### 1. Domain Model (G1) — `com.gastrogit.versioning.domain`

- **`CommitHash` (`@Value @Builder(toBuilder = true)`):**
  - Wraps a 64-character lowercase hex SHA-256 digest (`^[0-9a-f]{64}$`).
  - `String shortHash()` returns the first 8 hex characters.
  - `static CommitHash calculate(RecipeSnapshot snapshot, CommitHash parentHash, CommitHash mergeParentHash)` computes SHA-256 over:
    ```text
    v1
    PARENT|<parentHash.value-or-empty>
    MERGE_PARENT|<mergeParentHash.value-or-empty>
    SNAPSHOT|<snapshot.calculateHash()>
    ```
- **`Commit` (`@Value @Builder(toBuilder = true)`):**
  - `UUID id` (required).
  - `UUID recipeId` (required).
  - `UUID authorId` (required).
  - `UUID parentId` (nullable — `null` only for a root commit).
  - `UUID mergeParentId` (nullable — `null` for root and single-parent commits; non-null for merge commits).
  - `CommitHash hash` (required).
  - `String message` (required, trimmed & whitespace-collapsed, 1–500 chars).
  - `RecipeSnapshot snapshot` (required).
  - `Instant createdAt` (required).
- **Persistence decoupling:**
  - PostgreSQL's `ltree` `tree_path` column is a database indexing concern kept in the Phase 2 persistence adapter (`infrastructure.out`); the pure domain models the DAG via `parentId` and `mergeParentId`.
- **Exceptions (`com.gastrogit.versioning.domain.exception`):**
  - `InvalidCommitException` (extends `RuntimeException`).

### 2. Invariants & Behaviour (G2)

1. `id`, `recipeId`, `authorId`, `hash`, `snapshot`, and `createdAt` must not be `null`.
2. `message` must not be `null` or blank; after trimming and collapsing internal whitespace (`\s+` → `" "`), length must be `1..500` characters.
3. **Lineage invariants:**
   - If `parentId == null` (root commit), `mergeParentId` **must** also be `null`.
   - `parentId` must not equal `id`, and `mergeParentId` must not equal `id`.
   - If both `parentId` and `mergeParentId` are non-null, `parentId` must not equal `mergeParentId`.
4. **Factory methods & no-op child commit rejection:**
   - `Commit.createRoot(id, recipeId, authorId, message, snapshot, createdAt)`:
     - Computes `CommitHash.calculate(snapshot, null, null)`.
   - `Commit.createChild(id, recipeId, authorId, parentCommit, message, snapshot, createdAt)`:
     - Verifies `parentCommit != null` and `parentCommit.getRecipeId().equals(recipeId)`.
     - **No-op guard:** Verifies `!snapshot.calculateHash().equals(parentCommit.getSnapshot().calculateHash())`. If the new snapshot has the exact same content hash as `parentCommit.getSnapshot()`, throws `InvalidCommitException("Cannot create a child commit with an unchanged recipe snapshot")`.
     - Computes `CommitHash.calculate(snapshot, parentCommit.getHash(), null)`.
   - `Commit.createMerge(id, recipeId, authorId, parentCommit, mergeParentCommit, message, snapshot, createdAt)`:
     - Verifies both parents are non-null, belong to `recipeId`, and have distinct commit IDs (`!parentCommit.getId().equals(mergeParentCommit.getId())`).
     - Computes `CommitHash.calculate(snapshot, parentCommit.getHash(), mergeParentCommit.getHash())`. (Merge commits may match one parent's snapshot when a merge resolves entirely in favour of one branch.)

### 3. Concrete Examples

- **Given** a Carbonara base snapshot `s1` (`100 g` Guanciale) **when** `Commit.createRoot(...)` is called **then** `c1.isRoot()` is `true`, `c1.isMergeCommit()` is `false`, and `c1.getHash()` is deterministic.
- **Given** a modified snapshot `s2` (`150 g` Guanciale) **when** `Commit.createChild(..., c1, "Increase guanciale to 150g", s2, ...)` is called **then** `c2.getParentId()` is `c1.getId()` and `c2.getHash()` chains `c1.getHash()` + `s2.calculateHash()`.
- **Given** an unchanged snapshot `s1Copy` (`100 g` Guanciale) **when** `Commit.createChild(..., c1, "No changes", s1Copy, ...)` is called **then** `InvalidCommitException` is thrown.

## Alternatives considered

- **Including `createdAt`, `authorId`, and `message` in `CommitHash`:** rejected to keep content + lineage hashing deterministic in tests and aligned with `plan.md` ("SHA-256 del snapshot + padres").
- **Allowing empty/no-op child commits:** rejected because in a culinary version-control system, every iteration on a branch must represent an actual change to the recipe.

## Consequences

- `Commit` is 100 % immutable (`@Value`), cryptographically chained to its ancestry, and guarded against no-op commits and cross-recipe parent links.
