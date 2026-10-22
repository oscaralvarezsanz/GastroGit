# Task 05 — Versioning Persistence Adapters (`JSONB` Snapshot, `ltree`, CAS)

- **Phase:** Phase 2 — Persistence, REST API & Security
- **Module:** `com.gastrogit.versioning.application.port.out`, `com.gastrogit.versioning.infrastructure.out.persistence`
- **Decision Record:** [ADR-011](../../decisions/011-commit-model-and-merkle-hashing.md), [ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md), [ADR-013](../../decisions/013-commit-graph-history-and-lca.md), [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md)
- **Depends On:** [Task 02 — Database Schema & Flyway Migrations](02-database-schema-and-migrations.md)
- **Suggested Branch:** `feat/versioning-persistence`

---

## 1. Objective

Define the outgoing persistence ports in `com.gastrogit.versioning.application.port.out` (`RecipeRepository`, `CommitRepository`, `BranchRepository`) and implement their PostgreSQL adapters in `com.gastrogit.versioning.infrastructure.out.persistence`, covering `RecipeSnapshot` ↔ `JSONB` serialisation, `ltree` path materialisation (`c_<uuidWithoutHyphens>`), recursive-CTE / `ltree` history queries, content-addressed commit lookup (`findByRecipeIdAndHash`), and atomic Compare-And-Swap (`CAS`) branch head updates.

---

## 2. Architectural Constraints

1. **Hash Integrity on Round-Trip:** Deserialising a `RecipeSnapshot` from PostgreSQL `JSONB` must reconstruct the exact domain value objects (`MeasuredQuantity`, `UnmeasuredQuantity`, `RecipeIngredient`, `CookingStep`, `Temperature`, `CookingMetadata`) such that `reloadedSnapshot.calculateHash()` and `CommitHash.calculate(...)` are 100 % identical to the original domain instance.
2. **Pure Application Ports (`HexagonalArchitectureTest`):** Outgoing ports in `com.gastrogit.versioning.application.port.out` must only use domain types and `java.*`.
3. **Compare-And-Swap Concurrency ([ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md)):** Branch head updates must execute a single atomic SQL `UPDATE branches SET head_commit_id = :newHeadCommitId WHERE id = :branchId AND head_commit_id = :expectedHeadCommitId`. If `0` rows are affected, throw `NonFastForwardException`.

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/versioning/
├── application/port/out/
│   ├── BranchRepository.java
│   ├── CommitRepository.java
│   └── RecipeRepository.java
└── infrastructure/out/persistence/
    ├── BranchPersistenceAdapter.java
    ├── CommitPersistenceAdapter.java
    ├── LtreePathHelper.java
    ├── PostgresRecipeRepository.java
    ├── RecipeJpaEntity.java
    ├── RecipeSpringDataRepository.java
    └── json/
        └── RecipeSnapshotJsonCodec.java

backend/src/test/java/com/gastrogit/versioning/infrastructure/out/persistence/
├── RecipeSnapshotJsonCodecTest.java
└── VersioningPersistenceIT.java
```

---

## 4. Detailed Component Specifications

### 4.1 Outgoing Ports (`com.gastrogit.versioning.application.port.out`)

1. **`RecipeRepository`:**
   - `Recipe save(Recipe recipe);`
   - `Optional<Recipe> findById(UUID id);`
   - `Optional<Recipe> findByOwnerIdAndSlug(UUID ownerId, RecipeSlug slug);`
   - `boolean existsByOwnerIdAndSlug(UUID ownerId, RecipeSlug slug);`
   - `List<Recipe> findByOwnerId(UUID ownerId, Instant cursorCreatedAt, UUID cursorId, int limit);`
   - `List<Recipe> findPublicByOwnerId(UUID ownerId, Instant cursorCreatedAt, UUID cursorId, int limit);`
   - `void deleteById(UUID id);`
2. **`CommitRepository`:**
   - `Commit saveRoot(Commit rootCommit);`
   - `Commit saveChild(Commit childCommit);`
   - `Commit saveMerge(Commit mergeCommit);`
   - `Optional<Commit> findById(UUID id);`
   - `Optional<Commit> findByRecipeIdAndHash(UUID recipeId, CommitHash hash);`
   - `List<Commit> findAllByRecipeId(UUID recipeId);`
   - `List<Commit> findFirstParentHistory(UUID recipeId, UUID headCommitId, int offset, int limit);`
3. **`BranchRepository`:**
   - `Branch save(Branch branch);`
   - `Optional<Branch> findById(UUID id);`
   - `Optional<Branch> findByRecipeIdAndName(UUID recipeId, BranchName name);`
   - `List<Branch> findAllByRecipeId(UUID recipeId);`
   - `Branch updateHeadCas(Branch branch, UUID expectedHeadCommitId, UUID newHeadCommitId);`
   - `void deleteById(UUID id);`

---

### 4.2 `RecipeSnapshotJsonCodec` (`versioning.infrastructure.out.persistence.json`)

- Serialises `RecipeSnapshot` to a structured JSON document for PostgreSQL `JSONB` (preserving field names `ingredients`, `steps`, `metadata` so GIN `jsonb_path_ops` queries work naturally in Phase 10):
  - Ingredient JSON object: `{ "slug": "guanciale", "name": "Guanciale", "quantity": { "amount": "150", "unit": "g" }, "preparation": "cut into strips", "optional": false, "anchor": false }` (for `UnmeasuredQuantity`, `"amount"` is `null` and `"unit"` is `"to_taste"`).
  - Step JSON object: `{ "id": "step-1", "stepNumber": 1, "instruction": "...", "durationSeconds": 480, "temperature": { "degrees": 180, "unit": "C" } }`.
  - Metadata JSON object: `{ "servings": 4, "prepTimeMinutes": 10, "cookTimeMinutes": 15, "difficulty": "MEDIUM", "notes": "..." }`.
- Reconstructs `RecipeSnapshot` via the validated domain builders.

---

### 4.3 `LtreePathHelper` & `CommitPersistenceAdapter`

- `LtreePathHelper.toLabel(UUID commitId)` → returns `"c_" + commitId.toString().replace("-", "")`.
- On `saveRoot(Commit)`: `tree_path` is `LtreePathHelper.toLabel(root.getId())::ltree`.
- On `saveChild(Commit)` / `saveMerge(Commit)`: fetches parent's `tree_path` (`SELECT tree_path::text FROM commits WHERE id = :parentId AND repo_id = :repoId`) and inserts `(:parentTreePath || '.' || :childLabel)::ltree`.
- Uses Spring `JdbcClient` for `commits` and `branches` so `ltree` casts (`::ltree`), `JSONB` casts (`::jsonb`), and `UPDATE ... WHERE head_commit_id = :expected` are explicit, type-safe, and free of Hibernate custom UserType boilerplate.
- **First-parent history query using `ltree` GiST index:**
  ```sql
  SELECT id, repo_id, author_id, parent_id, merge_parent_id, commit_hash, message, snapshot::text, created_at
  FROM commits
  WHERE repo_id = :recipeId
    AND tree_path @> (SELECT tree_path FROM commits WHERE id = :headCommitId AND repo_id = :recipeId)
  ORDER BY nlevel(tree_path) DESC
  OFFSET :offset LIMIT :limit
  ```
  *(Wait: in `ltree`, `ancestor @> descendant` means `tree_path` is an ancestor of the head commit's `tree_path`! Ordering by `nlevel(tree_path) DESC` returns `[head, parent, ..., root]` in a single index-assisted query without even needing recursion for first-parent history!)*

---

## 5. Required Test Scenarios

### `RecipeSnapshotJsonCodecTest` (Unit Test)
1. Round-trips the Carbonara `RecipeSnapshot` (with `MeasuredQuantity`, `UnmeasuredQuantity`, `anchor = true`, `optional = true`, `Temperature`, nullable fields) to JSON and back; asserts `reloaded.equals(original)` and `reloaded.calculateHash().equals(original.calculateHash())`.

### `VersioningPersistenceIT` (Testcontainers Integration Test)
1. **Recipe + Root Commit + `main` Branch persistence:** saves recipe, root commit `c1`, `main` branch, binds `defaultBranchId`, and reloads all three.
2. **`ltree` first-parent history:** saves `c1 -> c2 -> c3` on `main` and `c4` on `exp/more-pepper` (parent `c1`); verifies `findFirstParentHistory(recipeId, c3.id, 0, 10)` returns `[c3, c2, c1]` in exact order using the `ltree` `@>` operator and `nlevel(tree_path) DESC`.
3. **Full DAG reload into `CommitGraph`:** loads `findAllByRecipeId`, builds `CommitGraph.of(commits)`, and verifies `findLowestCommonAncestor(c3.id, c4.id)` returns `c1`.
4. **Content-addressed commit lookup:** `findByRecipeIdAndHash(recipeId, c2.getHash())` returns `Optional.of(c2)`.
5. **CAS branch update (`updateHeadCas`):**
   - Succeeds when `expectedHeadCommitId` matches current `head_commit_id` in DB.
   - Throws `NonFastForwardException` when `expectedHeadCommitId` is stale (simulating a concurrent update).

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply verify
```

- [ ] `RecipeSnapshotJsonCodecTest` and `VersioningPersistenceIT` pass.
- [ ] `HexagonalArchitectureTest` passes.
- [ ] Zero Error Prone warnings and Spotless check is clean.
