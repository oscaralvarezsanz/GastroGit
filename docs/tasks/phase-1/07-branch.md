# Task 07 — Branch (`versioning` domain)

- **Phase:** Phase 1 — Pure Domain Core
- **Module:** `com.gastrogit.versioning.domain`
- **Decision Record:** [ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md), [ADR-004](../../decisions/004-domain-model-style-lombok.md)
- **Depends On:** [Task 05 — Recipe (Repository)](05-recipe-repository.md), [Task 06 — Commit](06-commit.md)
- **Suggested Branch:** `feat/versioning-branch`

---

## 1. Objective

Implement `BranchName`, `Branch`, `InvalidBranchException`, and `NonFastForwardException` in `com.gastrogit.versioning.domain`, covering hierarchical branch naming rules (`main`, `exp/more-pepper`), single-step fast-forward head advancement with optimistic locking, default-branch deletion protection, and unit tests.

---

## 2. Architectural Constraints

1. **Pure Java + Lombok only:** Only `java..`, `lombok..`, and `com.gastrogit..domain..` imports are permitted (`HexagonalArchitectureTest`).
2. **Domain model style ([ADR-004](../../decisions/004-domain-model-style-lombok.md)):** Use Lombok `@Value` and `@Builder(toBuilder = true)` with explicit constructor validation.
3. **Formatting & static analysis:** Must pass `Spotless` (`palantir-java-format`) and `Error Prone`.

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/versioning/domain/
├── exception/
│   ├── InvalidBranchException.java
│   └── NonFastForwardException.java
└── model/
    ├── BranchName.java
    └── Branch.java

backend/src/test/java/com/gastrogit/versioning/domain/model/
├── BranchNameTest.java
└── BranchTest.java
```

---

## 4. Detailed Component Specifications

### 4.1 `InvalidBranchException` & `NonFastForwardException` (`com.gastrogit.versioning.domain.exception`)

- **`InvalidBranchException`:**
  - Extends `RuntimeException`.
  - Constructor: `public InvalidBranchException(String message)`.
- **`NonFastForwardException`:**
  - Extends `RuntimeException`.
  - Constructor: `public NonFastForwardException(String message)`.
  - Thrown when a branch update fails the expected head check (concurrent modification) or when the target commit is not a valid fast-forward progression from the current head.

---

### 4.2 `BranchName` (`com.gastrogit.versioning.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Field:**
  - `String value`
- **Constants:**
  - `public static final int MAX_LENGTH = 50;`
  - Regex pattern: `^[a-z0-9]+(-[a-z0-9]+)*(/[a-z0-9]+(-[a-z0-9]+)*)*$`
  - `public static final BranchName MAIN = BranchName.of("main");`
- **Constructor invariants (custom `@Builder` constructor):**
  1. `value` must not be `null` or blank; otherwise throw `InvalidBranchException("Branch name must not be null or blank")`.
  2. Trim and lowercase (`Locale.ROOT`): `String normalized = value.trim().toLowerCase(Locale.ROOT);`
  3. If `normalized.length() > MAX_LENGTH` (50), throw `InvalidBranchException("Branch name must not exceed 50 characters")`.
  4. If `"head".equals(normalized)`, throw `InvalidBranchException("Branch name 'head' is reserved")`.
  5. Validate `normalized` matches `^[a-z0-9]+(-[a-z0-9]+)*(/[a-z0-9]+(-[a-z0-9]+)*)*$`; otherwise throw `InvalidBranchException("Invalid branch name format: " + value)`.
  6. Assign `this.value = normalized`.
- **Static factory:**
  - `public static BranchName of(String value)` → `new BranchName(value)`

---

### 4.3 `Branch` (`com.gastrogit.versioning.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Fields:**
  - `UUID id`
  - `UUID recipeId`
  - `BranchName name`
  - `UUID headCommitId`
  - `Instant createdAt`
- **Constructor invariants (custom `@Builder` constructor):**
  1. `id` must not be `null`; otherwise throw `InvalidBranchException("Branch id must not be null")`.
  2. `recipeId` must not be `null`; otherwise throw `InvalidBranchException("Branch recipeId must not be null")`.
  3. `name` must not be `null`; otherwise throw `InvalidBranchException("Branch name must not be null")`.
  4. `headCommitId` must not be `null`; otherwise throw `InvalidBranchException("Branch headCommitId must not be null")`.
  5. `createdAt` must not be `null`; otherwise throw `InvalidBranchException("Branch createdAt must not be null")`.
- **Static factory:**
  - `public static Branch create(UUID id, UUID recipeId, BranchName name, Commit startCommit, Instant createdAt)`:
    - If `startCommit == null`, throw `InvalidBranchException("Start commit must not be null")`.
    - If `!startCommit.getRecipeId().equals(recipeId)`, throw `InvalidBranchException("Start commit belongs to a different recipe")`.
    - Returns `Branch.builder().id(id).recipeId(recipeId).name(name).headCommitId(startCommit.getId()).createdAt(createdAt).build()`.
- **Domain methods:**
  1. `public Branch advanceHead(UUID expectedHeadCommitId, Commit newHeadCommit)`:
     - If `expectedHeadCommitId == null`, throw `InvalidBranchException("Expected head commit id must not be null")`.
     - If `newHeadCommit == null`, throw `InvalidBranchException("New head commit must not be null")`.
     - If `!newHeadCommit.getRecipeId().equals(this.recipeId)`, throw `InvalidBranchException("New head commit belongs to a different recipe")`.
     - If `!this.headCommitId.equals(expectedHeadCommitId)`, throw `NonFastForwardException("Branch head has moved: expected " + expectedHeadCommitId + " but current head is " + this.headCommitId)`.
     - If `!this.headCommitId.equals(newHeadCommit.getParentId())`, throw `NonFastForwardException("Commit " + newHeadCommit.getId() + " is not a direct fast-forward child of current head " + this.headCommitId)`.
     - Returns `this.toBuilder().headCommitId(newHeadCommit.getId()).build()`.
  2. `public void ensureCanBeDeleted(Recipe recipe)`:
     - If `recipe == null`, throw `InvalidBranchException("Recipe must not be null")`.
     - If `!recipe.getId().equals(this.recipeId)`, throw `InvalidBranchException("Branch does not belong to the given recipe")`.
     - If `this.id.equals(recipe.getDefaultBranchId())`, throw `InvalidBranchException("Cannot delete the default branch of a recipe")`.

---

## 5. Required Unit Test Scenarios

### `BranchNameTest`
1. Accepts `"main"`, `"exp/more-pepper"`, `"exp/lactose-free"`, `"feature/v2/crispy-guanciale"`.
2. Normalises surrounding whitespace and uppercase (`"  EXP/More-Pepper "` → `"exp/more-pepper"`).
3. `BranchName.MAIN` equals `BranchName.of("main")`.
4. Rejects `null`, blank, `"head"` / `"HEAD"`, leading/trailing `/` or `-` (`"/main"`, `"main/"`, `"-main"`, `"main-"`), consecutive `//` or `--` (`"exp//pepper"`, `"exp--pepper"`), segment starting/ending with `-` (`"exp/-pepper"`, `"exp/pepper-"`), special characters (`"exp_pepper"`, `"exp pepper"`), and names > 50 chars with `InvalidBranchException`.

### `BranchTest`
1. **Branch creation from commit:**
   - Creating `main` on `c1` sets `headCommitId = c1.getId()`.
   - Creating `exp/more-pepper` from `c1` succeeds; creating from a commit belonging to another `recipeId` throws `InvalidBranchException`.
2. **Fast-forward head advancement (`advanceHead`):**
   - Advancing `main` from `c1` to child `c2` (where `c2.parentId == c1.id` and `expectedHeadCommitId == c1.id`) returns a new `Branch` with `headCommitId == c2.id`.
3. **`NonFastForwardException` cases:**
   - Stale `expectedHeadCommitId` (`main` is at `c2`, caller passes `expectedHeadCommitId = c1.id`).
   - Target commit's `parentId` is not the current `headCommitId` (`main` is at `c1`, caller passes `expectedHeadCommitId = c1.id` and `c3` whose parent is `c2`, or root commit `c1`).
4. **Default branch deletion guard (`ensureCanBeDeleted`):**
   - Succeeds for non-default branch `exp/more-pepper`.
   - Throws `InvalidBranchException` when called on the branch whose `id` equals `recipe.getDefaultBranchId()`.
   - Throws `InvalidBranchException` when `recipe` is `null` or has a different `recipeId`.
5. **Missing required fields:**
   - `id`, `recipeId`, `name`, `headCommitId`, or `createdAt` being `null` throws `InvalidBranchException`.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply test
```

- [ ] All unit tests in `BranchNameTest` and `BranchTest` pass.
- [ ] `HexagonalArchitectureTest` passes.
- [ ] Zero Error Prone warnings and Spotless check is clean.
