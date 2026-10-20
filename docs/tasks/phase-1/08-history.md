# Task 08 — History & DAG Traversal (`versioning` domain)

- **Phase:** Phase 1 — Pure Domain Core
- **Module:** `com.gastrogit.versioning.domain`
- **Decision Record:** [ADR-013](../../decisions/013-commit-graph-history-and-lca.md), [ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md), [ADR-011](../../decisions/011-commit-model-and-merkle-hashing.md), [ADR-004](../../decisions/004-domain-model-style-lombok.md)
- **Depends On:** [Task 06 — Commit](06-commit.md), [Task 07 — Branch](07-branch.md)
- **Suggested Branch:** `feat/versioning-history`

---

## 1. Objective

Implement `CommitGraph` and `InvalidCommitGraphException` in `com.gastrogit.versioning.domain`, providing DAG structural validation, first-parent and full-DAG history traversal, reflexive ancestry checks, Lowest Common Ancestor (LCA) computation, multi-commit branch fast-forwarding, and the end-to-end Carbonara domain scenario tests required to exit Phase 1.

---

## 2. Architectural Constraints

1. **Pure Java + Lombok only:** Only `java..`, `lombok..`, and `com.gastrogit..domain..` imports are permitted (`HexagonalArchitectureTest`).
2. **Domain model style ([ADR-004](../../decisions/004-domain-model-style-lombok.md)):** Use Lombok `@Value` and `@Builder(toBuilder = true)` with explicit constructor validation and unmodifiable collections.
3. **Formatting & static analysis:** Must pass `Spotless` (`palantir-java-format`) and `Error Prone`.

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/versioning/domain/
├── exception/
│   └── InvalidCommitGraphException.java
└── model/
    └── CommitGraph.java

backend/src/test/java/com/gastrogit/versioning/domain/model/
├── CommitGraphTest.java
└── CarbonaraDomainScenarioTest.java
```

---

## 4. Detailed Component Specifications

### 4.1 `InvalidCommitGraphException` (`com.gastrogit.versioning.domain.exception`)

- Extends `RuntimeException`.
- Constructor: `public InvalidCommitGraphException(String message)`.
- Thrown whenever `CommitGraph` construction invariants fail or when an unknown/null commit ID is queried on `CommitGraph`.

---

### 4.2 `CommitGraph` (`com.gastrogit.versioning.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Fields:**
  - `UUID recipeId`
  - `Map<UUID, Commit> commitsById`
- **Static factory:**
  - `public static CommitGraph of(Collection<Commit> commits)`:
    - Validates `commits != null && !commits.isEmpty()` and no `null` elements; extracts `recipeId` from the first commit, builds a `LinkedHashMap<UUID, Commit>` checking for duplicate commit IDs, and delegates to the validated constructor.
- **Constructor invariants (custom `@Builder` constructor):**
  1. `recipeId` must not be `null`; `commitsById` must not be `null` or empty, and must contain no `null` keys or values.
  2. Every `Commit` in `commitsById` must have `commit.getId().equals(entry.getKey())` and `commit.getRecipeId().equals(recipeId)`; otherwise throw `InvalidCommitGraphException`.
  3. **Parent existence check:** For every commit in `commitsById`:
     - If `commit.getParentId() != null` and `!commitsById.containsKey(commit.getParentId())`, throw `InvalidCommitGraphException("Missing parent commit " + commit.getParentId() + " for commit " + commit.getId())`.
     - If `commit.getMergeParentId() != null` and `!commitsById.containsKey(commit.getMergeParentId())`, throw `InvalidCommitGraphException("Missing merge parent commit " + commit.getMergeParentId() + " for commit " + commit.getId())`.
  4. **Acyclicity check (3-colour DFS):**
     - Verify there are no cycles when following `parentId` and `mergeParentId` pointers across all nodes in `commitsById`. If a cycle is detected, throw `InvalidCommitGraphException("Cycle detected in commit graph")`.
  5. Store `this.commitsById = Map.copyOf(commitsById)`.

---

### 4.3 `CommitGraph` Operations

1. **`public Commit getCommit(UUID commitId)`:**
   - If `commitId == null` or `!commitsById.containsKey(commitId)`, throw `InvalidCommitGraphException("Commit not found in graph: " + commitId)`.
   - Returns `commitsById.get(commitId)`.

2. **`public List<Commit> firstParentHistory(UUID headCommitId)`:**
   - Starts at `Commit current = getCommit(headCommitId)`.
   - Loops while `current != null`: adds `current` to result list, then advances `current = current.getParentId() != null ? commitsById.get(current.getParentId()) : null`.
   - Returns `List.copyOf(result)` (`[head, parent, ..., root]`).

3. **`public List<Commit> fullHistory(UUID headCommitId)`:**
   - Starts at `Commit head = getCommit(headCommitId)`.
   - Uses a `Queue<Commit>` (`ArrayDeque`) and a `Set<UUID> visited` (`HashSet`).
   - Enqueues `head` and marks `head.getId()` visited.
   - While queue is not empty:
     - Polls `Commit current` and appends to `result`.
     - If `current.getParentId() != null` and `visited.add(current.getParentId())`, enqueues `commitsById.get(current.getParentId())`.
     - If `current.getMergeParentId() != null` and `visited.add(current.getMergeParentId())`, enqueues `commitsById.get(current.getMergeParentId())`.
   - Returns `List.copyOf(result)`.

4. **`public boolean isAncestor(UUID ancestorId, UUID descendantId)`:**
   - Validates both `ancestorId` and `descendantId` exist in the graph via `getCommit(...)`.
   - If `ancestorId.equals(descendantId)`, returns `true` (reflexive).
   - Returns `fullHistory(descendantId).stream().anyMatch(c -> c.getId().equals(ancestorId))`.

5. **`public Optional<Commit> findLowestCommonAncestor(UUID commitAId, UUID commitBId)`:**
   - Validates both `commitAId` and `commitBId` exist in the graph via `getCommit(...)`.
   - Computes shortest-path distance maps `Map<UUID, Integer> distA = computeAncestorDistances(commitAId)` and `Map<UUID, Integer> distB = computeAncestorDistances(commitBId)` via BFS (where `dist(self) = 0`, `dist(parent) = 1`, etc.).
   - Collects common ancestor IDs: `Set<UUID> common = new HashSet<>(distA.keySet()); common.retainAll(distB.keySet());`.
   - If `common.isEmpty()`, returns `Optional.empty()`.
   - Filters `common` to **maximal** common ancestors: remove any `c ∈ common` for which there exists another `other ∈ common` (`!other.equals(c)`) such that `isAncestor(c, other)` is `true` (meaning `other` is a descendant of `c`, so `c` is an older ancestor above `other`).
   - Among the remaining maximal common ancestors, pick the one minimising `distA.get(id) + distB.get(id)` (tie-breaking by `distA.get(id)` ascending, then `commitsById.get(id).getCreatedAt()` descending, then `id` natural order).
   - Returns `Optional.of(commitsById.get(bestId))`.

6. **`public Branch fastForward(Branch branch, UUID expectedHeadCommitId, UUID targetCommitId)`:**
   - If `branch == null`, throw `InvalidBranchException("Branch must not be null")`.
   - If `!branch.getRecipeId().equals(this.recipeId)`, throw `InvalidBranchException("Branch belongs to a different recipe")`.
   - If `expectedHeadCommitId == null`, throw `InvalidBranchException("Expected head commit id must not be null")`.
   - Validate `branch.getHeadCommitId()` and `targetCommitId` exist in this graph (`getCommit(...)`).
   - If `!branch.getHeadCommitId().equals(expectedHeadCommitId)`, throw `NonFastForwardException("Branch head has moved: expected " + expectedHeadCommitId + " but was " + branch.getHeadCommitId())`.
   - If `branch.getHeadCommitId().equals(targetCommitId)` or `!isAncestor(branch.getHeadCommitId(), targetCommitId)`, throw `NonFastForwardException("Target commit " + targetCommitId + " is not a strict descendant of current head " + branch.getHeadCommitId())`.
   - Returns `branch.toBuilder().headCommitId(targetCommitId).build()`.

---

## 5. Required Unit Test Scenarios

### `CommitGraphTest`
1. **Linear history:** `c1 -> c2 -> c3` — `firstParentHistory(c3)` and `fullHistory(c3)` both return `[c3, c2, c1]`.
2. **Branching & merge diamond:**
   - `c1` (root) → `c2` (`main`) and `c3` (`exp`).
   - `c4` (merge commit: `parentId = c2`, `mergeParentId = c3`).
   - `firstParentHistory(c4)` returns `[c4, c2, c1]`.
   - `fullHistory(c4)` returns `[c4, c2, c3, c1]` (`c1` deduplicated).
3. **Ancestry (`isAncestor`):**
   - Reflexive: `isAncestor(c2, c2)` is `true`.
   - Direct & transitive: `isAncestor(c1, c4)` is `true`, `isAncestor(c3, c4)` (via `mergeParentId`) is `true`.
   - Non-ancestor / diverged: `isAncestor(c2, c3)` is `false`, `isAncestor(c4, c1)` is `false`.
4. **Lowest Common Ancestor (`findLowestCommonAncestor`):**
   - Same commit: `LCA(c2, c2)` is `c2`.
   - Ancestor/descendant: `LCA(c1, c4)` is `c1`; `LCA(c2, c4)` is `c2`.
   - Diverged branches: `LCA(c2, c3)` is `c1`.
   - Post-merge further evolution: `c5` on `main` (`parentId = c4`) and `c6` on `exp` (`parentId = c3`) → `LCA(c5, c6)` is `c3` (not `c1`, because `c3` is a descendant of `c1` and is an ancestor of both `c5` via `c4` and `c6`!).
5. **Multi-commit `fastForward`:**
   - Fast-forwarding `main` from `c1` directly to `c4` succeeds and returns `main` at `c4`.
   - Attempting to fast-forward with wrong `expectedHeadCommitId`, to the same commit (`c1 -> c1`), backwards (`c4 -> c1`), or across diverged branches (`c2 -> c3`) throws `NonFastForwardException`.
6. **Graph validation errors (`InvalidCommitGraphException`):**
   - Empty or `null` collection.
   - Commits from different `recipeId`s.
   - Missing `parentId` or `mergeParentId` in the collection.
   - Artificial 2-node cycle (`a.parentId = b.id` and `b.parentId = a.id`).

### `CarbonaraDomainScenarioTest` (Phase 1 Exit Criteria)
End-to-end pure-domain test exercising the complete Carbonara storyline from [`plan.md`](../../../plan.md):
1. Chef Oscar creates `Recipe` `"Carbonara Clásica"` (`oscar/carbonara-clasica`, `PUBLIC`).
2. Creates root commit `c1` with base Carbonara snapshot (`Spaghetti 320g [anchor]`, `Guanciale 100g`, `Pecorino Romano 50g`, `Whole Egg 1 unit`, `Egg Yolk 3 unit`, `Black Pepper to_taste`, 3 steps) and binds default branch `main` (`recipe.withDefaultBranchId(main.getId())`).
3. Iterates on `main` → commit `c2` ("Increase Guanciale to 150g and use 4 yolks only") and advances `main` via `main.advanceHead(c1.getId(), c2)`.
4. Creates experimental branch `exp/more-pepper` from `c1` and commits `c3` ("Toast 5g coarsely cracked black pepper in guanciale fat").
5. Builds `CommitGraph` over `[c1, c2, c3]`:
   - Verifies `firstParentHistory` of `main` is `[c2, c1]` and of `exp/more-pepper` is `[c3, c1]`.
   - Verifies `findLowestCommonAncestor(c2.getId(), c3.getId())` returns `c1`.
   - Verifies a stale commit attempt on `main` with `expectedHead = c1.getId()` throws `NonFastForwardException`.
   - Verifies `main.ensureCanBeDeleted(recipe)` throws `InvalidBranchException`, while `expBranch.ensureCanBeDeleted(recipe)` succeeds.

---

## 6. Verification Checklist (Phase 1 Exit Gate)

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply verify
```

- [ ] All unit tests across `kitchen` and `versioning` pass.
- [ ] `CarbonaraDomainScenarioTest` passes.
- [ ] `HexagonalArchitectureTest` passes with zero violations.
- [ ] JaCoCo coverage on `com.gastrogit.*.domain..` is ~100 %.
- [ ] Zero Error Prone warnings and Spotless check is clean.
