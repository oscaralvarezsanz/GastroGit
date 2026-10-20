# ADR-013: `CommitGraph`, history traversal, and in-memory LCA

- **Status:** Accepted
- **Date:** 2026-10-18
- **Gate:** G1 / G2
- **Feature / Phase:** Phase 1 – Feature 8 (History & DAG Traversal)

## Context

To browse a recipe's history, check whether a branch can be fast-forwarded across multiple iterations, and prepare for Three-Way Merge (Phase 7), the pure domain needs an in-memory representation of a recipe's commit Directed Acyclic Graph (`CommitGraph`) that validates structural integrity and performs first-parent traversal, full DAG traversal, ancestry checks, and Lowest Common Ancestor (LCA) computation.

## Decision

### 1. Domain Model (G1) — `com.gastrogit.versioning.domain`

- **`CommitGraph` (`@Value @Builder(toBuilder = true)`):**
  - Wraps `UUID recipeId` and an unmodifiable `Map<UUID, Commit> commitsById` (constructed via `CommitGraph.of(Collection<Commit>)`).
  - Validates on construction:
    1. Collection is non-null, non-empty, contains no `null` elements, and has no duplicate commit IDs.
    2. All commits belong to the same `recipeId`.
    3. Every non-null `parentId` and `mergeParentId` references a commit present in `commitsById`.
    4. The directed graph is **acyclic** (verified via 3-colour DFS over `parentId` and `mergeParentId` edges).
- **Exceptions (`com.gastrogit.versioning.domain.exception`):**
  - `InvalidCommitGraphException` (extends `RuntimeException`).

### 2. Invariants & Behaviour (G2)

1. **`Commit getCommit(UUID commitId)`:**
   - Returns the commit or throws `InvalidCommitGraphException` if `commitId` is `null` or not in the graph.
2. **`List<Commit> firstParentHistory(UUID headCommitId)`:**
   - Walks the `parentId` chain from `headCommitId` to root, returning `[head, parent, ..., root]` (`git log --first-parent`).
3. **`List<Commit> fullHistory(UUID headCommitId)`:**
   - Performs BFS starting from `headCommitId` (visiting `parentId` before `mergeParentId`), deduplicating visited commits so diamond merges appear once in `[head, ..., root]` order.
4. **`boolean isAncestor(UUID ancestorId, UUID descendantId)`:**
   - Reflexive (matches `git merge-base --is-ancestor`): returns `true` if `ancestorId.equals(descendantId)` or if `ancestorId` is reachable from `descendantId` via `parentId` / `mergeParentId` edges. Throws `InvalidCommitGraphException` if either ID is `null` or not in the graph.
5. **`Optional<Commit> findLowestCommonAncestor(UUID commitAId, UUID commitBId)`:**
   - Computes shortest-path ancestor distance maps `distA` and `distB` via BFS from `commitAId` and `commitBId`.
   - Identifies common ancestors `C = distA.keySet() ∩ distB.keySet()`.
   - Filters `C` to **maximal** common ancestors (ancestors `c ∈ C` that are not a strict ancestor of any other `c' ∈ C`).
   - Selects the maximal common ancestor minimising `distA.get(c) + distB.get(c)` (tie-breaking by smaller `distA.get(c)`, then by `c.getCreatedAt()` descending, then `c.getId()`).
6. **`Branch fastForward(Branch branch, UUID expectedHeadCommitId, UUID targetCommitId)`:**
   - Verifies `branch != null`, `expectedHeadCommitId != null`, `targetCommitId != null`, `branch.getRecipeId().equals(recipeId)`, and that both `branch.getHeadCommitId()` and `targetCommitId` exist in the graph (`InvalidCommitGraphException` / `InvalidBranchException`).
   - If `!branch.getHeadCommitId().equals(expectedHeadCommitId)`, throws `NonFastForwardException`.
   - If `branch.getHeadCommitId().equals(targetCommitId)` or `!isAncestor(branch.getHeadCommitId(), targetCommitId)`, throws `NonFastForwardException`.
   - Returns `branch.toBuilder().headCommitId(targetCommitId).build()`.

### 3. Concrete Examples (Carbonara DAG)

- **Given** `c1` (root: traditional Carbonara) → `c2` (`main`: 150 g Guanciale) → `c4` (`main`: 4 egg yolks) and `c3` (`exp/more-pepper`, parent `c1`) **when** `firstParentHistory(c4.id)` is called **then** it returns `[c4, c2, c1]`.
- **Given** the same graph **when** `findLowestCommonAncestor(c4.id, c3.id)` is called **then** it returns `Optional.of(c1)`.
- **Given** `main` at `c1` **when** `graph.fastForward(main, c1.id, c4.id)` is called **then** it returns `main` pointing to `c4.id`.
- **Given** `main` at `c4` **when** `graph.fastForward(main, c4.id, c3.id)` is called (diverged branch) **then** `NonFastForwardException` is thrown.

## Alternatives considered

- **Separate stateless `CommitHistoryService`:** rejected in favour of encapsulating the validated DAG and its queries directly on the immutable `CommitGraph` value object.
- **Allowing partial/incomplete graphs:** rejected for Phase 1 so missing parent references are caught immediately at graph construction time.

## Consequences

- Completes the Phase 1 pure domain core (`kitchen` + `versioning`), ready for Phase 1 implementation and Phase 2 persistence/API adapters.
