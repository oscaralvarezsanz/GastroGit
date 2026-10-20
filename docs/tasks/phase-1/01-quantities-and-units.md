# Task 01 — Quantities & Units (`kitchen` domain)

- **Phase:** Phase 1 — Pure Domain Core
- **Module:** `com.gastrogit.kitchen.domain`
- **Decision Record:** [ADR-006](../../decisions/006-quantities-and-units.md), [ADR-001](../../decisions/001-hexagonal-modular-monolith.md), [ADR-004](../../decisions/004-domain-model-style-lombok.md)
- **Suggested Branch:** `feat/kitchen-quantities`

---

## 1. Objective

Implement the pure-domain value objects for culinary quantities and measurement units in `com.gastrogit.kitchen.domain`, together with comprehensive unit tests. This task establishes the canonical representation (`toCanonicalString()`) used later by `RecipeSnapshot` hashing (Task 04) and the unit scale factors used later by Semantic Diff (Phase 6) and Scaling (Phase 8).

---

## 2. Architectural Constraints

1. **Pure Java + Lombok only:** Classes under `com.gastrogit.kitchen.domain..` may only import `java..`, `lombok..`, and other `com.gastrogit..domain..` packages (enforced by `HexagonalArchitectureTest.domain_is_pure_java`).
2. **Domain model style ([ADR-004](../../decisions/004-domain-model-style-lombok.md)):**
   - Closed polymorphic hierarchy uses Java 21 `sealed interface`.
   - Concrete value objects use Lombok `@Value` and `@Builder(toBuilder = true)` with explicit constructor validation so an invalid object can never be instantiated.
3. **Formatting & static analysis:** Code must pass `Spotless` (`palantir-java-format`) and `Error Prone` with zero warnings.

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/kitchen/domain/
├── exception/
│   └── InvalidQuantityException.java
└── model/
    ├── Dimension.java
    ├── Unit.java
    ├── Quantity.java
    ├── MeasuredQuantity.java
    └── UnmeasuredQuantity.java

backend/src/test/java/com/gastrogit/kitchen/domain/model/
├── UnitTest.java
└── QuantityTest.java
```

---

## 4. Detailed Component Specifications

### 4.1 `InvalidQuantityException` (`com.gastrogit.kitchen.domain.exception`)

- Extends `RuntimeException`.
- Constructor: `public InvalidQuantityException(String message)`.
- Thrown whenever any invariant of `Unit`, `MeasuredQuantity`, or `UnmeasuredQuantity` is violated.

---

### 4.2 `Dimension` (`com.gastrogit.kitchen.domain.model`)

- `public enum Dimension`:
  - `MASS(true)`
  - `VOLUME(true)`
  - `COUNT(true)`
  - `NONE(false)`
- Method: `public boolean requiresAmount()` returning the boolean flag.

---

### 4.3 `Unit` (`com.gastrogit.kitchen.domain.model`)

- `public enum Unit`:

| Enum Constant | `code` | `dimension` | `scaleFactorToBase` (`BigDecimal`) | Notes |
| --- | --- | --- | --- | --- |
| `MILLIGRAM` | `"mg"` | `MASS` | `"0.001"` | Base unit for `MASS` is `GRAM` |
| `GRAM` | `"g"` | `MASS` | `"1"` | Base unit for `MASS` |
| `KILOGRAM` | `"kg"` | `MASS` | `"1000"` | |
| `MILLILITER` | `"ml"` | `VOLUME` | `"1"` | Base unit for `VOLUME` |
| `CENTILITER` | `"cl"` | `VOLUME` | `"10"` | |
| `DECILITER` | `"dl"` | `VOLUME` | `"100"` | |
| `LITER` | `"l"` | `VOLUME` | `"1000"` | |
| `TEASPOON` | `"tsp"` | `VOLUME` | `"5"` | Metric culinary teaspoon (5 ml) |
| `TABLESPOON` | `"tbsp"` | `VOLUME` | `"15"` | Metric culinary tablespoon (15 ml) |
| `CUP` | `"cup"` | `VOLUME` | `"240"` | Standard metric cup (240 ml) |
| `UNIT` | `"unit"` | `COUNT` | `"1"` | Generic count (e.g. 4 eggs) |
| `PIECE` | `"pc"` | `COUNT` | `"1"` | Discrete piece |
| `CLOVE` | `"clove"` | `COUNT` | `"1"` | e.g. garlic clove |
| `SLICE` | `"slice"` | `COUNT` | `"1"` | e.g. bread slice |
| `PINCH` | `"pinch"` | `COUNT` | `"1"` | Counted pinch (e.g. 2 pinches of salt) |
| `TO_TASTE` | `"to_taste"` | `NONE` | `null` | Unmeasured ("al gusto" / "q.b.") |

- **Methods on `Unit`:**
  - `public String getCode()` (or Lombok `@Getter`)
  - `public Dimension getDimension()`
  - `public BigDecimal getScaleFactorToBase()` (nullable only when `dimension == Dimension.NONE`)
  - `public boolean requiresAmount()` → delegates to `dimension.requiresAmount()`
  - `public static Unit fromCode(String code)`:
    - Case-sensitive lookup by `code`.
    - Throws `InvalidQuantityException` if `code` is `null`, blank, or unknown.

---

### 4.4 `Quantity` (`com.gastrogit.kitchen.domain.model`)

- `public sealed interface Quantity permits MeasuredQuantity, UnmeasuredQuantity`
- **Contract methods:**
  - `Unit getUnit();`
  - `String toCanonicalString();`
- **Static factory methods:**
  - `static MeasuredQuantity of(BigDecimal amount, Unit unit)` → returns `MeasuredQuantity.builder().amount(amount).unit(unit).build()`
  - `static MeasuredQuantity of(long amount, Unit unit)` → delegates to `of(BigDecimal.valueOf(amount), unit)`
  - `static MeasuredQuantity of(String amount, Unit unit)`:
    - Parses `new BigDecimal(amount)` (wrapping `NumberFormatException` or `NullPointerException` into `InvalidQuantityException`) and delegates to `of(BigDecimal, Unit)`.
  - `static UnmeasuredQuantity toTaste()` → returns `UnmeasuredQuantity.builder().unit(Unit.TO_TASTE).build()`

---

### 4.5 `MeasuredQuantity` (`com.gastrogit.kitchen.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- Implements `Quantity`.
- **Fields:**
  - `BigDecimal amount`
  - `Unit unit`
- **Constructor invariants (custom `@Builder` constructor):**
  1. `unit` must not be `null`; otherwise throw `InvalidQuantityException("Unit must not be null")`.
  2. `unit.requiresAmount()` must be `true`; if `false` (e.g. `Unit.TO_TASTE`), throw `InvalidQuantityException("Unit " + unit.getCode() + " does not accept a numeric amount")`.
  3. `amount` must not be `null`; otherwise throw `InvalidQuantityException("Amount must not be null for unit " + unit.getCode())`.
  4. `amount.compareTo(BigDecimal.ZERO) > 0` must hold; if `<= 0`, throw `InvalidQuantityException("Amount must be strictly positive, got: " + amount)`.
  5. **Normalisation & scale check:**
     ```java
     BigDecimal normalized = amount.stripTrailingZeros();
     if (normalized.scale() < 0) {
         normalized = normalized.setScale(0);
     }
     if (normalized.scale() > 3) {
         throw new InvalidQuantityException(
                 "Amount cannot have more than 3 decimal places, got: " + amount.toPlainString());
     }
     this.amount = normalized;
     this.unit = unit;
     ```
     > **Important Java `BigDecimal` detail:** `new BigDecimal("150.00").stripTrailingZeros()` returns `1.5E+2` with `scale = -1`, whereas `new BigDecimal("150")` has `scale = 0` unless clamped. Clamping negative scales to `0` ensures `MeasuredQuantity` instances created from `150`, `"150"`, and `"150.00"` have identical `scale = 0`, so Lombok's `@Value` `.equals()` and `.hashCode()` return `true` and `toPlainString()` produces `"150"`.
- **`toCanonicalString()`:**
  - Returns `amount.toPlainString() + ":" + unit.getCode()` (e.g. `"150:g"`, `"0.15:kg"`, `"4:unit"`, `"0.125:l"`).

---

### 4.6 `UnmeasuredQuantity` (`com.gastrogit.kitchen.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- Implements `Quantity`.
- **Fields:**
  - `Unit unit`
- **Constructor invariants (custom `@Builder` constructor):**
  1. `unit` must not be `null`; otherwise throw `InvalidQuantityException("Unit must not be null")`.
  2. `unit.requiresAmount()` must be `false`; if `true` (e.g. `Unit.GRAM`), throw `InvalidQuantityException("Unit " + unit.getCode() + " requires a numeric amount")`.
- **`toCanonicalString()`:**
  - Returns `unit.getCode()` (e.g. `"to_taste"`).

---

## 5. Required Unit Test Scenarios

Create JUnit 5 + AssertJ test suites covering 100 % of domain branches:

### `UnitTest`
1. Every `Unit` constant can be resolved via `Unit.fromCode(unit.getCode())`.
2. `Unit.fromCode` throws `InvalidQuantityException` on `null`, `""`, `"   "`, `"G"` (uppercase), or `"oz"` (unsupported unit).
3. `requiresAmount()` is `true` for all `MASS`, `VOLUME`, and `COUNT` units (including `PINCH`), and `false` only for `TO_TASTE`.
4. `scaleFactorToBase` is non-null and positive for all measured units and `null` for `TO_TASTE`.

### `QuantityTest`
1. **Carbonara valid measured quantities:**
   - `150 g` Guanciale → `toCanonicalString()` is `"150:g"`.
   - `0.15 kg` Pecorino Romano → `toCanonicalString()` is `"0.15:kg"` (authored unit preserved).
   - `4 unit` Egg yolks → `toCanonicalString()` is `"4:unit"`.
   - `2 pinch` Salt → `toCanonicalString()` is `"2:pinch"`.
2. **Scale normalisation & value equality:**
   - `Quantity.of(150, Unit.GRAM)`, `Quantity.of("150.0", Unit.GRAM)`, and `Quantity.of("150.000", Unit.GRAM)` are `.equals()` and have the same `.hashCode()`, and all produce `"150:g"`.
   - `Quantity.of("0.150", Unit.KILOGRAM)` normalises to `amount = 0.15` (`scale = 2`) and equals `Quantity.of("0.15", Unit.KILOGRAM)`.
   -Up to 3 decimal places (`0.125 kg`) succeeds and produces `"0.125:kg"`.
3. **Unmeasured quantity ("to taste"):**
   - `Quantity.toTaste()` creates `UnmeasuredQuantity(Unit.TO_TASTE)` and `toCanonicalString()` is `"to_taste"`.
   - `toBuilder().build()` produces an equal `UnmeasuredQuantity`.
4. **`toBuilder()` immutability on `MeasuredQuantity`:**
   - Modifying `amount` or `unit` via `toBuilder()` returns a new validated `MeasuredQuantity` without mutating the original.
5. **Exhaustive pattern matching (Java 21 `switch`):**
   - A `switch (quantity)` expression matching `case MeasuredQuantity m -> ...` and `case UnmeasuredQuantity u -> ...` compiles and executes without a `default` branch.
6. **Invalid inputs (must throw `InvalidQuantityException`):**
   - `MeasuredQuantity` with `amount = null` or `unit = null`.
   - `MeasuredQuantity` with `amount = 0`, `amount = 0.000`, or `amount = -10`.
   - `MeasuredQuantity` with > 3 decimal places (`0.1234`, `1.0001`), while `1.1230` succeeds because trailing zero strips to scale `3`.
   - `MeasuredQuantity` with `Unit.TO_TASTE`.
   - `UnmeasuredQuantity` with `unit = null` or any measured unit (`Unit.GRAM`, `Unit.PINCH`, etc.).
   - `Quantity.of("not-a-number", Unit.GRAM)` and `Quantity.of((String) null, Unit.GRAM)`.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply test
```

- [ ] All unit tests in `UnitTest` and `QuantityTest` pass.
- [ ] `HexagonalArchitectureTest` passes (`domain_is_pure_java` and layer rules).
- [ ] Zero Error Prone warnings and Spotless check is clean.
