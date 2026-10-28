# Commits, Branches & History Application & REST API Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the incoming application ports, use-case services (`CommitApplicationService`, `BranchApplicationService`), and REST controllers (`CommitController`, `BranchController`) for committing with optimistic locking and content-addressed deduplication, commit retrieval by hash/UUID, branch management (create/list/delete with default branch protection), and commit history DAG/first-parent pagination, strictly adhering to Hexagonal Architecture.

**Architecture:** Ports & Adapters (Hexagonal Architecture) within a modular monolith. Application services orchestrate domain models (`Commit`, `Branch`, `CommitGraph`, `Recipe`) and invoke outgoing persistence ports (`CommitRepository`, `BranchRepository`, `RecipeRepository`) and cross-module incoming port (`GetUserProfilePort`). The infrastructure layer exposes Spring MVC REST controllers implementing generated OpenAPI `CommitsApi` and `BranchesApi`, mapping DTOs via `RecipeWebMapper`.

**Tech Stack:** Java 21, Spring Boot 4.1.1, Spring Security (OAuth2 Resource Server / JWT), MapStruct 1.6.3, OpenAPI Generator 7.12.0, ArchUnit 1.5.1, Testcontainers (PostgreSQL 17), JUnit 5, AssertJ, Mockito.

**Spec:** `docs/tasks/phase-2/07-commits-branches-history-api.md`

## Global Constraints

- **Hexagonal Architecture Layering:** `com.gastrogit.versioning.application` must only depend on `domain` packages and `com.gastrogit.identity.application.port.in.GetUserProfilePort`; it must NEVER depend on `infrastructure` or web/persistence frameworks.
- **Cross-module Boundary:** `versioning` communicates with `identity` exclusively via `GetUserProfilePort`, never on `identity.infrastructure` or `identity.application.service`.
- **Content-Addressed Reuse (ADR-015):** When creating a child commit, check `commitRepository.findByRecipeIdAndHash(recipeId, candidate.getHash())`. If present, reuse the existing commit instance and advance the branch head via `updateHeadCas` without saving a duplicate row.
- **Optimistic Locking / CAS (ADR-012, ADR-015):** A commit on a branch requires `branch.getHeadCommitId().equals(expectedHeadCommitId)` in memory, followed by DB-level `updateHeadCas`. If the head has moved, throw `NonFastForwardException` (mapped to HTTP 409 `NON_FAST_FORWARD`).
- **Default Branch Deletion Guard (ADR-012):** Deleting the default branch (`main`) must be rejected by calling `branch.ensureCanBeDeleted(recipe)` before `branchRepository.deleteById(...)`, throwing `InvalidBranchException` (mapped to HTTP 400 `VALIDATION_ERROR`).
- **Quality Gates:** Zero Error Prone warnings, Spotless check passes (`mvn spotless:check`), `HexagonalArchitectureTest` passes.

## Review Focus

1. **No-op commit creation guard:** Attempting to commit a snapshot identical to the parent commit's snapshot must throw `InvalidCommitException` and return HTTP 400 `VALIDATION_ERROR`.
2. **Stale `expectedHeadCommitId` rejection:** Passing a stale `expectedHeadCommitId` when committing on a branch must throw `NonFastForwardException` and return HTTP 409 `NON_FAST_FORWARD`.
3. **Content-addressed commit reuse across branches:** Creating a branch from `c1` and committing the exact same snapshot as `c2` (even with a different message) must reuse the existing `c2` instance (`commit.id == c2.id`, `commit.hash == c2.hash`) without persisting a new commit row.
4. **Default branch deletion protection:** Attempting `DELETE /api/v1/recipes/{owner}/{slug}/branches?name=main` must return HTTP 400 `VALIDATION_ERROR` and preserve the branch.
5. **Private recipe access control on commit & branch endpoints:** Committing or modifying branches on a recipe not owned by the requester must throw `RecipeAccessDeniedException` (HTTP 403 `ACCESS_DENIED`). Querying commits or branches on a private recipe when unauthenticated or not owner must throw `RecipeAccessDeniedException` (HTTP 403 `ACCESS_DENIED`).

---

### Task 1: Domain `HistoryCursor` & Incoming Ports

**Files:**
- Create: `backend/src/main/java/com/gastrogit/versioning/domain/model/HistoryCursor.java`
- Modify: `backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/CursorCodec.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/application/port/in/CreateCommitPort.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/application/port/in/GetCommitPort.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/application/port/in/GetCommitHistoryPort.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/application/port/in/CreateBranchPort.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/application/port/in/ListBranchesPort.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/application/port/in/DeleteBranchPort.java`
- Create: `backend/src/test/java/com/gastrogit/versioning/domain/model/HistoryCursorTest.java`
- Modify: `backend/src/test/java/com/gastrogit/versioning/infrastructure/in/web/CursorCodecTest.java`

**Interfaces:**
- Produces:
  - `HistoryCursor(int offset)` with `String encode()` and `static HistoryCursor decode(String cursor)`.
  - `CreateCommitPort`:
    - `CommitResult createCommit(CreateCommitCommand command)`
    - `record CreateCommitCommand(String ownerHandle, String recipeSlug, UUID authorId, String branchName, UUID expectedHeadCommitId, String message, RecipeSnapshot snapshot)`
    - `record CommitResult(Commit commit, String authorHandle, Branch updatedBranch, boolean reusedExistingCommit)`
  - `GetCommitPort`:
    - `CommitView getCommit(String ownerHandle, String recipeSlug, String commitRef, UUID requesterId)`
    - `record CommitView(Commit commit, String authorHandle)`
  - `GetCommitHistoryPort`:
    - `CommitHistoryPage getHistory(HistoryQuery query)`
    - `record HistoryQuery(String ownerHandle, String recipeSlug, UUID requesterId, String branchName, boolean firstParentOnly, String cursor, int limit)`
    - `record CommitSummaryView(Commit commit, String authorHandle)`
    - `record CommitHistoryPage(List<CommitSummaryView> items, List<Branch> branches, String nextCursor, boolean hasMore)`
  - `CreateBranchPort`:
    - `Branch createBranch(String ownerHandle, String recipeSlug, UUID requesterId, String branchName, UUID sourceCommitId)`
  - `ListBranchesPort`:
    - `List<Branch> listBranches(String ownerHandle, String recipeSlug, UUID requesterId)`
  - `DeleteBranchPort`:
    - `void deleteBranch(String ownerHandle, String recipeSlug, UUID requesterId, String branchName)`

- [ ] **Step 1: Write the failing unit test for `HistoryCursor`**

Create `backend/src/test/java/com/gastrogit/versioning/domain/model/HistoryCursorTest.java`:
- Test round-trip encoding and decoding of non-negative offsets.
- Test rejection of negative offsets during constructor and decoding.
- Test decoding of null or blank returns null.
- Test decoding of malformed string throws `IllegalArgumentException`.

- [ ] **Step 2: Run test to verify it fails**

Run: `mvn -f backend/pom.xml test -Dtest=HistoryCursorTest`
Expected: FAIL (`HistoryCursor` not found)

- [ ] **Step 3: Implement `HistoryCursor`, update `CursorCodec`, and create incoming ports**

1. Create `backend/src/main/java/com/gastrogit/versioning/domain/model/HistoryCursor.java`:
   `public record HistoryCursor(int offset)` with validation (`offset >= 0`), Base64URL encoding without padding, and safe decoding.
2. Delegate `CursorCodec.encodeOffsetCursor` and `CursorCodec.decodeOffsetCursor` to `HistoryCursor`.
3. Create all 6 incoming ports in `com.gastrogit.versioning.application.port.in`:
   - `CreateCommitPort.java`
   - `GetCommitPort.java`
   - `GetCommitHistoryPort.java`
   - `CreateBranchPort.java`
   - `ListBranchesPort.java`
   - `DeleteBranchPort.java`

- [ ] **Step 4: Run tests to verify they pass**

Run: `mvn -f backend/pom.xml test -Dtest=HistoryCursorTest,CursorCodecTest,HexagonalArchitectureTest`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add backend/src/main/java/com/gastrogit/versioning/domain/model/HistoryCursor.java backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/CursorCodec.java backend/src/main/java/com/gastrogit/versioning/application/port/in/ backend/src/test/java/com/gastrogit/versioning/domain/model/HistoryCursorTest.java
git commit -m "feat(versioning): add domain HistoryCursor and incoming commit/branch ports"
```

---

### Task 2: `CommitApplicationService` & Unit Tests

**Files:**
- Create: `backend/src/main/java/com/gastrogit/versioning/application/service/CommitApplicationService.java`
- Create: `backend/src/test/java/com/gastrogit/versioning/application/service/CommitApplicationServiceTest.java`

**Interfaces:**
- Consumes:
  - `RecipeRepository`
  - `BranchRepository`
  - `CommitRepository`
  - `GetUserProfilePort`
  - `CreateCommitPort`, `GetCommitPort`, `GetCommitHistoryPort`
- Produces:
  - `CommitApplicationService` implementing `CreateCommitPort`, `GetCommitPort`, and `GetCommitHistoryPort`.

- [ ] **Step 1: Write unit tests in `CommitApplicationServiceTest`**

Follow the `Unit Testing Style Guide`:
- Wire SUT by hand through constructor with `private final ... = mock(...)`.
- Test scenarios:
  1. `shouldCreateCommitSuccessfullyWhenNewSnapshotProvided`
  2. `shouldReuseExistingCommitWhenHashAlreadyExistsInRecipe` (verify `saveChild` is never called, `updateHeadCas` called with reused commit ID, `reusedExistingCommit == true`).
  3. `shouldThrowInvalidCommitWhenSnapshotIsUnchanged` (no-op guard: verify `commitRepository.saveChild` and `branchRepository.updateHeadCas` never called).
  4. `shouldThrowNonFastForwardWhenExpectedHeadDoesNotMatch` (verify `commitRepository.saveChild` never called).
  5. `shouldThrowRecipeAccessDeniedWhenAuthorIsNotRecipeOwner` (verify neither commit nor branch touched).
  6. `shouldThrowRecipeNotFoundWhenRecipeOrOwnerDoesNotExist`.
  7. `shouldThrowBranchNotFoundWhenBranchDoesNotExist`.
  8. `shouldGetCommitBy64CharHash`.
  9. `shouldGetCommitByUuid`.
  10. `shouldThrowCommitNotFoundWhenRefIsNeitherValidHashNorFound`.
  11. `shouldThrowRecipeAccessDeniedWhenGettingCommitOfPrivateRecipeAsNonOwner`.
  12. `shouldGetFirstParentHistoryPaginated`.
  13. `shouldGetFullDagHistoryPaginated`.

- [ ] **Step 2: Run test to verify it fails**

Run: `mvn -f backend/pom.xml test -Dtest=CommitApplicationServiceTest`
Expected: FAIL (`CommitApplicationService` not found)

- [ ] **Step 3: Implement `CommitApplicationService`**

Implement `CommitApplicationService`:
- Annotate with `@Service` and `@Transactional(readOnly = true)`.
- `createCommit(CreateCommitCommand command)`:
  - Resolve owner (`getUserProfilePort.getByHandle`), recipe (`recipeRepository.findByOwnerIdAndSlug`).
  - Guard `recipe.isOwnedBy(command.authorId())` -> `RecipeAccessDeniedException`.
  - Look up branch by `recipe.getId()` and `BranchName.of(command.branchName())` -> `BranchNotFoundException`.
  - Guard `branch.getHeadCommitId().equals(command.expectedHeadCommitId())` -> `NonFastForwardException`.
  - Fetch parent commit (`commitRepository.findById`) -> `CommitNotFoundException`.
  - Construct candidate child via `Commit.createChild(...)` (which validates changed snapshot).
  - Check `commitRepository.findByRecipeIdAndHash(recipe.getId(), candidate.getHash())`.
  - If present: reuse persisted commit, `reusedExistingCommit = true`.
  - If absent: persist via `commitRepository.saveChild(candidate)`, `reusedExistingCommit = false`.
  - Advance branch head atomically: `branchRepository.updateHeadCas(branch, command.expectedHeadCommitId(), resolvedCommit.getId())`.
  - Return `new CommitResult(resolvedCommit, owner.getHandle().getValue(), updatedBranch, reusedExistingCommit)`.
- `getCommit(String ownerHandle, String recipeSlug, String commitRef, UUID requesterId)`:
  - Resolve owner and recipe.
  - Guard `recipe.isVisibleTo(requesterId)` -> `RecipeAccessDeniedException`.
  - Parse `commitRef`: if 64 hex characters -> `commitRepository.findByRecipeIdAndHash(recipe.getId(), CommitHash.of(commitRef))`. If UUID -> `commitRepository.findById(uuid)` ensuring commit belongs to recipe. Otherwise -> `CommitNotFoundException`.
  - Return `new CommitView(commit, owner.getHandle().getValue())`.
- `getHistory(HistoryQuery query)`:
  - Resolve owner and recipe.
  - Guard `recipe.isVisibleTo(query.requesterId())` -> `RecipeAccessDeniedException`.
  - Resolve target branch (by name if provided, otherwise `recipe.getDefaultBranchId()`).
  - Decode offset cursor from `query.cursor()` using `HistoryCursor.decode(query.cursor())` (defaults to 0).
  - If `query.firstParentOnly()`: call `commitRepository.findFirstParentHistory(recipe.getId(), branch.getHeadCommitId(), offset, limit + 1)`.
  - If DAG history (`!query.firstParentOnly()`): call `commitRepository.findAllByRecipeId(recipe.getId())`, build `CommitGraph.of(...)`, call `graph.fullHistory(branch.getHeadCommitId())`, slice with offset and limit + 1.
  - Slice items, compute `hasMore` and `nextCursor`, load `branchRepository.findAllByRecipeId(recipe.getId())`.
  - Return `CommitHistoryPage`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `mvn -f backend/pom.xml test -Dtest=CommitApplicationServiceTest,HexagonalArchitectureTest`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add backend/src/main/java/com/gastrogit/versioning/application/service/CommitApplicationService.java backend/src/test/java/com/gastrogit/versioning/application/service/CommitApplicationServiceTest.java
git commit -m "feat(versioning): implement CommitApplicationService and unit tests"
```

---

### Task 3: `BranchApplicationService` & Unit Tests

**Files:**
- Create: `backend/src/main/java/com/gastrogit/versioning/application/service/BranchApplicationService.java`
- Create: `backend/src/test/java/com/gastrogit/versioning/application/service/BranchApplicationServiceTest.java`

**Interfaces:**
- Consumes:
  - `RecipeRepository`
  - `BranchRepository`
  - `CommitRepository`
  - `GetUserProfilePort`
  - `CreateBranchPort`, `ListBranchesPort`, `DeleteBranchPort`
- Produces:
  - `BranchApplicationService` implementing `CreateBranchPort`, `ListBranchesPort`, `DeleteBranchPort`.

- [ ] **Step 1: Write unit tests in `BranchApplicationServiceTest`**

Follow the `Unit Testing Style Guide`:
- Test scenarios:
  1. `shouldCreateBranchSuccessfully`: verifies hierarchical branch name `exp/more-pepper` created from valid source commit ID.
  2. `shouldThrowDuplicateBranchWhenBranchNameAlreadyExists`.
  3. `shouldThrowCommitNotFoundWhenSourceCommitDoesNotExist`.
  4. `shouldThrowRecipeAccessDeniedWhenNonOwnerCreatesBranch`.
  5. `shouldListBranchesSuccessfullyForPublicRecipe`.
  6. `shouldThrowRecipeAccessDeniedWhenNonOwnerListsBranchesOfPrivateRecipe`.
  7. `shouldDeleteNonDefaultBranchSuccessfully`.
  8. `shouldThrowInvalidBranchWhenAttemptingToDeleteDefaultBranch` (verifies `branchRepository.deleteById` is `never()` called).
  9. `shouldThrowBranchNotFoundWhenDeletingNonExistentBranch`.
  10. `shouldThrowRecipeAccessDeniedWhenNonOwnerDeletesBranch`.

- [ ] **Step 2: Run test to verify it fails**

Run: `mvn -f backend/pom.xml test -Dtest=BranchApplicationServiceTest`
Expected: FAIL (`BranchApplicationService` not found)

- [ ] **Step 3: Implement `BranchApplicationService`**

Implement `BranchApplicationService`:
- Annotate with `@Service` and `@Transactional(readOnly = true)`.
- `createBranch(ownerHandle, recipeSlug, requesterId, branchName, sourceCommitId)`:
  - Resolve owner and recipe.
  - Guard `recipe.isOwnedBy(requesterId)` -> `RecipeAccessDeniedException`.
  - Validate and normalize `BranchName.of(branchName)`.
  - Guard duplicate branch: `branchRepository.findByRecipeIdAndName(recipe.getId(), name)` -> `DuplicateBranchException`.
  - Load source commit: `commitRepository.findById(sourceCommitId)`. Ensure it belongs to `recipe.getId()` -> `CommitNotFoundException`.
  - Create `Branch.create(UUID.randomUUID(), recipe.getId(), name, sourceCommit, Instant.now())`.
  - Save via `branchRepository.save(...)` and return.
- `listBranches(ownerHandle, recipeSlug, requesterId)`:
  - Resolve owner and recipe.
  - Guard `recipe.isVisibleTo(requesterId)` -> `RecipeAccessDeniedException`.
  - Return `branchRepository.findAllByRecipeId(recipe.getId())`.
- `deleteBranch(ownerHandle, recipeSlug, requesterId, branchName)`:
  - Resolve owner and recipe.
  - Guard `recipe.isOwnedBy(requesterId)` -> `RecipeAccessDeniedException`.
  - Load branch: `branchRepository.findByRecipeIdAndName(...)` -> `BranchNotFoundException`.
  - Guard default branch: `branch.ensureCanBeDeleted(recipe)`.
  - Call `branchRepository.deleteById(branch.getId())`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `mvn -f backend/pom.xml test -Dtest=BranchApplicationServiceTest,HexagonalArchitectureTest`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add backend/src/main/java/com/gastrogit/versioning/application/service/BranchApplicationService.java backend/src/test/java/com/gastrogit/versioning/application/service/BranchApplicationServiceTest.java
git commit -m "feat(versioning): implement BranchApplicationService and unit tests"
```

---

### Task 4: Web Layer (`RecipeWebMapper`, `CommitController`, `BranchController`)

**Files:**
- Modify: `backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/RecipeWebMapper.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/CommitController.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/BranchController.java`
- Modify: `backend/src/test/java/com/gastrogit/versioning/infrastructure/in/web/RecipeWebMapperTest.java`
- Create: `backend/src/test/java/com/gastrogit/versioning/infrastructure/in/web/CommitControllerTest.java`
- Create: `backend/src/test/java/com/gastrogit/versioning/infrastructure/in/web/BranchControllerTest.java`

**Interfaces:**
- Consumes:
  - `CommitsApi`, `BranchesApi`
  - `CreateCommitPort`, `GetCommitPort`, `GetCommitHistoryPort`
  - `CreateBranchPort`, `ListBranchesPort`, `DeleteBranchPort`
- Produces:
  - `RecipeWebMapper`:
    - `WebRecipeSnapshot toSnapshotResponse(RecipeSnapshot snapshot)`
    - `WebCommitDetailResponse toCommitDetailResponse(Commit commit)`
    - `WebBranchResponse toBranchResponse(Branch branch)`
  - `CommitController` implementing `CommitsApi`
  - `BranchController` implementing `BranchesApi`

- [ ] **Step 1: Write mapper and controller tests**

1. In `RecipeWebMapperTest`:
   - Test `toSnapshotResponse`: maps ingredients, steps (with temperature), metadata (with difficulty).
   - Test `toCommitDetailResponse`: maps all fields including ISO offset datetime and snapshot.
   - Test `toBranchResponse`: maps ID, recipeId, name, headCommitId, createdAt.
2. Create `CommitControllerTest`:
   - Unit test using MockMvc standalone / manual controller setup or mock ports.
   - Verify `POST /commits` maps request body to `CreateCommitPort` and returns 201 with `WebCommitDetailResponse`.
   - Verify `POST /branches/{branchName}/commits` accepts branch from path.
   - Verify `GET /commits/{commitRef}` returns 200 with `WebCommitDetailResponse`.
   - Verify `GET /history` queries history port with query parameters and returns 200 `WebCommitHistoryResponse`.
3. Create `BranchControllerTest`:
   - Verify `POST /branches` invokes `CreateBranchPort` and returns 201 with `WebBranchResponse`.
   - Verify `GET /branches` returns 200 with list of `WebBranchResponse`.
   - Verify `DELETE /branches?name=exp/more-pepper` returns 204.

- [ ] **Step 2: Run test to verify it fails**

Run: `mvn -f backend/pom.xml test -Dtest=RecipeWebMapperTest,CommitControllerTest,BranchControllerTest`
Expected: FAIL

- [ ] **Step 3: Implement web mappers and controllers**

1. Update `RecipeWebMapper.java`:
   - Implement `toSnapshotResponse(RecipeSnapshot snapshot)` converting domain ingredients, steps, and metadata to OpenAPI `WebRecipeSnapshot`, `WebRecipeIngredient`, `WebCookingStep`, `WebCookingMetadata`.
   - Implement `toCommitDetailResponse(Commit commit)`.
   - Implement `toBranchResponse(Branch branch)`.
2. Implement `CommitController.java`:
   - `@RestController` implementing `CommitsApi`.
   - Helper methods to extract authenticated user id and optional user id from `SecurityContextHolder`.
   - Implement `createCommit`, `createCommitOnBranch`, `getCommit`, `getRecipeHistory`.
3. Implement `BranchController.java`:
   - `@RestController` implementing `BranchesApi`.
   - Helper methods to extract authenticated user id and optional user id from `SecurityContextHolder`.
   - Implement `createBranch`, `listBranches`, `deleteBranch`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `mvn -f backend/pom.xml test -Dtest=RecipeWebMapperTest,CommitControllerTest,BranchControllerTest,HexagonalArchitectureTest`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/ backend/src/test/java/com/gastrogit/versioning/infrastructure/in/web/
git commit -m "feat(versioning): implement CommitController, BranchController, and mapper extensions"
```

---

### Task 5: End-to-End Integration Test (`VersioningGitFlowIT`)

**Files:**
- Create: `backend/src/test/java/com/gastrogit/versioning/VersioningGitFlowIT.java`

- [ ] **Step 1: Write `VersioningGitFlowIT` with Testcontainers**

Follow the spec scenarios in `docs/tasks/phase-2/07-commits-branches-history-api.md`:
1. **Create Recipe + Iterate on `main`:**
   - Chef `"oscar"` creates `"Carbonara Clásica"` (`c1` on `main`).
   - Commits `c2` ("Increase guanciale to 150g") on `main` with `expectedHeadCommitId = c1.id` -> `201 Created`, `main` head is now `c2.id`.
2. **Optimistic Locking (`409 NON_FAST_FORWARD`):**
   - Attempting another commit on `main` passing stale `expectedHeadCommitId = c1.id` returns `409 Conflict` with `errorCode = "NON_FAST_FORWARD"`.
3. **Branching & Hierarchical Branch Names (`exp/more-pepper`):**
   - Creates branch `"exp/more-pepper"` from `c1.id` -> `201 Created`.
   - Commits `c3` on `"exp/more-pepper"` -> `201 Created`.
4. **Content-Addressed Commit Reuse Across Branches:**
   - Creates branch `"exp/guanciale-test"` from `c1.id` and commits the exact same snapshot as `c2` with message `"Testing 150g guanciale"`.
   - Server reuses `c2` (`commit.id == c2.id`, `commit.hash == c2.hash`) and advances `"exp/guanciale-test"` to `c2.id`.
5. **History & Lookup:**
   - `GET /api/v1/recipes/oscar/carbonara-clasica/commits/{c2.hash}` returns the full `c2` snapshot.
   - `GET /api/v1/recipes/oscar/carbonara-clasica/history?branch=main&firstParentOnly=true` returns `[c2, c1]` alongside the recipe's branch pointers.
6. **Branch Deletion Protection:**
   - `DELETE .../branches?name=main` returns `400 Bad Request` (`VALIDATION_ERROR`).
   - `DELETE .../branches?name=exp/guanciale-test` returns `204 No Content`.

- [ ] **Step 2: Run integration tests to verify**

Run: `mvn -f backend/pom.xml test -Dtest=VersioningGitFlowIT`
Expected: PASS

- [ ] **Step 3: Commit**

```bash
git add backend/src/test/java/com/gastrogit/versioning/VersioningGitFlowIT.java
git commit -m "test(versioning): add VersioningGitFlowIT end-to-end Git-for-cooking flow test"
```

---

### Task 6: Spotless, Architecture & Full Suite Verification

**Files:**
- Verification only

- [ ] **Step 1: Run Spotless apply and check**

Run: `mvn -f backend/pom.xml spotless:apply`
Run: `mvn -f backend/pom.xml spotless:check`
Expected: SUCCESS

- [ ] **Step 2: Run full build and test suite**

Run: `mvn -f backend/pom.xml verify`
Expected:
- All unit and architecture tests pass (`HexagonalArchitectureTest`, `CommitApplicationServiceTest`, `BranchApplicationServiceTest`, etc.).
- All integration tests pass (`VersioningGitFlowIT`, `RecipesApiIT`, etc.).
- Zero Error Prone compiler warnings.
- Build SUCCESS.

- [ ] **Step 3: Commit formatting or cleanup if needed**

```bash
git add backend/
git commit -m "chore(versioning): format code and finalize Task 07 verification"
```
