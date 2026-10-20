# Task 04 — Recipe Snapshot & Metadata (`kitchen` domain)

- **Phase:** Phase 1 — Pure Domain Core
- **Module:** `com.gastrogit.kitchen.domain`
- **Decision Record:** [ADR-009](../../decisions/009-recipe-snapshot-and-metadata.md), [ADR-004](../../decisions/004-domain-model-style-lombok.md)
- **Depends On:** [Task 01](01-quantities-and-units.md), [Task 02](02-ingredients.md), [Task 03](03-cooking-steps.md)
- **Suggested Branch:** `feat/kitchen-recipe-snapshot`

---

## 1. Objective

Implement `Difficulty`, `CookingMetadata`, and `RecipeSnapshot` in `com.gastrogit.kitchen.domain`, enforcing aggregate-level invariants across ingredients and steps, and providing deterministic canonical serialisation (`toCanonicalString()`) and SHA-256 content hashing (`calculateHash()`).

---

## 2. Architectural Constraints

1. **Pure Java + Lombok only:** Only `java..` (including `java.security.MessageDigest`, `java.nio.charset.StandardCharsets`, `java.util.HexFormat`), `lombok..`, and `com.gastrogit..domain..` imports are permitted (`HexagonalArchitectureTest`).
2. **Domain model style ([ADR-004](../../decisions/004-domain-model-style-lombok.md)):** Use Lombok `@Value` and `@Builder(toBuilder = true)` with explicit constructor validation and defensive immutable copies (`List.copyOf`).
3. **Formatting & static analysis:** Must pass `Spotless` (`palantir-java-format`) and `Error Prone`.

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/kitchen/domain/
├── exception/
│   └── InvalidRecipeSnapshotException.java
└── model/
    ├── Difficulty.java
    ├── CookingMetadata.java
    └── RecipeSnapshot.java

backend/src/test/java/com/gastrogit/kitchen/domain/model/
├── CookingMetadataTest.java
└── RecipeSnapshotTest.java
```

---

## 4. Detailed Component Specifications

### 4.1 `InvalidRecipeSnapshotException` (`com.gastrogit.kitchen.domain.exception`)

- Extends `RuntimeException`.
- Constructor: `public InvalidRecipeSnapshotException(String message)` and `public InvalidRecipeSnapshotException(String message, Throwable cause)`.
- Thrown whenever any invariant of `CookingMetadata` or `RecipeSnapshot` is violated.

---

### 4.2 `Difficulty` (`com.gastrogit.kitchen.domain.model`)

- `public enum Difficulty`:
  - `EASY`
  - `MEDIUM`
  - `HARD`

---

### 4.3 `CookingMetadata` (`com.gastrogit.kitchen.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Fields:**
  - `int servings`
  - `int prepTimeMinutes`
  - `int cookTimeMinutes`
  - `Difficulty difficulty`
  - `String notes` (nullable)
- **Constants:**
  - `public static final int MIN_SERVINGS = 1;`
  - `public static final int MAX_SERVINGS = 100;`
  - `public static final int MAX_TIME_MINUTES = 10_080;` (7 days)
  - `public static final int MAX_NOTES_LENGTH = 1000;`
- **Constructor invariants (custom `@Builder` constructor):**
  1. `servings` must be between `1` and `100` inclusive; otherwise throw `InvalidRecipeSnapshotException("Servings must be between 1 and 100, got: " + servings)`.
  2. `prepTimeMinutes` must be between `0` and `10_080` inclusive; otherwise throw `InvalidRecipeSnapshotException`.
  3. `cookTimeMinutes` must be between `0` and `10_080` inclusive; otherwise throw `InvalidRecipeSnapshotException`.
  4. `prepTimeMinutes + cookTimeMinutes` must be `> 0`; otherwise throw `InvalidRecipeSnapshotException("Total time (prep + cook) must be greater than 0 minutes")`.
  5. `difficulty` must not be `null`; otherwise throw `InvalidRecipeSnapshotException("Difficulty must not be null")`.
  6. `notes`:
     - If `notes == null`, store `null`.
     - Otherwise trim and collapse internal whitespace (`notes.trim().replaceAll("\\s+", " ")`).
     - If empty after trimming, store `null`.
     - If it contains `"|"`, throw `InvalidRecipeSnapshotException("Metadata notes must not contain '|'")`.
     - If length `> MAX_NOTES_LENGTH` (1000), throw `InvalidRecipeSnapshotException("Metadata notes must not exceed 1000 characters")`.
- **Methods:**
  - `public int getTotalTimeMinutes()` → returns `prepTimeMinutes + cookTimeMinutes`.
  - `public String toCanonicalString()` → returns:
    ```java
    servings
            + "|"
            + prepTimeMinutes
            + "|"
            + cookTimeMinutes
            + "|"
            + difficulty.name()
            + "|"
            + (notes != null ? notes : "")
    ```

---

### 4.4 `RecipeSnapshot` (`com.gastrogit.kitchen.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Fields:**
  - `List<RecipeIngredient> ingredients`
  - `List<CookingStep> steps`
  - `CookingMetadata metadata`
- **Constructor invariants (custom `@Builder` constructor):**
  1. **`metadata`:** must not be `null`; otherwise throw `InvalidRecipeSnapshotException("Metadata must not be null")`.
  2. **`ingredients` validation:**
     - Must not be `null` or empty; otherwise throw `InvalidRecipeSnapshotException("Recipe snapshot must contain at least one ingredient")`.
     - Must not contain `null` elements; otherwise throw `InvalidRecipeSnapshotException("Recipe snapshot ingredients must not contain null elements")`.
     - **Unique `IngredientSlug` check:** Track seen `IngredientSlug`s in a `Set<IngredientSlug>`. If a duplicate `slug` is found, throw `InvalidRecipeSnapshotException("Duplicate ingredient slug in snapshot: " + ingredient.getSlug().getValue())`.
     - **Single anchor check:** Count ingredients with `ingredient.isAnchor() == true`. If count `> 1`, throw `InvalidRecipeSnapshotException("Recipe snapshot may have at most one anchor ingredient")`.
     - Store defensive unmodifiable copy: `this.ingredients = List.copyOf(ingredients);` (preserving the chef's authored list order).
  3. **`steps` validation:**
     - Must not be `null` or empty; otherwise throw `InvalidRecipeSnapshotException("Recipe snapshot must contain at least one cooking step")`.
     - Must not contain `null` elements; otherwise throw `InvalidRecipeSnapshotException("Recipe snapshot steps must not contain null elements")`.
     - **Unique `StepId` & contiguous 1-based `stepNumber` (`1..N`) check:**
       - Track seen `StepId`s in a `Set<StepId>`. If a duplicate `StepId` is found, throw `InvalidRecipeSnapshotException("Duplicate step id in snapshot: " + step.getId().getValue())`.
       - For index `i` from `0` to `steps.size() - 1`, verify `steps.get(i).getStepNumber() == i + 1`. If not, throw `InvalidRecipeSnapshotException("Cooking steps must be numbered contiguously starting at 1, expected " + (i + 1) + " but got " + steps.get(i).getStepNumber())`.
     - Store defensive unmodifiable copy: `this.steps = List.copyOf(steps);`.
- **Methods:**
  - `public Optional<RecipeIngredient> findAnchorIngredient()`:
    - Returns the single ingredient where `isAnchor()` is `true`, or `Optional.empty()`.
  - `public Optional<RecipeIngredient> findIngredient(IngredientSlug slug)`:
    - Returns the matching ingredient by slug, or `Optional.empty()` (throws `InvalidRecipeSnapshotException` or returns `Optional.empty()` if `slug == null`; prefer `Objects.requireNonNull` or returning `Optional.empty()`).
  - `public String toCanonicalString()`:
    - Builds a deterministic string with `\n` line separators:
      ```java
      StringBuilder sb = new StringBuilder("v1\n");
      sb.append("META|").append(metadata.toCanonicalString()).append('\n');
      ingredients.stream()
              .sorted(Comparator.comparing(i -> i.getSlug().getValue()))
              .forEach(i -> sb.append("ING|").append(i.toCanonicalString()).append('\n'));
      steps.forEach(s -> sb.append("STEP|").append(s.toCanonicalString()));
      // Separate STEP lines with '\n' without a trailing newline (or consistent '\n' on every line; pick one and keep it exact)
      ```
      Specifically, use this exact canonical assembly (no trailing newline after the last step):
      ```java
      StringBuilder sb = new StringBuilder("v1\n");
      sb.append("META|").append(metadata.toCanonicalString());
      ingredients.stream()
              .sorted(Comparator.comparing(i -> i.getSlug().getValue()))
              .forEach(i -> sb.append("\nING|").append(i.toCanonicalString()));
      for (CookingStep step : steps) {
          sb.append("\nSTEP|").append(step.toCanonicalString());
      }
      return sb.toString();
      ```
  - `public String calculateHash()`:
    - Computes SHA-256 of `toCanonicalString().getBytes(StandardCharsets.UTF_8)` using `MessageDigest.getInstance("SHA-256")` and returns `HexFormat.of().formatHex(digest)` (64 lowercase hex characters).

---

## 5. Required Unit Test Scenarios

### `CookingMetadataTest`
1. Valid metadata creation, `getTotalTimeMinutes()`, whitespace normalisation on `notes`, and `toCanonicalString()`.
2. Blank `notes` (`""`, `"   "`) normalises to `null`.
3. Invalid inputs throw `InvalidRecipeSnapshotException`:
   - `servings = 0`, `-1`, `101`.
   - `prepTimeMinutes = -1` or `10_081`.
   - `cookTimeMinutes = -1` or `10_081`.
   - `prepTimeMinutes = 0` and `cookTimeMinutes = 0`.
   - `difficulty = null`.
   - `notes` > 1000 chars or containing `"|"`.

### `RecipeSnapshotTest`
1. **Complete Carbonara snapshot (from `plan.md`):**
   - Ingredients: `Spaghetti (320 g, anchor=true)`, `Guanciale (150 g)`, `Pecorino Romano (50 g)`, `Egg Yolk (4 unit)`, `Black Pepper (to_taste)`.
   - Steps: `1: render-guanciale`, `2: boil-pasta`, `3: emulsify`.
   - Metadata: `4 servings, 10m prep, 15m cook, MEDIUM`.
   - Verify `findAnchorIngredient()` returns `Spaghetti`, `findIngredient(IngredientSlug.of("guanciale"))` returns `Guanciale`, `getIngredients()` preserves the authored order, and `calculateHash()` matches `[0-9a-f]{64}`.
2. **Ingredient order independence in `calculateHash()`:**
   - Two snapshots with identical ingredients in different list orders (`[spaghetti, guanciale]` vs `[guanciale, spaghetti]`) preserve their respective list orders in `getIngredients()` but produce identical `toCanonicalString()` and `calculateHash()`.
3. **Sensitivity of `calculateHash()` to any semantic change:**
   - Changing `150 g` Guanciale to `120 g`, changing a step temperature from `180 °C` to `200 °C`, or changing `servings` from `4` to `6` produces a different SHA-256 hash.
4. **Unmodifiable collections:**
   - Attempting `snapshot.getIngredients().add(...)` or `snapshot.getSteps().clear()` throws `UnsupportedOperationException`.
5. **Snapshot invariant violations (must throw `InvalidRecipeSnapshotException`):**
   - `metadata = null`.
   - `ingredients = null`, empty, or containing `null`.
   - Duplicate ingredient slug (e.g. `"Guanciale"` and `"guanciale"` in the same snapshot).
   - Two ingredients with `anchor = true`.
   - `steps = null`, empty, or containing `null`.
   - Duplicate `StepId` across two steps.
   - Non-contiguous or out-of-order `stepNumber` (e.g. starting at `2`, `[1, 3]`, or `[2, 1]`).

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply test
```

- [ ] All unit tests in `CookingMetadataTest` and `RecipeSnapshotTest` pass.
- [ ] `HexagonalArchitectureTest` passes.
- [ ] Zero Error Prone warnings and Spotless check is clean.
