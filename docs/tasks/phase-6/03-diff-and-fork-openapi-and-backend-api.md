# Task 03 — OpenAPI Contract (`G3`), Diff & Fork Application Services & REST API Controllers

- **Phase:** Phase 6 — Semantic Diff & Forks
- **Module:** `api/openapi.yaml`, `com.gastrogit.versioning.{application,infrastructure.in.web}`, `com.gastrogit.discovery.infrastructure`
- **Decision Record:** [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md)
- **Depends On:** [Task 01](01-unit-normalisation-and-semantic-diff-domain.md), [Task 02](02-fork-domain-and-persistence-lineage.md)
- **Suggested Branch:** `feat/backend-diff-and-fork-api`

---

## 1. Objective

Expose the Phase 6 **Recipe Forks** and **Semantic Diff** capabilities through the OpenAPI 3 contract (`api/openapi.yaml`), application ports/services, and Spring MVC controllers ([ADR-021 §3](../../decisions/021-phase-6-semantic-diff-and-forks.md)):

1. **Fork a Public Recipe (`POST /api/v1/recipes/{ownerHandle}/{recipeSlug}/forks`):**
   - Authenticated endpoint that creates a new forked `Recipe` under the authenticated chef starting from a single root `Commit` copied from the source recipe's default branch head commit (or a specified `branch`).
   - Automatically resolves slug collisions (`<slug>-fork`, `<slug>-fork-2`, …) when no custom `name` is provided, or returns `409 RESOURCE_CONFLICT` if an explicit custom `name` collides.
2. **List Public Forks of a Recipe (`GET /api/v1/recipes/{ownerHandle}/{recipeSlug}/forks`):**
   - Cursor-paginated list of public adaptations (`RecipePageResponse`).
3. **Compare Any Two Commits (`GET /api/v1/recipes/{ownerHandle}/{recipeSlug}/diff?base=...&target=...`):**
   - Supports comparing any two commits or branches within `{ownerHandle}/{recipeSlug}` **or across forks/recipes** via the `<otherOwner>/<otherSlug>@<commitRef>` syntax (`commitRef` can be a 64-char commit hash, commit UUID, or branch name).
   - Enforces recipe visibility (`isVisibleTo(requesterId)`) on both the `base` and `target` recipes.
4. **Showcase Seed Enhancement (`CarbonaraShowcaseSeeder`):**
   - Seeds a public fork of `oscar/carbonara-clasica` (e.g. `marco/carbonara-clasica` with a branch/commit iteration) so developers and E2E tests have a ready-made fork + cross-fork diff scenario on startup.

---

## 2. Architectural Constraints

1. **Incoming Ports & Services (`HexagonalArchitectureTest`):**
   - Incoming ports (`ForkRecipePort`, `ListRecipeForksPort`, `CompareCommitsPort`) reside in `com.gastrogit.versioning.application.port.in`, are top-level interfaces, and end with `Port`.
   - Controllers in `com.gastrogit.versioning.infrastructure.in.web` call only incoming `*Port` interfaces, never `*ApplicationService` directly.
2. **Privacy & Visibility Rules:**
   - Attempting to fork or diff against a `PRIVATE` recipe owned by another user must throw `RecipeNotFoundException` (`404 RESOURCE_NOT_FOUND`) when the recipe should not be discoverable or `RecipeAccessDeniedException` (`403 ACCESS_DENIED`) consistent with `RecipeApplicationService.getByOwnerAndSlug`. Specifically, keep consistency with `RecipeApplicationService` (`if (!recipe.isVisibleTo(requesterId)) throw new RecipeAccessDeniedException(...)`).

---

## 3. Package & File Structure to Create / Modify

```text
api/
└── openapi.yaml                                                      (MODIFY)

backend/src/main/java/com/gastrogit/
├── versioning/
│   ├── application/
│   │   ├── port/
│   │   │   └── in/
│   │   │       ├── CompareCommitsPort.java                           (CREATE)
│   │   │       ├── CreateRecipePort.java                             (MODIFY — add forkCount to RecipeDetailView)
│   │   │       ├── ForkRecipePort.java                               (CREATE)
│   │   │       └── ListRecipeForksPort.java                          (CREATE)
│   │   └── service/
│   │       ├── DiffApplicationService.java                           (CREATE)
│   │       └── RecipeApplicationService.java                         (MODIFY)
│   └── infrastructure/
│       └── in/
│           └── web/
│               ├── CommitController.java                             (MODIFY)
│               ├── RecipeController.java                             (MODIFY)
│               └── RecipeWebMapper.java                              (MODIFY)
└── discovery/
    └── infrastructure/
        ├── config/
        │   └── CarbonaraShowcaseSeeder.java                          (MODIFY)
        └── in/
            └── web/
                └── ExploreWebMapper.java                             (MODIFY)

backend/src/test/java/com/gastrogit/
└── versioning/
    ├── ForkAndDiffApiIT.java                                         (CREATE)
    ├── application/
    │   └── service/
    │       ├── DiffApplicationServiceTest.java                       (CREATE)
    │       └── RecipeApplicationServiceTest.java                     (MODIFY)
    └── infrastructure/
        └── in/
            └── web/
                ├── CommitControllerTest.java                         (MODIFY)
                ├── RecipeControllerTest.java                         (MODIFY)
                └── RecipeWebMapperTest.java                          (MODIFY)
```

---

## 4. Detailed Specifications

### 4.1 OpenAPI Contract Additions (`api/openapi.yaml`)

1. **Extend `RecipeSummaryResponse` and `RecipeDetailResponse`:**
   - Add optional `forkAttribution` (`$ref: '#/components/schemas/ForkAttributionResponse'`) to both `RecipeSummaryResponse` and `RecipeDetailResponse`.
   - Add `forkCount` (`type: integer`, `format: int64`, `default: 0`) to `RecipeDetailResponse`.
   - Schema `ForkAttributionResponse`:
     - `forkedFromRecipeId` (`string`, `format: uuid`, `nullable: true`)
     - `forkedFromCommitId` (`string`, `format: uuid`, `nullable: true`)
     - `sourceOwnerHandle` (`string`)
     - `sourceRecipeSlug` (`string`)
     - `sourceRecipeName` (`string`)
     - `sourceCommitHash` (`string`, `minLength: 64`, `maxLength: 64`)

2. **Fork Endpoints under `Recipes` tag:**
   - **`POST /api/v1/recipes/{ownerHandle}/{recipeSlug}/forks`** (`operationId: forkRecipe`, security `bearerAuth`):
     - Optional request body (`required: false`) `ForkRecipeRequest`:
       - `name` (`string`, `minLength: 1`, `maxLength: 120`, nullable)
       - `branch` (`string`, `minLength: 1`, `maxLength: 50`, nullable — defaults to source recipe's default branch)
       - `description` (`string`, `maxLength: 500`, nullable)
       - `visibility` (`$ref: '#/components/schemas/RecipeVisibility'`, nullable — defaults to `PUBLIC`)
     - Responses: `201` (`RecipeDetailResponse`), `400` (`ProblemDetails`), `401` (`ProblemDetails`), `403` (`ProblemDetails`), `404` (`ProblemDetails`), `409` (`ProblemDetails`).
   - **`GET /api/v1/recipes/{ownerHandle}/{recipeSlug}/forks`** (`operationId: listRecipeForks`):
     - Query params: `cursor` (`string`, optional), `limit` (`integer`, `min: 1`, `max: 50`, `default: 20`).
     - Responses: `200` (`RecipePageResponse`), `403` (`ProblemDetails`), `404` (`ProblemDetails`).

3. **Diff Endpoint under `Commits` tag:**
   - **`GET /api/v1/recipes/{ownerHandle}/{recipeSlug}/diff`** (`operationId: compareCommits`):
     - Query params:
       - `base` (`string`, required): commit hash (`64` hex), commit UUID, branch name in `{ownerHandle}/{recipeSlug}`, or `<otherOwner>/<otherSlug>@<ref>` for cross-fork diffs.
       - `target` (`string`, required): commit hash (`64` hex), commit UUID, branch name in `{ownerHandle}/{recipeSlug}`, or `<otherOwner>/<otherSlug>@<ref>`.
     - Response `200` → `RecipeDiffResponse`:
       - `baseCommit` (`DiffCommitRefResponse`: `ownerHandle`, `recipeSlug`, `recipeId`, `commitId`, `commitHash`, `message`, `createdAt`)
       - `targetCommit` (`DiffCommitRefResponse`)
       - `hasChanges` (`boolean`)
       - `summary` (`DiffSummaryResponse`: `addedIngredients`, `removedIngredients`, `modifiedIngredients`, `addedSteps`, `removedSteps`, `modifiedSteps`, `reorderedSteps`, `metadataChanged`)
       - `ingredientDeltas` (`array` of `IngredientDeltaResponse`: `slug`, `changeType` [`ADDED|REMOVED|MODIFIED`], `baseIngredient` [`RecipeIngredient`], `targetIngredient` [`RecipeIngredient`], `quantityDelta` [`QuantityDeltaResponse`: `normalizedBaseAmount`, `normalizedTargetAmount`, `deltaAmount`, `comparisonUnit`, `percentageChange`, `semanticallyEqual`, `dimensionOrUnitIncompatible`], `nameChanged`, `preparationChanged`, `optionalChanged`, `anchorChanged`)
       - `stepDeltas` (`array` of `StepDeltaResponse`: `stepId`, `changeType` [`ADDED|REMOVED|MODIFIED|REORDERED`], `matchStrategy` [`STEP_ID|TEXT_SIMILARITY|UNMATCHED`], `matchConfidence`, `baseStep` [`CookingStep`], `targetStep` [`CookingStep`], `instructionChanged`, `reordered`, `durationChanged`, `durationDeltaSeconds`, `temperatureChanged`, `temperatureDelta` [`TemperatureDeltaResponse`: `baseTemperature`, `targetTemperature`, `deltaDegreesInTargetUnit`, `unitChanged`])
       - `metadataDelta` (`MetadataDeltaResponse`: `baseMetadata`, `targetMetadata`, `servingsDelta`, `prepTimeDeltaMinutes`, `cookTimeDeltaMinutes`, `difficultyChanged`, `notesChanged`, `hasChanges`)

---

### 4.2 Application Services (`RecipeApplicationService` & `DiffApplicationService`)

1. **`ForkRecipePort` & `ListRecipeForksPort` in `RecipeApplicationService`:**
   - `forkRecipe(ForkRecipeCommand command)`:
     - Resolves source recipe `(command.sourceOwnerHandle(), command.sourceRecipeSlug())` and verifies `sourceRecipe.isPublic()` (throws `RecipeAccessDeniedException` if private).
     - Rejects self-fork (`sourceRecipe.isOwnedBy(command.newOwnerId())`) with `InvalidRecipeException("Cannot fork your own recipe")`.
     - Resolves the source branch: if `command.branchName()` is provided and non-blank, looks up `branchRepository.findByRecipeIdAndName(sourceRecipe.getId(), BranchName.of(command.branchName()))`; otherwise loads `sourceRecipe.getDefaultBranchId()`.
     - Loads `sourceHeadCommit` from `sourceBranch.getHeadCommitId()`.
     - Resolves target name & slug:
       - If `command.customName()` is provided and non-blank: uses `customName` and `RecipeSlug.fromName(customName)`. If `recipeRepository.existsByOwnerIdAndSlug(newOwnerId, slug)` is true, throws `DuplicateRecipeException`.
       - If `command.customName()` is null or blank: starts with `sourceRecipe.getName()` and `sourceRecipe.getSlug()`. If `recipeRepository.existsByOwnerIdAndSlug(newOwnerId, slug)` is true, tries `sourceRecipe.getName() + " (Fork)"` (`<slug>-fork`), then `" (Fork 2)"` (`<slug>-fork-2`), etc.
     - Creates `Recipe` via `Recipe.createFork(...)` (with `defaultBranchId = null`), saves it.
     - Creates a single root `Commit` (`Commit.createRoot(...)`) in the new recipe with `sourceHeadCommit.getSnapshot()` and message:
       `"Forked from " + sourceOwnerHandle + "/" + sourceRecipe.getSlug().getValue() + " — Why: Adapted from commit " + sourceHeadCommit.getHash().getValue().substring(0, 7)`
       *(Note: `CommitHash.calculate(snapshot, null, null)` means this root commit's hash matches `sourceHeadCommit.getHash()` whenever `sourceHeadCommit` was itself a root commit, and `forkAttribution.getSourceCommitHash()` always records the exact `sourceHeadCommit.getHash()`!).*
     - Saves the root commit (`commitRepository.saveRoot(rootCommit)`), creates `BranchName.MAIN` (`branchRepository.save(mainBranch)`), and binds `defaultBranchId` on the forked recipe.
     - Returns `RecipeDetailView` (including `forkCount = 0`).
   - `listRecipeForks(String ownerHandle, String recipeSlug, UUID requesterId, String cursor, int limit)`:
     - Verifies the source recipe exists and `isVisibleTo(requesterId)`.
     - Queries `recipeRepository.findPublicForksBySourceRecipeId(sourceRecipe.getId(), cursorCreatedAt, cursorId, limit + 1)` and resolves each fork owner's handle via `getUserProfilePort.getById(fork.getOwnerId())`.

2. **`CompareCommitsPort` & `DiffApplicationService`:**
   - `compareCommits(CompareCommitsQuery query)`:
     - Parses `query.baseRef()` and `query.targetRef()`:
       - Reference syntax helper `parseCommitSpec(String defaultOwner, String defaultSlug, String spec)`:
         - If `spec` contains `'@'` (e.g. `"oscar/carbonara-clasica@main"` or `"oscar/carbonara-clasica@a3f8..."`), splits at `'@'` into `<owner>/<slug>` and `<commitOrBranchRef>`. Validates `<owner>/<slug>` has exactly one `'/'` (throws `InvalidCommitException` mapped to `400 VALIDATION_ERROR` if malformed).
         - Otherwise uses `(defaultOwner, defaultSlug, spec)`.
     - For both `baseSpec` and `targetSpec`:
       - Resolves `Recipe` and checks `recipe.isVisibleTo(query.requesterId())` (`RecipeNotFoundException` / `RecipeAccessDeniedException`).
       - Resolves `Commit` by 64-char hex `CommitHash`, commit `UUID`, or `BranchName` head (same resolution logic as `CommitApplicationService.getCommit`, plus if `<commitRef>` is a 64-char hash that matches the recipe's `forkAttribution.sourceCommitHash` and the user wants to compare a fork against its own initial root commit when the upstream was deleted, if `commitRef` is not found by hash in the fork because the source commit had a parent, also falls back to checking if the fork's root commit on `main` represents the fork base).
     - Calls `new SemanticRecipeDiffService().diff(baseCommit.getSnapshot(), targetCommit.getSnapshot())` and returns `CommitComparisonResult(baseRefView, targetRefView, recipeDiff)`.

---

## 5. Required Test Scenarios

### Unit Tests (`RecipeApplicationServiceTest`, `DiffApplicationServiceTest`, Controller & Mapper Tests)
1. `forkRecipe` creates a new recipe starting from the source default branch head commit with populated `ForkAttribution`.
2. `forkRecipe` with no custom name auto-suffixes `<slug>-fork` when the chef already owns `<slug>`.
3. `forkRecipe` rejects self-forking (`400 VALIDATION_ERROR`) and private recipes (`403 ACCESS_DENIED`).
4. `compareCommits` resolves both intra-recipe refs (`base=main&target=exp/more-pepper`) and cross-recipe refs (`base=oscar/carbonara-clasica@main&target=main`).
5. `compareCommits` rejects comparisons when either the base or target recipe is private and not owned by the requester.

### Integration Tests (`ForkAndDiffApiIT`)
1. **End-to-End Fork + Commit + Cross-Fork Diff + Upstream Deletion Survival:**
   - Chef `oscar` creates `oscar/carbonara-clasica` (`100 g` Guanciale) and adds a second commit on `main` (`150 g` Guanciale).
   - Chef `mario` forks `oscar/carbonara-clasica` (`POST /api/v1/recipes/oscar/carbonara-clasica/forks` → `201 Created`):
     - `mario/carbonara-clasica` has `forkAttribution.sourceOwnerHandle = "oscar"`, `sourceRecipeSlug = "carbonara-clasica"`, `sourceCommitHash = <oscar head hash>`.
     - `mario/carbonara-clasica`'s history has **1 root commit** (started from `oscar`'s head commit with `150 g` Guanciale).
     - `GET /api/v1/recipes/oscar/carbonara-clasica` shows `forkCount = 1`, and `GET /api/v1/recipes/oscar/carbonara-clasica/forks` lists `mario/carbonara-clasica`.
   - Chef `mario` commits an iteration on `mario/carbonara-clasica` changing Guanciale to `0.15 kg` (equivalent to `150 g`) and Pecorino to `80 g` (up from `50 g`, `+60%`):
     - `GET /api/v1/recipes/mario/carbonara-clasica/diff?base=oscar/carbonara-clasica@main&target=main` returns `200 OK`:
       - Guanciale is **not** in `ingredientDeltas` (`0.15 kg ≡ 150 g`).
       - Pecorino is `MODIFIED` with `deltaAmount = 30`, `comparisonUnit = "g"`, `percentageChange = 60`.
   - Chef `oscar` deletes `oscar/carbonara-clasica` (`DELETE /api/v1/recipes/oscar/carbonara-clasica` → `204`):
     - `GET /api/v1/recipes/mario/carbonara-clasica` still returns `200 OK` with `forkAttribution.sourceOwnerHandle = "oscar"`, `forkedFromRecipeId = null`, and all of `mario`'s commits and diffs within `mario/carbonara-clasica` still work!

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply verify
```

- [ ] OpenAPI generator produces `WebForkAttributionResponse`, `WebForkRecipeRequest`, `WebRecipeDiffResponse`, and updated `RecipesApi` / `CommitsApi` interfaces cleanly.
- [ ] `ForkAndDiffApiIT` and all unit/slice tests pass.
- [ ] `HexagonalArchitectureTest` passes.
