# Task 02 — Fork Domain (`ForkAttribution`), Flyway Lineage Migration & Persistence Adapters (`D5`)

- **Phase:** Phase 6 — Semantic Diff & Forks
- **Module:** `com.gastrogit.versioning.domain`, `com.gastrogit.versioning.infrastructure.out.persistence`, `com.gastrogit.discovery`, `backend/src/main/resources/db/migration`
- **Decision Record:** [ADR-010](../../decisions/010-recipe-repository-domain-model.md), [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md), [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md)
- **Depends On:** [Task 01](01-unit-normalisation-and-semantic-diff-domain.md)
- **Suggested Branch:** `feat/backend-fork-domain-and-persistence`

---

## 1. Objective

Implement the domain model, database schema migration, and persistence adapters for **Recipe Forks (`D5`)** as decided in [ADR-021 §1](../../decisions/021-phase-6-semantic-diff-and-forks.md):

1. **Fork Attribution Value Object (`ForkAttribution`):**
   - Captures both the live nullable foreign keys (`forkedFromRecipeId`, `forkedFromCommitId`) and the **immutable attribution snapshot** (`sourceOwnerHandle`, `sourceRecipeSlug`, `sourceRecipeName`, `sourceCommitHash`).
2. **Fork Factory & Invariants on `Recipe`:**
   - Extends `Recipe` with `ForkAttribution forkAttribution` while maintaining 100 % backward compatibility with existing callers that pass `forkedFromRecipeId`.
   - Adds `Recipe.createFork(...)` enforcing that a recipe cannot be forked from itself, cannot be forked by its own owner (`InvalidRecipeException`), and can only be forked if the source recipe is `PUBLIC` (`RecipeAccessDeniedException`).
3. **Database Schema Migration & Persistence Survival (`ON DELETE SET NULL`):**
   - Adds `forked_from_commit_id`, `forked_from_owner_handle`, `forked_from_recipe_slug`, `forked_from_recipe_name`, and `forked_from_commit_hash` to `repositories`.
   - Ensures that deleting the original `Recipe` sets `forked_from_repo_id = NULL` and `forked_from_commit_id = NULL` via PostgreSQL `ON DELETE SET NULL`, while the fork's row, its root `Commit` (started from the source head commit), and its immutable `ForkAttribution` fields remain intact.

---

## 2. Architectural Constraints

1. **Pure Java Domain (`HexagonalArchitectureTest.domain_is_pure_java`):**
   - `ForkAttribution` and `Recipe` in `com.gastrogit.versioning.domain.model` use only `java.*` and `lombok.*`.
2. **Backward Compatibility with Existing Tests:**
   - Existing `Recipe.builder()` calls in Phase 1/2 tests that do not set `forkAttribution` must continue to compile and pass without modification.
   - If `forkAttribution != null` and `forkedFromRecipeId == null`, `Recipe` automatically sets `this.forkedFromRecipeId = forkAttribution.getForkedFromRecipeId()`.
   - `Recipe.isFork()` returns `this.forkedFromRecipeId != null || this.forkAttribution != null`.
3. **Flyway Migration Versioning:**
   - Name the migration `V4__phase6_fork_lineage_and_attribution.sql` (or if running in a branch before Phase 5's `V3` is merged, Flyway allows non-consecutive version numbers in sequence `V1` → `V2` → `V4`, and remains compatible once `V3` is present).

---

## 3. Package & File Structure to Create / Modify

```text
backend/src/main/resources/db/migration/
└── V4__phase6_fork_lineage_and_attribution.sql                       (CREATE)

backend/src/main/java/com/gastrogit/
├── versioning/
│   ├── domain/
│   │   └── model/
│   │       ├── ForkAttribution.java                                  (CREATE)
│   │       └── Recipe.java                                           (MODIFY)
│   ├── application/
│   │   └── port/
│   │       └── out/
│   │           └── RecipeRepository.java                             (MODIFY)
│   └── infrastructure/
│       └── out/
│           └── persistence/
│               ├── PostgresRecipeRepository.java                     (MODIFY)
│               ├── RecipeJpaEntity.java                              (MODIFY)
│               └── RecipeSpringDataRepository.java                   (MODIFY)
└── discovery/
    ├── domain/
    │   └── model/
    │       └── DiscoveredRecipe.java                                 (MODIFY)
    └── infrastructure/
        └── out/
            └── persistence/
                └── PostgresRecipeSearchRepository.java               (MODIFY)

backend/src/test/java/com/gastrogit/
└── versioning/
    ├── domain/
    │   └── model/
    │       ├── ForkAttributionTest.java                              (CREATE)
    │       └── RecipeTest.java                                       (MODIFY)
    └── infrastructure/
        └── out/
            └── persistence/
                ├── PostgresRecipeRepositoryTest.java                 (MODIFY)
                └── VersioningPersistenceIT.java                      (MODIFY)
```

---

## 4. Detailed Specifications

### 4.1 Flyway Migration (`V4__phase6_fork_lineage_and_attribution.sql`)

```sql
-- ============================================================================
-- V4: Phase 6 Fork Lineage & Immutable Attribution Snapshot (ADR-021)
-- ============================================================================

ALTER TABLE repositories
    ADD COLUMN forked_from_commit_id    UUID         REFERENCES commits(id) ON DELETE SET NULL,
    ADD COLUMN forked_from_owner_handle VARCHAR(30),
    ADD COLUMN forked_from_recipe_slug  VARCHAR(100),
    ADD COLUMN forked_from_recipe_name  VARCHAR(120),
    ADD COLUMN forked_from_commit_hash  CHAR(64);

-- Ensure that whenever attribution snapshot columns are populated, all 4 snapshot fields are present
ALTER TABLE repositories
    ADD CONSTRAINT chk_repositories_fork_attribution_complete CHECK (
        (forked_from_owner_handle IS NULL
            AND forked_from_recipe_slug IS NULL
            AND forked_from_recipe_name IS NULL
            AND forked_from_commit_hash IS NULL)
        OR
        (forked_from_owner_handle IS NOT NULL
            AND forked_from_recipe_slug IS NOT NULL
            AND forked_from_recipe_name IS NOT NULL
            AND forked_from_commit_hash IS NOT NULL)
    );

CREATE INDEX idx_repositories_forked_from_repo
    ON repositories (forked_from_repo_id, created_at DESC, id DESC)
    WHERE forked_from_repo_id IS NOT NULL;
```

---

### 4.2 Domain Models (`ForkAttribution` & `Recipe`)

1. **`ForkAttribution` (`@Value @Builder(toBuilder = true)`):**
   - Fields:
     - `UUID forkedFromRecipeId` (nullable — becomes `null` if the upstream recipe is deleted)
     - `UUID forkedFromCommitId` (nullable — becomes `null` if the upstream recipe/commit is deleted)
     - `String sourceOwnerHandle` (required; trimmed, lowercase `[a-z0-9-]+`, `3..30` chars; throws `InvalidRecipeException` if null/blank/invalid)
     - `RecipeSlug sourceRecipeSlug` (required; non-null; throws `InvalidRecipeException` if null)
     - `String sourceRecipeName` (required; trimmed and internal whitespace collapsed, `1..120` chars; throws `InvalidRecipeException` if null/blank/too long)
     - `CommitHash sourceCommitHash` (required; non-null; throws `InvalidRecipeException` if null)
   - Helper method:
     - `public boolean isSourceRecipeDeleted()` → `forkedFromRecipeId == null`.

2. **`Recipe` (`com.gastrogit.versioning.domain.model.Recipe`):**
   - Add field `ForkAttribution forkAttribution;` (nullable).
   - Keep existing 9-argument constructor delegating to the 10-argument constructor (with `forkAttribution = null`) so all existing callers and tests remain binary- and source-compatible.
   - In the primary constructor:
     - Resolve `effectiveForkedFromRecipeId = (forkedFromRecipeId != null) ? forkedFromRecipeId : (forkAttribution != null ? forkAttribution.getForkedFromRecipeId() : null)`.
     - Self-fork guard: if `effectiveForkedFromRecipeId != null && effectiveForkedFromRecipeId.equals(id)` → throw `InvalidRecipeException("Recipe cannot be forked from itself")`.
     - If `forkAttribution != null && forkAttribution.getForkedFromRecipeId() != null && effectiveForkedFromRecipeId != null && !effectiveForkedFromRecipeId.equals(forkAttribution.getForkedFromRecipeId())` → throw `InvalidRecipeException("forkedFromRecipeId and forkAttribution.forkedFromRecipeId must match")`.
   - `public boolean isFork()`:
     - Returns `forkedFromRecipeId != null || forkAttribution != null`.
   - Static factory `Recipe.createFork(...)`:
     ```java
     public static Recipe createFork(
             UUID newRecipeId,
             UUID newOwnerId,
             Recipe sourceRecipe,
             String sourceOwnerHandle,
             Commit sourceHeadCommit,
             String customName,
             RecipeSlug resolvedSlug,
             String customDescription,
             RecipeVisibility visibility,
             Instant createdAt)
     ```
     - Validates `sourceRecipe != null` and `sourceHeadCommit != null`.
     - If `!sourceRecipe.isPublic()` → throws `RecipeAccessDeniedException("Cannot fork a private recipe")`.
     - If `sourceRecipe.isOwnedBy(newOwnerId)` → throws `InvalidRecipeException("Cannot fork your own recipe")`.
     - If `!sourceHeadCommit.getRecipeId().equals(sourceRecipe.getId())` → throws `InvalidRecipeException("Source commit does not belong to source recipe")`.
     - Builds `ForkAttribution` with `forkedFromRecipeId = sourceRecipe.getId()`, `forkedFromCommitId = sourceHeadCommit.getId()`, `sourceOwnerHandle`, `sourceRecipeSlug = sourceRecipe.getSlug()`, `sourceRecipeName = sourceRecipe.getName()`, `sourceCommitHash = sourceHeadCommit.getHash()`.
     - Uses `customName` if non-null/non-blank, else `sourceRecipe.getName()`.
     - Uses `customDescription` if non-null, else `sourceRecipe.getDescription()`.
     - Uses `visibility` if non-null, else `RecipeVisibility.PUBLIC`.

---

### 4.3 Outgoing Port & Persistence Updates (`RecipeRepository`, `PostgresRecipeRepository`, `DiscoveredRecipe`)

1. **`RecipeRepository` (`com.gastrogit.versioning.application.port.out.RecipeRepository`):**
   - Add:
     - `List<Recipe> findPublicForksBySourceRecipeId(UUID sourceRecipeId, Instant cursorCreatedAt, UUID cursorId, int limit);`
     - `long countPublicForksBySourceRecipeId(UUID sourceRecipeId);`
2. **`RecipeJpaEntity` & `PostgresRecipeRepository`:**
   - Map the 5 new columns (`forked_from_commit_id`, `forked_from_owner_handle`, `forked_from_recipe_slug`, `forked_from_recipe_name`, `forked_from_commit_hash`).
   - In `PostgresRecipeRepository.toDomain(RecipeJpaEntity entity)`:
     - When `entity.getForkedFromOwnerHandle() != null`, construct `ForkAttribution` (`forkedFromRecipeId = entity.getForkedFromRecipeId()`, `forkedFromCommitId = entity.getForkedFromCommitId()`, `sourceOwnerHandle = entity.getForkedFromOwnerHandle()`, `sourceRecipeSlug = RecipeSlug.of(entity.getForkedFromRecipeSlug())`, `sourceRecipeName = entity.getForkedFromRecipeName()`, `sourceCommitHash = CommitHash.of(entity.getForkedFromCommitHash())`).
3. **`DiscoveredRecipe` & `PostgresRecipeSearchRepository`:**
   - Add optional `String forkedFromOwnerHandle` and `String forkedFromRecipeSlug` to `DiscoveredRecipe` so recipe cards in Explore can also display the *"Adapted from @owner/slug"* badge without extra queries.

---

## 5. Required Test Scenarios

### Unit Tests (`ForkAttributionTest` & `RecipeTest`)
1. `ForkAttribution` normalises `sourceRecipeName` whitespace, validates `sourceOwnerHandle`, and rejects null required fields with `InvalidRecipeException`.
2. `ForkAttribution.isSourceRecipeDeleted()` returns `true` when `forkedFromRecipeId == null` and `false` when non-null.
3. `Recipe.createFork(...)` builds a valid forked `Recipe` with `isFork() == true` and complete `ForkAttribution`.
4. `Recipe.createFork(...)` rejects self-forking (`sourceRecipe.isOwnedBy(newOwnerId)`) with `InvalidRecipeException("Cannot fork your own recipe")` and rejects private source recipes with `RecipeAccessDeniedException`.
5. `Recipe` constructed with `forkedFromRecipeId == null` but non-null `forkAttribution` (simulating post-deletion of the upstream recipe) has `isFork() == true` and `getForkAttribution().isSourceRecipeDeleted() == true`.

### Integration Tests (`VersioningPersistenceIT`)
1. **Persist & load fork with attribution:**
   - Save upstream recipe `oscar/carbonara-clasica` with root commit `c1`.
   - Save forked recipe `mario/carbonara-clasica` with `ForkAttribution` pointing to `oscar/carbonara-clasica` and `c1`, plus its own root commit `c1_fork` (with `c1`'s snapshot).
   - Verify `findPublicForksBySourceRecipeId` and `countPublicForksBySourceRecipeId` return `mario/carbonara-clasica` (`count = 1`).
2. **Upstream recipe deletion keeps the fork intact (`D5`):**
   - Delete `oscar/carbonara-clasica` via `recipeRepository.deleteById(oscarRecipe.getId())`.
   - Reload `mario/carbonara-clasica` from PostgreSQL:
     - The fork recipe still exists and its own root commit `c1_fork` and `main` branch are intact.
     - `forkedFromRecipeId` is `null` and `forkAttribution.getForkedFromCommitId()` is `null`.
     - `forkAttribution.getSourceOwnerHandle()` is `"oscar"`, `sourceRecipeSlug` is `"carbonara-clasica"`, `sourceRecipeName` is `"Carbonara Clásica"`, and `sourceCommitHash` is `c1.getHash()`.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply verify
```

- [ ] `V4__phase6_fork_lineage_and_attribution.sql` applies cleanly on PostgreSQL 17.
- [ ] `ForkAttributionTest`, `RecipeTest`, `PostgresRecipeRepositoryTest`, and `VersioningPersistenceIT` pass.
- [ ] `HexagonalArchitectureTest` passes.
