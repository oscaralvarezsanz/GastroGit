# Task 05 — Recipe (Repository) (`versioning` domain)

- **Phase:** Phase 1 — Pure Domain Core
- **Module:** `com.gastrogit.versioning.domain`
- **Decision Record:** [ADR-010](../../decisions/010-recipe-repository-domain-model.md), [ADR-004](../../decisions/004-domain-model-style-lombok.md)
- **Depends On:** [Task 04 — Recipe Snapshot & Metadata](04-recipe-snapshot-and-metadata.md)
- **Suggested Branch:** `feat/versioning-recipe`

---

## 1. Objective

Implement `RecipeVisibility`, `RecipeSlug`, and `Recipe` (representing the Git repository of a dish) in `com.gastrogit.versioning.domain`, together with ownership/visibility rules, state transition helpers, and unit tests.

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
│   └── InvalidRecipeException.java
└── model/
    ├── RecipeVisibility.java
    ├── RecipeSlug.java
    └── Recipe.java

backend/src/test/java/com/gastrogit/versioning/domain/model/
├── RecipeSlugTest.java
└── RecipeTest.java
```

---

## 4. Detailed Component Specifications

### 4.1 `InvalidRecipeException` (`com.gastrogit.versioning.domain.exception`)

- Extends `RuntimeException`.
- Constructor: `public InvalidRecipeException(String message)`.
- Thrown whenever any invariant of `RecipeSlug` or `Recipe` is violated.

---

### 4.2 `RecipeVisibility` (`com.gastrogit.versioning.domain.model`)

- `public enum RecipeVisibility`:
  - `PUBLIC`
  - `PRIVATE`

---

### 4.3 `RecipeSlug` (`com.gastrogit.versioning.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Field:**
  - `String value`
- **Constants:**
  - `public static final int MAX_LENGTH = 100;`
- **Slugification & Validation Rules (in `@Builder` constructor and static factories):**
  1. Input must not be `null` or blank; otherwise throw `InvalidRecipeException("Recipe slug must not be null or blank")`.
  2. Normalise input into a canonical URL-safe slug:
     - Replace special Latin letters: `ß` → `ss`, `æ`/`Æ` → `ae`, `œ`/`Œ` → `oe`, `ø`/`Ø` → `o`, `ł`/`Ł` → `l`.
     - Apply `Normalizer.normalize(input, Normalizer.Form.NFD)` and strip combining marks `(?U)\\p{M}+`.
     - Convert to lowercase (`Locale.ROOT`).
     - Replace any sequence of characters outside `[a-z0-9]+` with a single hyphen `"-"`, and strip leading/trailing hyphens.
  3. After normalisation:
     - If empty (`""`), throw `InvalidRecipeException("Recipe slug must contain at least one alphanumeric character")`.
     - If `length() > MAX_LENGTH` (100), throw `InvalidRecipeException("Recipe slug must not exceed 100 characters")`.
- **Static factory methods:**
  - `public static RecipeSlug of(String value)` → `new RecipeSlug(value)`
  - `public static RecipeSlug fromName(String name)` → `new RecipeSlug(name)`

---

### 4.4 `Recipe` (`com.gastrogit.versioning.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Fields:**
  - `UUID id`
  - `UUID ownerId`
  - `String name`
  - `RecipeSlug slug`
  - `String description` (nullable)
  - `RecipeVisibility visibility`
  - `UUID defaultBranchId` (nullable)
  - `UUID forkedFromRecipeId` (nullable)
  - `Instant createdAt`
- **Constants:**
  - `public static final int MAX_NAME_LENGTH = 120;`
  - `public static final int MAX_DESCRIPTION_LENGTH = 500;`
- **Constructor invariants (custom `@Builder` constructor):**
  1. `id` must not be `null`; otherwise throw `InvalidRecipeException("Recipe id must not be null")`.
  2. `ownerId` must not be `null`; otherwise throw `InvalidRecipeException("Recipe ownerId must not be null")`.
  3. `name` must not be `null` or blank; otherwise throw `InvalidRecipeException("Recipe name must not be null or blank")`.
  4. Trim and collapse internal whitespace: `String normName = name.trim().replaceAll("\\s+", " ");`
  5. If `normName.length() > MAX_NAME_LENGTH`, throw `InvalidRecipeException("Recipe name must not exceed 120 characters")`.
  6. Always verify `RecipeSlug.fromName(normName)` succeeds (ensuring `name` has at least one alphanumeric character and can produce a valid slug). If `slug == null`, assign `this.slug = RecipeSlug.fromName(normName)`; otherwise assign `this.slug = slug`.
  7. `description`:
     - If `description == null`, store `null`.
     - Otherwise trim and collapse internal whitespace (`description.trim().replaceAll("\\s+", " ")`).
     - If empty after trimming, store `null`.
     - If length `> MAX_DESCRIPTION_LENGTH` (500), throw `InvalidRecipeException("Recipe description must not exceed 500 characters")`.
  8. `visibility` must not be `null`; otherwise throw `InvalidRecipeException("Recipe visibility must not be null")`.
  9. `createdAt` must not be `null`; otherwise throw `InvalidRecipeException("Recipe createdAt must not be null")`.
  10. If `forkedFromRecipeId != null && forkedFromRecipeId.equals(id)`, throw `InvalidRecipeException("Recipe cannot be forked from itself")`.
- **Domain methods:**
  - `public boolean isPublic()` → returns `visibility == RecipeVisibility.PUBLIC`.
  - `public boolean isOwnedBy(UUID userId)` → returns `userId != null && ownerId.equals(userId)`.
  - `public boolean isVisibleTo(UUID requesterId)` → returns `isPublic() || isOwnedBy(requesterId)`.
  - `public boolean isFork()` → returns `forkedFromRecipeId != null`.
  - `public Recipe withVisibility(RecipeVisibility newVisibility)`:
    - If `newVisibility == null`, throw `InvalidRecipeException("Recipe visibility must not be null")`.
    - Returns `this.toBuilder().visibility(newVisibility).build()`.
  - `public Recipe withDefaultBranchId(UUID branchId)`:
    - If `branchId == null`, throw `InvalidRecipeException("Default branch id must not be null")`.
    - Returns `this.toBuilder().defaultBranchId(branchId).build()`.

---

## 5. Required Unit Test Scenarios

### `RecipeSlugTest`
1. Normalises `"Carbonara Clásica"` → `"carbonara-clasica"`, `"Boeuf Bourguignon (Grand-Mère)"` → `"boeuf-bourguignon-grand-mere"`.
2. Rejects `null`, blank, non-alphanumeric `"!!!"`, and slugs > 100 chars with `InvalidRecipeException`.

### `RecipeTest`
1. **Valid creation & slug auto-derivation:**
   - Creating a `Recipe` with `name = "  Carbonara   Clásica "` and `slug = null` normalises `name` to `"Carbonara Clásica"` and auto-populates `slug = RecipeSlug.of("carbonara-clasica")`.
   - `defaultBranchId` and `forkedFromRecipeId` can be `null` on creation; `isFork()` is `false`.
2. **Explicit slug & fork creation:**
   - Creating with an explicit `RecipeSlug.of("my-carbonara")` and `forkedFromRecipeId = originalId` sets `isFork() == true`.
3. **Visibility & ownership rules:**
   - `PUBLIC` recipe: `isPublic()` is `true`, `isVisibleTo(ownerId)` is `true`, `isVisibleTo(otherUserId)` is `true`, `isVisibleTo(null)` (anonymous viewer) is `true`.
   - `PRIVATE` recipe: `isPublic()` is `false`, `isVisibleTo(ownerId)` is `true`, `isVisibleTo(otherUserId)` is `false`, `isVisibleTo(null)` is `false`.
   - `isOwnedBy(null)` returns `false`.
4. **Immutable state transitions:**
   - `withVisibility(PRIVATE)` returns a new `Recipe` with `PRIVATE` visibility while leaving the original unchanged.
   - `withDefaultBranchId(branchId)` returns a new `Recipe` with `defaultBranchId` set.
   - Passing `null` to `withVisibility` or `withDefaultBranchId` throws `InvalidRecipeException`.
5. **Invalid inputs (must throw `InvalidRecipeException`):**
   - `id = null`, `ownerId = null`, `visibility = null`, or `createdAt = null`.
   - `name = null`, blank, `"---"`, or > 120 chars.
   - `description` > 500 chars (while blank description normalises to `null`).
   - `forkedFromRecipeId` equal to `id`.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply test
```

- [ ] All unit tests in `RecipeSlugTest` and `RecipeTest` pass.
- [ ] `HexagonalArchitectureTest` passes.
- [ ] Zero Error Prone warnings and Spotless check is clean.
