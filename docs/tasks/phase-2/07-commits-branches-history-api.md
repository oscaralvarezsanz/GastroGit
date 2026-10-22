# Task 07 — Commits, Branches & History Application & REST API

- **Phase:** Phase 2 — Persistence, REST API & Security
- **Module:** `com.gastrogit.versioning.application`, `com.gastrogit.versioning.infrastructure.in`
- **Decision Record:** [ADR-011](../../decisions/011-commit-model-and-merkle-hashing.md), [ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md), [ADR-013](../../decisions/013-commit-graph-history-and-lca.md), [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md)
- **Depends On:** [Task 05](05-versioning-persistence-adapters.md), [Task 06](06-recipes-application-and-api.md)
- **Suggested Branch:** `feat/versioning-commits-branches-history`

---

## 1. Objective

Implement the application ports, use-case services, and REST endpoints for creating commits on a branch (with optimistic locking via `expectedHeadCommitId` and content-addressed commit reuse when `(recipeId, commitHash)` already exists), fetching any commit by hash or ID, creating/listing/deleting branches (supporting hierarchical names like `exp/more-pepper` and protecting the default branch), and querying paginated commit history (`firstParentHistory` via `ltree` or full DAG history via `CommitGraph`).

---

## 2. Architectural Constraints

1. **Content-Addressed Reuse ([ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md)):**
   - When creating a commit on a branch:
     1. Verify the requester owns the recipe (`RecipeAccessDeniedException` if not).
     2. Load the target `Branch` and verify `branch.getHeadCommitId().equals(expectedHeadCommitId)` (otherwise throw `NonFastForwardException`).
     3. Load the current head `Commit` and construct the candidate child commit via `Commit.createChild(...)` (which enforces the no-op snapshot guard and calculates the deterministic `CommitHash`).
     4. Check `commitRepository.findByRecipeIdAndHash(recipe.getId(), candidate.getHash())`:
        - If present, reuse that persisted `Commit` instance.
        - If absent, persist `candidate` via `commitRepository.saveChild(candidate)`.
     5. Advance the branch head atomically via `branchRepository.updateHeadCas(branch, expectedHeadCommitId, resolvedCommit.getId())`.
2. **Default Branch Deletion Guard ([ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md)):**
   - Calling `branch.ensureCanBeDeleted(recipe)` before `branchRepository.deleteById(branch.getId())` ensures the default branch (`main`) can never be deleted (`HTTP 400 VALIDATION_ERROR`).

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/versioning/
├── domain/exception/
│   ├── BranchNotFoundException.java
│   ├── CommitNotFoundException.java
│   └── DuplicateBranchException.java
├── application/
│   ├── port/in/
│   │   ├── CreateBranchPort.java
│   │   ├── CreateCommitPort.java
│   │   ├── DeleteBranchPort.java
│   │   ├── GetCommitHistoryPort.java
│   │   ├── GetCommitPort.java
│   │   └── ListBranchesPort.java
│   └── service/
│       ├── BranchApplicationService.java
│       └── CommitApplicationService.java
└── infrastructure/in/web/
    ├── BranchController.java
    └── CommitController.java

backend/src/test/java/com/gastrogit/versioning/
├── application/service/
│   ├── BranchApplicationServiceTest.java
│   └── CommitApplicationServiceTest.java
└── VersioningGitFlowIT.java
```

---

## 4. Detailed Component Specifications

### 4.1 Incoming Ports (`com.gastrogit.versioning.application.port.in`)

1. **`CreateCommitPort`:**
   - `CommitResult createCommit(CreateCommitCommand command);`
   - `record CreateCommitCommand(String ownerHandle, String recipeSlug, UUID authorId, String branchName, UUID expectedHeadCommitId, String message, RecipeSnapshot snapshot) {}`
   - `record CommitResult(Commit commit, String authorHandle, Branch updatedBranch, boolean reusedExistingCommit) {}`
2. **`GetCommitPort`:**
   - `CommitView getCommit(String ownerHandle, String recipeSlug, String commitRef, UUID requesterId);`
   - `CommitRef` resolves either a 64-char hex `CommitHash` or a `UUID` commit ID.
3. **`GetCommitHistoryPort`:**
   - `CommitHistoryPage getHistory(HistoryQuery query);`
   - `record HistoryQuery(String ownerHandle, String recipeSlug, UUID requesterId, String branchName, boolean firstParentOnly, String cursor, int limit) {}`
   - `record CommitHistoryPage(List<CommitSummaryView> items, List<Branch> branches, String nextCursor, boolean hasMore) {}`
4. **`CreateBranchPort` / `ListBranchesPort` / `DeleteBranchPort`:**
   - `Branch createBranch(String ownerHandle, String recipeSlug, UUID requesterId, String branchName, UUID sourceCommitId);`
   - `List<Branch> listBranches(String ownerHandle, String recipeSlug, UUID requesterId);`
   - `void deleteBranch(String ownerHandle, String recipeSlug, UUID requesterId, String branchName);`

---

## 5. Required Test Scenarios

### `CommitApplicationServiceTest` & `BranchApplicationServiceTest` (Unit Tests)
1. Creating a commit with unchanged snapshot throws `InvalidCommitException` (no-op guard).
2. Creating a commit with stale `expectedHeadCommitId` throws `NonFastForwardException`.
3. Creating a commit whose `(recipeId, commitHash)` already exists in `commitRepository` reuses the existing `Commit` without calling `saveChild` and advances the branch head via `updateHeadCas`.
4. Deleting the default branch throws `InvalidBranchException`.

### `VersioningGitFlowIT` (Testcontainers End-to-End Git-for-Cooking Flow)
1. **Create Recipe + Iterate on `main`:**
   - Chef `"oscar"` creates `"Carbonara Clásica"` (`c1` on `main`).
   - Commits `c2` ("Increase guanciale to 150g") on `main` with `expectedHeadCommitId = c1.id` → `201 Created`, `main` head is now `c2.id`.
2. **Optimistic Locking (`409 NON_FAST_FORWARD`):**
   - Attempting another commit on `main` passing stale `expectedHeadCommitId = c1.id` returns `409 Conflict` with `errorCode = "NON_FAST_FORWARD"`.
3. **Branching & Hierarchical Branch Names (`exp/more-pepper`):**
   - Creates branch `"exp/more-pepper"` from `c1.id` → `201 Created`.
   - Commits `c3` on `"exp/more-pepper"` → `201 Created`.
4. **Content-Addressed Commit Reuse Across Branches:**
   - Creates branch `"exp/guanciale-test"` from `c1.id` and commits the **exact same snapshot** as `c2` with a different commit message `"Testing 150g guanciale"`.
   - Because `CommitHash` depends on `(parentHash, snapshotHash)`, the server reuses `c2` (`commit.id == c2.id`, `commit.hash == c2.hash`) and moves `"exp/guanciale-test"` to `c2.id` without duplicate row error!
5. **History & Lookup:**
   - `GET /api/v1/recipes/oscar/carbonara-clasica/commits/{c2.hash}` returns the full `c2` snapshot.
   - `GET /api/v1/recipes/oscar/carbonara-clasica/history?branch=main&firstParentOnly=true` returns `[c2, c1]` alongside the recipe's branch pointers.
6. **Branch Deletion Protection:**
   - `DELETE .../branches?name=main` returns `400 Bad Request` (`VALIDATION_ERROR`).
   - `DELETE .../branches?name=exp/guanciale-test` returns `204 No Content`.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply verify
```

- [ ] `CommitApplicationServiceTest`, `BranchApplicationServiceTest`, and `VersioningGitFlowIT` pass.
- [ ] `HexagonalArchitectureTest` passes.
- [ ] Zero Error Prone warnings and Spotless check is clean.
