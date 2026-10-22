# Task 06 — Recipes Application & REST API (Atomic Create, Visibility, Delete)

- **Phase:** Phase 2 — Persistence, REST API & Security
- **Module:** `com.gastrogit.versioning.application`, `com.gastrogit.versioning.infrastructure.in`
- **Decision Record:** [ADR-010](../../decisions/010-recipe-repository-domain-model.md), [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md)
- **Depends On:** [Task 03](03-openapi-contract-and-error-handling.md), [Task 04](04-identity-persistence-security-and-api.md), [Task 05](05-versioning-persistence-adapters.md)
- **Suggested Branch:** `feat/versioning-recipes-api`

---

## 1. Objective

Implement the application ports, use-case service (`RecipeApplicationService`), and REST controller (`RecipeController`) for creating a recipe atomically (with its initial root `Commit` and `main` `Branch`), getting a recipe by `ownerHandle/recipeSlug`, listing a chef's own or public recipes with cursor pagination, updating recipe visibility (`PUBLIC` ↔ `PRIVATE`), and deleting a recipe (owner only).

---

## 2. Architectural Constraints

1. **Cross-module communication via Application Ports ([ADR-001](../../decisions/001-hexagonal-modular-monolith.md)):**
   - `versioning.application.service` may depend on `com.gastrogit.identity.application.port.in.GetUserProfilePort` to resolve `ownerHandle` ↔ `ownerId`, never on `identity.infrastructure` or `identity.application.service`.
2. **Atomic Creation ([ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md)):**
   - `POST /api/v1/recipes` executes in a `@Transactional` boundary creating `Recipe`, root `Commit`, and `BranchName.MAIN`, then binding `recipe.withDefaultBranchId(mainBranch.getId())`.
3. **Visibility & Ownership Enforcement ([ADR-010](../../decisions/010-recipe-repository-domain-model.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md)):**
   - Viewing a `PRIVATE` recipe when `!recipe.isVisibleTo(requesterId)` throws `RecipeAccessDeniedException` (`HTTP 403 ACCESS_DENIED`) or `RecipeNotFoundException` (`HTTP 404` when unauthenticated/hidden; use `403 ACCESS_DENIED` consistently per ADR-016).
   - Mutating visibility or deleting a recipe when `!recipe.isOwnedBy(requesterId)` throws `RecipeAccessDeniedException` (`HTTP 403 ACCESS_DENIED`).

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/versioning/
├── domain/exception/
│   ├── DuplicateRecipeException.java
│   ├── RecipeAccessDeniedException.java
│   └── RecipeNotFoundException.java
├── application/
│   ├── port/in/
│   │   ├── CreateRecipePort.java
│   │   ├── DeleteRecipePort.java
│   │   ├── GetRecipePort.java
│   │   ├── ListRecipesPort.java
│   │   └── UpdateRecipeVisibilityPort.java
│   └── service/
│       └── RecipeApplicationService.java
└── infrastructure/
    ├── config/
    │   └── VersioningUseCaseConfig.java
    └── in/web/
        ├── CursorCodec.java
        ├── RecipeController.java
        └── RecipeWebMapper.java

backend/src/test/java/com/gastrogit/versioning/
├── application/service/
│   └── RecipeApplicationServiceTest.java
└── RecipesApiIT.java
```

---

## 4. Detailed Component Specifications

### 4.1 Incoming Ports (`com.gastrogit.versioning.application.port.in`)

1. **`CreateRecipePort`:**
   - `RecipeDetailView createRecipe(CreateRecipeCommand command);`
   - `record CreateRecipeCommand(UUID ownerId, String name, String description, RecipeVisibility visibility, String initialCommitMessage, RecipeSnapshot initialSnapshot) {}`
   - `record RecipeDetailView(Recipe recipe, String ownerHandle, Branch defaultBranch, Commit headCommit) {}`
2. **`GetRecipePort`:**
   - `RecipeDetailView getByOwnerAndSlug(String ownerHandle, String recipeSlug, UUID requesterId);`
3. **`ListRecipesPort`:**
   - `RecipePage listMyRecipes(UUID ownerId, String cursor, int limit);`
   - `RecipePage listUserRecipes(String ownerHandle, UUID requesterId, String cursor, int limit);`
   - `record RecipeSummaryView(Recipe recipe, String ownerHandle) {}`
   - `record RecipePage(List<RecipeSummaryView> items, String nextCursor, boolean hasMore) {}`
4. **`UpdateRecipeVisibilityPort`:**
   - `RecipeDetailView updateVisibility(String ownerHandle, String recipeSlug, UUID requesterId, RecipeVisibility newVisibility);`
5. **`DeleteRecipePort`:**
   - `void deleteRecipe(String ownerHandle, String recipeSlug, UUID requesterId);`

---

### 4.2 `RecipeApplicationService` (`versioning.application.service`)

- **`createRecipe`:**
  1. Derives `RecipeSlug` via `Recipe` constructor.
  2. Checks `recipeRepository.existsByOwnerIdAndSlug(ownerId, recipe.getSlug())`; if `true`, throws `DuplicateRecipeException`.
  3. Persists initial `Recipe` (`defaultBranchId = null`).
  4. Builds root `Commit` via `Commit.createRoot(UUID.randomUUID(), recipe.getId(), ownerId, resolvedMessage, command.initialSnapshot(), now)` and saves via `commitRepository.saveRoot(rootCommit)`.
  5. Builds `Branch` via `Branch.create(UUID.randomUUID(), recipe.getId(), BranchName.MAIN, rootCommit, now)` and saves via `branchRepository.save(mainBranch)`.
  6. Updates `Recipe` via `recipeRepository.save(recipe.withDefaultBranchId(mainBranch.getId()))`.
  7. Returns `RecipeDetailView`.
- **`getByOwnerAndSlug`:**
  1. Resolves owner `User` via `getUserProfilePort.getByHandle(ownerHandle)` (throws `RecipeNotFoundException` if user or recipe is not found).
  2. Verifies `recipe.isVisibleTo(requesterId)`; if `false`, throws `RecipeAccessDeniedException`.
  3. Loads `defaultBranch` and its `headCommit` and returns `RecipeDetailView`.

---

## 5. Required Test Scenarios

### `RecipeApplicationServiceTest` (Unit Test)
1. `createRecipe` saves `Recipe`, root `Commit`, `main` `Branch`, and binds `defaultBranchId`.
2. `createRecipe` throws `DuplicateRecipeException` when slug already exists for the same owner.
3. `getByOwnerAndSlug` allows anyone to read a `PUBLIC` recipe, allows the owner to read their `PRIVATE` recipe, and throws `RecipeAccessDeniedException` when another user or anonymous caller requests a `PRIVATE` recipe.
4. `updateVisibility` and `deleteRecipe` reject non-owners with `RecipeAccessDeniedException`.

### `RecipesApiIT` (Testcontainers Integration Test)
1. **`POST /api/v1/recipes`:** Authenticated chef `"oscar"` creates `"Carbonara Clásica"` (`PUBLIC`) with base Carbonara snapshot → returns `201 Created`, `slug = "carbonara-clasica"`, `defaultBranch.name = "main"`, and 64-char `headCommit.hash`.
2. **Duplicate slug (`409`):** Creating `"Carbonara Clasica"` again for `"oscar"` returns `409 Conflict` (`errorCode = "RESOURCE_CONFLICT"`).
3. **Get & Visibility (`GET /api/v1/recipes/oscar/carbonara-clasica` & `PATCH .../visibility`):**
   - Anonymous `GET` returns `200 OK`.
   - Owner switches visibility to `PRIVATE` via `PATCH` → anonymous `GET` and another user's `GET` return `403 Forbidden` (`ACCESS_DENIED`), while Oscar's `GET` returns `200 OK`.
4. **Cursor pagination (`GET /api/v1/recipes` & `GET /api/v1/users/oscar/recipes`):**
   - Creating 3 recipes and requesting `?limit=2` returns 2 items, `hasMore = true`, and a `nextCursor` that fetches the 3rd item on the second page.
5. **Delete (`DELETE /api/v1/recipes/oscar/carbonara-clasica`):**
   - Non-owner receives `403 Forbidden`; owner receives `204 No Content` and recipe + commits + branches are removed.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply verify
```

- [ ] `RecipeApplicationServiceTest` and `RecipesApiIT` pass.
- [ ] `HexagonalArchitectureTest` passes.
- [ ] Zero Error Prone warnings and Spotless check is clean.
