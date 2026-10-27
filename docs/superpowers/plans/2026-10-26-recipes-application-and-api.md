# Recipes Application & REST API Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the incoming application ports, use-case service (`RecipeApplicationService`), and REST controller (`RecipeController`) for atomic recipe creation, retrieval by owner/slug, cursor pagination, visibility mutation, and deletion, adhering strictly to Hexagonal Architecture.

**Architecture:** Ports & Adapters (Hexagonal Architecture) within a modular monolith. Application services orchestrate domain models (`Recipe`, `Commit`, `Branch`) and invoke outgoing persistence ports (`RecipeRepository`, `CommitRepository`, `BranchRepository`) and cross-module incoming port (`GetUserProfilePort`). The infrastructure layer exposes Spring MVC REST controller implementing generated OpenAPI `RecipesApi` and handles DTO mapping via MapStruct.

**Tech Stack:** Java 21, Spring Boot 4.1.1, Spring Security (OAuth2 Resource Server / JWT), MapStruct 1.6.3, OpenAPI Generator 7.12.0, ArchUnit 1.5.1, Testcontainers (PostgreSQL 17), JUnit 5, AssertJ, Mockito.

**Spec:** `docs/tasks/phase-2/06-recipes-application-and-api.md`

## Global Constraints

- **Hexagonal Architecture Layering:** `com.gastrogit.versioning.application` must only depend on `domain` packages and `com.gastrogit.identity.application.port.in.GetUserProfilePort`; it must NEVER depend on `infrastructure` or web/persistence frameworks.
- **Cross-module Boundary:** `versioning` may only communicate with `identity` via `GetUserProfilePort`, never on `identity.infrastructure` or `identity.application.service`.
- **Atomic Creation:** `POST /api/v1/recipes` must run within a `@Transactional` boundary creating `Recipe`, root `Commit`, and `BranchName.MAIN`, then updating `defaultBranchId`.
- **Visibility & Permissions:** Viewing `PRIVATE` recipe when not owner throws `RecipeAccessDeniedException` (HTTP 403 `ACCESS_DENIED`). Mutating visibility or deleting when not owner throws `RecipeAccessDeniedException` (HTTP 403 `ACCESS_DENIED`). Non-existent recipe or user throws `RecipeNotFoundException` (HTTP 404 `RESOURCE_NOT_FOUND`).
- **Cursor Pagination:** Opaque Base64URL cursor encodes `createdAt#id`. `limit` default is 20, max 100.
- **Quality Gates:** Zero Error Prone warnings, Spotless formatting check passes, `HexagonalArchitectureTest` passes.

## Review Focus

1. **Unauthenticated or other-user access to private recipe:** `GET /api/v1/recipes/{owner}/{slug}` must return HTTP 403 with `errorCode = "ACCESS_DENIED"` rather than 404 or 500 when the recipe is private.
2. **Duplicate recipe name/slug for same owner:** Creating a recipe whose derived slug already exists for the authenticated chef must throw `DuplicateRecipeException` and return HTTP 409 with `errorCode = "RESOURCE_CONFLICT"`.
3. **Cursor pagination boundary:** When querying page with `limit = 2` on 3 recipes, the first page must return exactly 2 items, `hasMore = true`, and a non-null `nextCursor`; fetching with that cursor must return the 3rd item with `hasMore = false` and `nextCursor = null`.
4. **Non-owner visibility update or deletion:** Attempting to `PATCH /visibility` or `DELETE` another chef's recipe must return HTTP 403 `ACCESS_DENIED` and leave the recipe unchanged.
5. **Listing recipes for another user:** `GET /api/v1/users/{ownerHandle}/recipes` must only return public recipes when called anonymously or by a different user, but returns all (public + private) recipes when requested by the owner themselves.

---

### Task 1: Domain & Application Ports & Pagination Cursor

**Files:**
- Create: `backend/src/main/java/com/gastrogit/versioning/domain/model/RecipeCursor.java`
- Modify: `backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/CursorCodec.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/application/port/in/CreateRecipePort.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/application/port/in/GetRecipePort.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/application/port/in/ListRecipesPort.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/application/port/in/UpdateRecipeVisibilityPort.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/application/port/in/DeleteRecipePort.java`
- Test: `backend/src/test/java/com/gastrogit/versioning/domain/model/RecipeCursorTest.java`

**Interfaces:**
- Produces:
  - `RecipeCursor(Instant createdAt, UUID id)` with `String encode()` and `static RecipeCursor decode(String cursor)`.
  - `CreateRecipePort` with `RecipeDetailView createRecipe(CreateRecipeCommand command)`
    - `record CreateRecipeCommand(UUID ownerId, String name, String description, RecipeVisibility visibility, String initialCommitMessage, RecipeSnapshot initialSnapshot)`
    - `record RecipeDetailView(Recipe recipe, String ownerHandle, Branch defaultBranch, Commit headCommit)`
  - `GetRecipePort` with `RecipeDetailView getByOwnerAndSlug(String ownerHandle, String recipeSlug, UUID requesterId)`
  - `ListRecipesPort` with:
    - `RecipePage listMyRecipes(UUID ownerId, String cursor, int limit)`
    - `RecipePage listUserRecipes(String ownerHandle, UUID requesterId, String cursor, int limit)`
    - `record RecipeSummaryView(Recipe recipe, String ownerHandle)`
    - `record RecipePage(List<RecipeSummaryView> items, String nextCursor, boolean hasMore)`
  - `UpdateRecipeVisibilityPort` with `RecipeDetailView updateVisibility(String ownerHandle, String recipeSlug, UUID requesterId, RecipeVisibility newVisibility)`
  - `DeleteRecipePort` with `void deleteRecipe(String ownerHandle, String recipeSlug, UUID requesterId)`

- [ ] **Step 1: Write the failing unit test for `RecipeCursor`**

Create `backend/src/test/java/com/gastrogit/versioning/domain/model/RecipeCursorTest.java`:
Verify round-trip encoding and decoding of `RecipeCursor`, handling of nulls/blanks, and invalid formats.

- [ ] **Step 2: Run test to verify it fails**

Run: `mvn -f backend/pom.xml test -Dtest=RecipeCursorTest`
Expected: FAIL (class `RecipeCursor` does not exist yet)

- [ ] **Step 3: Implement `RecipeCursor` and incoming ports**

1. Create `backend/src/main/java/com/gastrogit/versioning/domain/model/RecipeCursor.java`:
   `public record RecipeCursor(Instant createdAt, UUID id)` with `encode()` and `decode(String cursor)` using Base64URL without padding and delimiter `#`.
2. Update `backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/CursorCodec.java` to delegate recipe cursor encoding/decoding to `RecipeCursor`.
3. Create incoming ports in `com.gastrogit.versioning.application.port.in`:
   - `CreateRecipePort.java`
   - `GetRecipePort.java`
   - `ListRecipesPort.java`
   - `UpdateRecipeVisibilityPort.java`
   - `DeleteRecipePort.java`

- [ ] **Step 4: Run test to verify it passes**

Run: `mvn -f backend/pom.xml test -Dtest=RecipeCursorTest,CursorCodecTest`
Expected: PASS

- [ ] **Step 5: Verify Hexagonal Architecture rules**

Run: `mvn -f backend/pom.xml test -Dtest=HexagonalArchitectureTest`
Expected: PASS

- [ ] **Step 6: Commit**

```bash
git add backend/src/main/java/com/gastrogit/versioning/domain/model/RecipeCursor.java backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/CursorCodec.java backend/src/main/java/com/gastrogit/versioning/application/port/in/ backend/src/test/java/com/gastrogit/versioning/domain/model/RecipeCursorTest.java
git commit -m "feat(versioning): add domain RecipeCursor and incoming recipe ports"
```

---

### Task 2: Application Service & Unit Tests (`RecipeApplicationService`)

**Files:**
- Create: `backend/src/main/java/com/gastrogit/versioning/application/service/RecipeApplicationService.java`
- Create: `backend/src/test/java/com/gastrogit/versioning/application/service/RecipeApplicationServiceTest.java`

**Interfaces:**
- Consumes:
  - `RecipeRepository`, `BranchRepository`, `CommitRepository` from `com.gastrogit.versioning.application.port.out`
  - `GetUserProfilePort` from `com.gastrogit.identity.application.port.in`
  - `Recipe`, `Branch`, `Commit`, `RecipeSlug`, `RecipeVisibility`, `BranchName`, `RecipeCursor` from `com.gastrogit.versioning.domain.model`
- Implements:
  - `CreateRecipePort`, `GetRecipePort`, `ListRecipesPort`, `UpdateRecipeVisibilityPort`, `DeleteRecipePort`

- [ ] **Step 1: Write the failing unit test `RecipeApplicationServiceTest`**

Create `backend/src/test/java/com/gastrogit/versioning/application/service/RecipeApplicationServiceTest.java` testing:
1. `createRecipe`: saves Recipe, root Commit, main Branch, binds defaultBranchId, returns RecipeDetailView.
2. `createRecipe`: throws `DuplicateRecipeException` when slug already exists for same owner.
3. `getByOwnerAndSlug`: returns RecipeDetailView for public recipe when anonymous or any user.
4. `getByOwnerAndSlug`: returns RecipeDetailView for private recipe when requester is owner.
5. `getByOwnerAndSlug`: throws `RecipeAccessDeniedException` for private recipe when requester is not owner (anonymous or different user).
6. `getByOwnerAndSlug`: throws `RecipeNotFoundException` when user handle or recipe slug does not exist.
7. `updateVisibility`: updates visibility when owner; throws `RecipeAccessDeniedException` when not owner.
8. `deleteRecipe`: deletes recipe when owner; throws `RecipeAccessDeniedException` when not owner.
9. `listMyRecipes`: queries owner recipes and returns paginated `RecipePage` with `hasMore` and `nextCursor`.
10. `listUserRecipes`: queries all recipes if requester is owner, or only public recipes if requester is not owner.

- [ ] **Step 2: Run test to verify it fails**

Run: `mvn -f backend/pom.xml test -Dtest=RecipeApplicationServiceTest`
Expected: FAIL (class `RecipeApplicationService` does not exist yet)

- [ ] **Step 3: Implement `RecipeApplicationService`**

Create `backend/src/main/java/com/gastrogit/versioning/application/service/RecipeApplicationService.java`:
- Annotated with `@Service` and `@Transactional(readOnly = true)`.
- Use `@Transactional` on `createRecipe`, `updateVisibility`, and `deleteRecipe`.
- Implement all 5 ports adhering to the logic specified in Section 4.2 of the spec:
  - `createRecipe`: derives slug, checks duplicate via `recipeRepository.existsByOwnerIdAndSlug`, creates `Recipe`, creates root `Commit`, creates main `Branch`, saves `recipe.withDefaultBranchId(mainBranch.getId())`, looks up handle via `getUserProfilePort.getById`.
  - `getByOwnerAndSlug`: looks up owner via `getUserProfilePort.getByHandle` (catching `UserNotFoundException` and rethrowing `RecipeNotFoundException`), finds recipe by ownerId and slug, verifies `recipe.isVisibleTo(requesterId)`, loads default branch and head commit, returns `RecipeDetailView`.
  - `updateVisibility`: looks up owner, finds recipe, checks `recipe.isOwnedBy(requesterId)` (throws `RecipeAccessDeniedException` if false), saves `recipe.withVisibility(newVisibility)`, loads branch/headCommit, returns `RecipeDetailView`.
  - `deleteRecipe`: looks up owner, finds recipe, checks `recipe.isOwnedBy(requesterId)`, calls `recipeRepository.deleteById(recipe.getId())`.
  - `listMyRecipes`: decodes `cursor` via `RecipeCursor.decode`, queries `recipeRepository.findByOwnerId` with `limit + 1`, resolves handle, calculates `hasMore` and `nextCursor`, returns `RecipePage`.
  - `listUserRecipes`: looks up owner, decodes `cursor`, checks if `requesterId != null && requesterId.equals(owner.getId())`: if true calls `findByOwnerId`, else calls `findPublicByOwnerId` with `limit + 1`, calculates `hasMore` and `nextCursor`, returns `RecipePage`.

- [ ] **Step 4: Run test to verify it passes**

Run: `mvn -f backend/pom.xml test -Dtest=RecipeApplicationServiceTest`
Expected: PASS

- [ ] **Step 5: Verify Hexagonal Architecture rules**

Run: `mvn -f backend/pom.xml test -Dtest=HexagonalArchitectureTest`
Expected: PASS

- [ ] **Step 6: Commit**

```bash
git add backend/src/main/java/com/gastrogit/versioning/application/service/RecipeApplicationService.java backend/src/test/java/com/gastrogit/versioning/application/service/RecipeApplicationServiceTest.java
git commit -m "feat(versioning): implement RecipeApplicationService use cases with unit tests"
```

---

### Task 3: Infrastructure Web Layer (`RecipeWebMapper`, `RecipeController`, `VersioningUseCaseConfig`)

**Files:**
- Create: `backend/src/main/java/com/gastrogit/versioning/infrastructure/config/VersioningUseCaseConfig.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/RecipeWebMapper.java`
- Create: `backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/RecipeController.java`
- Test: `backend/src/test/java/com/gastrogit/versioning/infrastructure/in/web/RecipeWebMapperTest.java`

**Interfaces:**
- `RecipeWebMapper`:
  - `RecipeSnapshot toDomain(WebRecipeSnapshot web)`
  - `WebRecipeDetailResponse toRecipeDetailResponse(RecipeDetailView view)`
  - `WebRecipeSummaryResponse toRecipeSummaryResponse(RecipeSummaryView view)`
  - `WebRecipePageResponse toRecipePageResponse(RecipePage page)`
  - `RecipeVisibility toDomain(WebRecipeVisibility visibility)`
  - `WebRecipeVisibility toWeb(RecipeVisibility visibility)`
- `RecipeController` implements `RecipesApi`:
  - `POST /api/v1/recipes` (`createRecipe`)
  - `GET /api/v1/recipes` (`listMyRecipes`)
  - `GET /api/v1/users/{ownerHandle}/recipes` (`listUserRecipes`)
  - `GET /api/v1/recipes/{ownerHandle}/{recipeSlug}` (`getRecipe`)
  - `PATCH /api/v1/recipes/{ownerHandle}/{recipeSlug}/visibility` (`updateRecipeVisibility`)
  - `DELETE /api/v1/recipes/{ownerHandle}/{recipeSlug}` (`deleteRecipe`)

- [ ] **Step 1: Write the failing unit test for `RecipeWebMapper`**

Create `backend/src/test/java/com/gastrogit/versioning/infrastructure/in/web/RecipeWebMapperTest.java`:
Test mapping of `WebRecipeSnapshot` to domain `RecipeSnapshot` (ingredients, measured/unmeasured quantities, steps, temperature, metadata) and mapping `RecipeDetailView` to `WebRecipeDetailResponse`.

- [ ] **Step 2: Run test to verify it fails**

Run: `mvn -f backend/pom.xml test -Dtest=RecipeWebMapperTest`
Expected: FAIL (`RecipeWebMapper` does not exist yet)

- [ ] **Step 3: Implement `RecipeWebMapper`, `VersioningUseCaseConfig`, and `RecipeController`**

1. Create `backend/src/main/java/com/gastrogit/versioning/infrastructure/config/VersioningUseCaseConfig.java`:
   `@Configuration` class for versioning infrastructure.
2. Create `backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/RecipeWebMapper.java`:
   MapStruct mapper (or component) translating between OpenAPI `Web*` DTOs and versioning/kitchen domain models and views.
3. Create `backend/src/main/java/com/gastrogit/versioning/infrastructure/in/web/RecipeController.java`:
   `@RestController` implementing `RecipesApi`.
   - Injects `CreateRecipePort`, `GetRecipePort`, `ListRecipesPort`, `UpdateRecipeVisibilityPort`, `DeleteRecipePort`, and `RecipeWebMapper`.
   - Implements authentication extraction:
     - `extractRequiredUserId()` throws `AuthenticationFailedException` if not authenticated.
     - `extractOptionalUserId()` returns `Optional<UUID>` for endpoints that allow anonymous callers.
   - Maps responses and returns appropriate HTTP status codes (`201 CREATED`, `200 OK`, `204 NO_CONTENT`).

- [ ] **Step 4: Run test to verify it passes**

Run: `mvn -f backend/pom.xml test -Dtest=RecipeWebMapperTest`
Expected: PASS

- [ ] **Step 5: Verify Hexagonal Architecture rules**

Run: `mvn -f backend/pom.xml test -Dtest=HexagonalArchitectureTest`
Expected: PASS

- [ ] **Step 6: Commit**

```bash
git add backend/src/main/java/com/gastrogit/versioning/infrastructure/ backend/src/test/java/com/gastrogit/versioning/infrastructure/in/web/RecipeWebMapperTest.java
git commit -m "feat(versioning): implement RecipeWebMapper and RecipeController"
```

---

### Task 4: Integration Tests (`RecipesApiIT`) & Full Verification

**Files:**
- Create: `backend/src/test/java/com/gastrogit/versioning/RecipesApiIT.java`

- [ ] **Step 1: Write integration tests in `RecipesApiIT`**

Create `backend/src/test/java/com/gastrogit/versioning/RecipesApiIT.java`:
Using `@SpringBootTest`, `@AutoConfigureMockMvc`, `@Import(TestcontainersConfiguration.class)`.
Implement the 5 scenarios specified in Task 06:
1. `POST /api/v1/recipes`: Authenticated chef `"oscar"` creates `"Carbonara Clásica"` (`PUBLIC`) with base Carbonara snapshot -> returns `201 Created`, `slug = "carbonara-clasica"`, `defaultBranchName = "main"`, and 64-char `headCommit.commitHash`.
2. Duplicate slug (`409`): Creating `"Carbonara Clasica"` again for `"oscar"` returns `409 Conflict` (`errorCode = "RESOURCE_CONFLICT"`).
3. Get & Visibility (`GET /api/v1/recipes/oscar/carbonara-clasica` & `PATCH .../visibility`):
   - Anonymous `GET` returns `200 OK`.
   - Owner switches visibility to `PRIVATE` via `PATCH` -> anonymous `GET` and Mario's `GET` return `403 Forbidden` (`ACCESS_DENIED`), while Oscar's `GET` returns `200 OK`.
4. Cursor pagination (`GET /api/v1/recipes` & `GET /api/v1/users/oscar/recipes`):
   - Creating 3 recipes and requesting `?limit=2` returns 2 items, `hasMore = true`, and a `nextCursor` that fetches the 3rd item on the second page.
5. Delete (`DELETE /api/v1/recipes/oscar/carbonara-clasica`):
   - Non-owner receives `403 Forbidden`; owner receives `204 No Content` and recipe is removed (`GET` returns 404).

- [ ] **Step 2: Run integration tests to verify they pass**

Run: `mvn -f backend/pom.xml test-compile failsafe:integration-test -Dtest=none -Dit.test=RecipesApiIT`
Expected: PASS

- [ ] **Step 3: Run full verification checklist**

Run: `mvn -f backend/pom.xml spotless:apply verify`
Expected:
- `RecipeApplicationServiceTest` and `RecipesApiIT` pass.
- `HexagonalArchitectureTest` passes.
- Zero Error Prone warnings and Spotless check is clean.

- [ ] **Step 4: Commit**

```bash
git add backend/src/test/java/com/gastrogit/versioning/RecipesApiIT.java
git commit -m "test(versioning): add comprehensive RecipesApiIT integration test suite"
```
