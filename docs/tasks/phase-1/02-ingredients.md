# Task 02 — Ingredients (`kitchen` domain)

- **Phase:** Phase 1 — Pure Domain Core
- **Module:** `com.gastrogit.kitchen.domain`
- **Decision Record:** [ADR-007](../../decisions/007-ingredients-identity-and-model.md), [ADR-006](../../decisions/006-quantities-and-units.md), [ADR-004](../../decisions/004-domain-model-style-lombok.md)
- **Depends On:** [Task 01 — Quantities & Units](01-quantities-and-units.md)
- **Suggested Branch:** `feat/kitchen-ingredients`

---

## 1. Objective

Implement the pure-domain value objects for ingredient identity (`IngredientSlug`) and recipe ingredient entries (`RecipeIngredient`) in `com.gastrogit.kitchen.domain`, including deterministic slug normalisation, anchor/optional invariants, canonical serialisation for snapshot hashing, and exhaustive unit tests.

---

## 2. Architectural Constraints

1. **Pure Java + Lombok only:** Only `java..`, `lombok..`, and `com.gastrogit..domain..` imports are permitted (enforced by `HexagonalArchitectureTest`).
2. **Domain model style ([ADR-004](../../decisions/004-domain-model-style-lombok.md)):** Use Lombok `@Value` and `@Builder(toBuilder = true)` with validation inside the constructor annotated with `@Builder`.
3. **Formatting & static analysis:** Must pass `Spotless` (`palantir-java-format`) and `Error Prone`.

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/kitchen/domain/
├── exception/
│   └── InvalidIngredientException.java
└── model/
    ├── IngredientSlug.java
    └── RecipeIngredient.java

backend/src/test/java/com/gastrogit/kitchen/domain/model/
├── IngredientSlugTest.java
└── RecipeIngredientTest.java
```

---

## 4. Detailed Component Specifications

### 4.1 `InvalidIngredientException` (`com.gastrogit.kitchen.domain.exception`)

- Extends `RuntimeException`.
- Constructor: `public InvalidIngredientException(String message)`.
- Thrown whenever any invariant of `IngredientSlug` or `RecipeIngredient` is violated.

---

### 4.2 `IngredientSlug` (`com.gastrogit.kitchen.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Field:**
  - `String value`
- **Constants:**
  - `public static final int MAX_LENGTH = 100;`
- **Slugification & Validation Rules (in `@Builder` constructor and static factories):**
  1. Input must not be `null` or blank; otherwise throw `InvalidIngredientException("Ingredient slug input must not be null or blank")`.
  2. Normalise input into a canonical slug:
     - Replace special Latin ligatures/letters not decomposed by NFD:
       `ß` → `ss`, `æ`/`Æ` → `ae`, `œ`/`Œ` → `oe`, `ø`/`Ø` → `o`, `ł`/`Ł` → `l`.
     - Apply `Normalizer.normalize(input, Normalizer.Form.NFD)` and strip combining marks `(?U)\\p{M}+`.
     - Convert to lowercase with `Locale.ROOT`.
     - Replace any sequence of characters outside `[a-z0-9]+` with a single hyphen `"-"`.
     - Strip leading and trailing hyphens `"-"`.
  3. After normalisation:
     - If empty (`""`), throw `InvalidIngredientException("Ingredient slug must contain at least one alphanumeric character")`.
     - If `length() > MAX_LENGTH` (100), throw `InvalidIngredientException("Ingredient slug must not exceed 100 characters")`.
- **Static factory methods:**
  - `public static IngredientSlug of(String value)` → returns `new IngredientSlug(value)`
  - `public static IngredientSlug fromName(String name)` → returns `new IngredientSlug(name)`

---

### 4.3 `RecipeIngredient` (`com.gastrogit.kitchen.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Fields:**
  - `IngredientSlug slug`
  - `String name`
  - `Quantity quantity`
  - `String preparation` (nullable)
  - `boolean optional`
  - `boolean anchor`
- **Constants:**
  - `public static final int MAX_NAME_LENGTH = 100;`
  - `public static final int MAX_PREPARATION_LENGTH = 200;`
- **Constructor invariants (custom `@Builder` constructor):**
  1. **`name` validation & whitespace normalisation:**
     - `name` must not be `null` or blank; otherwise throw `InvalidIngredientException("Ingredient name must not be null or blank")`.
     - Collapse internal whitespace and trim: `String normalizedName = name.trim().replaceAll("\\s+", " ");`
     - Reject pipe character `|` (reserved for canonical string delimiter): if `normalizedName.contains("|")`, throw `InvalidIngredientException("Ingredient name must not contain '|'")`.
     - If `normalizedName.length() > MAX_NAME_LENGTH`, throw `InvalidIngredientException("Ingredient name must not exceed 100 characters")`.
  2. **`slug` resolution:**
     - If `slug == null`, derive automatically via `IngredientSlug.fromName(normalizedName)`.
     - Otherwise use the provided `slug` (note: `IngredientSlug.fromName(normalizedName)` will also validate that `normalizedName` contains at least one alphanumeric character; if `slug` was explicitly provided, still verify `IngredientSlug.fromName(normalizedName)` succeeds so `name` cannot be `"---"`).
  3. **`quantity` validation:**
     - `quantity` must not be `null`; otherwise throw `InvalidIngredientException("Ingredient quantity must not be null")`.
  4. **`preparation` normalisation & validation:**
     - If `preparation == null`, store `null`.
     - Otherwise trim and collapse internal whitespace: `String normPrep = preparation.trim().replaceAll("\\s+", " ");`
     - If `normPrep.isEmpty()`, store `null`.
     - If `normPrep.contains("|")`, throw `InvalidIngredientException("Ingredient preparation must not contain '|'")`.
     - If `normPrep.length() > MAX_PREPARATION_LENGTH`, throw `InvalidIngredientException("Ingredient preparation must not exceed 200 characters")`.
  5. **`anchor` invariants:**
     - If `anchor` is `true` and `!(quantity instanceof MeasuredQuantity)`, throw `InvalidIngredientException("Anchor ingredient must have a measured quantity")`.
     - If `anchor` is `true` and `optional` is `true`, throw `InvalidIngredientException("Anchor ingredient cannot be optional")`.
- **Canonical string (`toCanonicalString()`):**
  - Returns:
    ```java
    slug.getValue()
            + "|"
            + name
            + "|"
            + quantity.toCanonicalString()
            + "|"
            + (preparation != null ? preparation : "")
            + "|opt="
            + optional
            + "|anchor="
            + anchor
    ```
  - Example: `"pecorino-romano|Pecorino Romano|50:g|freshly grated|opt=false|anchor=false"`

---

## 5. Required Unit Test Scenarios

### `IngredientSlugTest`
1. Normalises standard names: `"Guanciale"` → `"guanciale"`, `"Pecorino Romano"` → `"pecorino-romano"`, `"Harina 00"` → `"harina-00"`.
2. Strips diacritics and special characters: `"Jalapeño Ibérico (100%)"` → `"jalapeno-iberico-100"`, `"Crème fraîche"` → `"creme-fraiche"`, `"Weißbier"` → `"weissbier"`.
3. Collapses multiple spaces/punctuation and trims leading/trailing hyphens: `"  -- Extra-Virgin   Olive Oil!! -- "` → `"extra-virgin-olive-oil"`.
4. Equality: `IngredientSlug.fromName("Pecorino Romano")` equals `IngredientSlug.of("pecorino-romano")`.
5. Rejects `null`, `""`, `"   "`, `"---!!---"` (no alphanumeric characters), and strings producing a slug > 100 chars with `InvalidIngredientException`.

### `RecipeIngredientTest`
1. **Valid Carbonara ingredients:**
   - Spaghetti (`320 g`, `anchor = true`) → auto-derives slug `"spaghetti"`, `toCanonicalString()` is `"spaghetti|Spaghetti|320:g||opt=false|anchor=true"`.
   - Guanciale (`150 g`, `preparation = "cut into 5mm strips"`) → `toCanonicalString()` is `"guanciale|Guanciale|150:g|cut into 5mm strips|opt=false|anchor=false"`.
   - Black Pepper (`Quantity.toTaste()`) → `toCanonicalString()` is `"black-pepper|Black Pepper|to_taste||opt=false|anchor=false"`.
2. **Whitespace & preparation normalisation:**
   - `"  Pecorino   Romano  "` normalises `name` to `"Pecorino Romano"` and `slug` to `"pecorino-romano"`.
   - Blank preparation (`""` or `"   "`) normalises to `null`.
   - Preparation `"  freshly   grated "` normalises to `"freshly grated"`.
3. **Explicit slug override & `toBuilder()`:**
   - Building with an explicit `IngredientSlug.of("guanciale-amatrice")` preserves that slug.
   - `toBuilder()` creates a modified copy and re-validates invariants.
4. **Anchor & validation failure cases (must throw `InvalidIngredientException`):**
   - `anchor = true` with `Quantity.toTaste()`.
   - `anchor = true` with `optional = true`.
   - `name` is `null`, blank, `"> 100 chars"`, `"???"` (no alphanumeric chars), or contains `"|"`.
   - `quantity` is `null`.
   - `preparation` exceeds 200 chars or contains `"|"`.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply test
```

- [ ] All unit tests in `IngredientSlugTest` and `RecipeIngredientTest` pass.
- [ ] `HexagonalArchitectureTest` passes.
- [ ] Zero Error Prone warnings and Spotless check is clean.
