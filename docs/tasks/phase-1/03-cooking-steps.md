# Task 03 — Cooking Steps (`kitchen` domain)

- **Phase:** Phase 1 — Pure Domain Core
- **Module:** `com.gastrogit.kitchen.domain`
- **Decision Record:** [ADR-008](../../decisions/008-cooking-steps-and-temperature.md), [ADR-004](../../decisions/004-domain-model-style-lombok.md)
- **Depends On:** [Task 02 — Ingredients](02-ingredients.md)
- **Suggested Branch:** `feat/kitchen-cooking-steps`

---

## 1. Objective

Implement the pure-domain value objects for cooking steps (`StepId`, `TemperatureUnit`, `Temperature`, and `CookingStep`) in `com.gastrogit.kitchen.domain`, including validation invariants, canonical serialisation for snapshot hashing, and unit tests.

---

## 2. Architectural Constraints

1. **Pure Java + Lombok only:** Only `java..`, `lombok..`, and `com.gastrogit..domain..` imports are allowed (`HexagonalArchitectureTest`).
2. **Domain model style ([ADR-004](../../decisions/004-domain-model-style-lombok.md)):** Use Lombok `@Value` and `@Builder(toBuilder = true)` with validation inside the constructor.
3. **Formatting & static analysis:** Must pass `Spotless` (`palantir-java-format`) and `Error Prone`.

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/kitchen/domain/
├── exception/
│   └── InvalidCookingStepException.java
└── model/
    ├── StepId.java
    ├── TemperatureUnit.java
    ├── Temperature.java
    └── CookingStep.java

backend/src/test/java/com/gastrogit/kitchen/domain/model/
├── StepIdTest.java
├── TemperatureTest.java
└── CookingStepTest.java
```

---

## 4. Detailed Component Specifications

### 4.1 `InvalidCookingStepException` (`com.gastrogit.kitchen.domain.exception`)

- Extends `RuntimeException`.
- Constructor: `public InvalidCookingStepException(String message)`.
- Thrown whenever any invariant of `StepId`, `TemperatureUnit`, `Temperature`, or `CookingStep` is violated.

---

### 4.2 `StepId` (`com.gastrogit.kitchen.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Field:**
  - `String value`
- **Constants:**
  - `public static final int MAX_LENGTH = 64;`
  - Pattern: `^[a-z0-9]+(-[a-z0-9]+)*$`
- **Constructor invariants (custom `@Builder` constructor):**
  1. `value` must not be `null` or blank; otherwise throw `InvalidCookingStepException("StepId must not be null or blank")`.
  2. Trim and lowercase with `Locale.ROOT`: `String normalized = value.trim().toLowerCase(Locale.ROOT);`
  3. Validate `normalized.length() <= MAX_LENGTH` (64); otherwise throw `InvalidCookingStepException("StepId must not exceed 64 characters")`.
  4. Validate `normalized` matches `^[a-z0-9]+(-[a-z0-9]+)*$`; otherwise throw `InvalidCookingStepException("StepId must contain only lowercase alphanumeric characters and single hyphens: " + value)`.
  5. Assign `this.value = normalized`.
- **Static factory methods:**
  - `public static StepId of(String value)` → `new StepId(value)`
  - `public static StepId generate()` → `new StepId(UUID.randomUUID().toString())`

---

### 4.3 `TemperatureUnit` (`com.gastrogit.kitchen.domain.model`)

- `public enum TemperatureUnit`:
  - `CELSIUS("C", -50, 500)`
  - `FAHRENHEIT("F", -58, 932)`
- **Fields & getters:**
  - `String code`
  - `int minDegrees`
  - `int maxDegrees`
- **Static lookup:**
  - `public static TemperatureUnit fromCode(String code)`:
    - Case-sensitive match on `"C"` or `"F"`.
    - Throws `InvalidCookingStepException` if `code` is `null`, blank, or unknown.

---

### 4.4 `Temperature` (`com.gastrogit.kitchen.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Fields:**
  - `int degrees`
  - `TemperatureUnit unit`
- **Constructor invariants (custom `@Builder` constructor):**
  1. `unit` must not be `null`; otherwise throw `InvalidCookingStepException("Temperature unit must not be null")`.
  2. `degrees` must satisfy `unit.getMinDegrees() <= degrees && degrees <= unit.getMaxDegrees()`; otherwise throw `InvalidCookingStepException` describing the allowed range for `unit`.
- **Static factory helpers:**
  - `public static Temperature of(int degrees, TemperatureUnit unit)`
  - `public static Temperature celsius(int degrees)` → `of(degrees, TemperatureUnit.CELSIUS)`
  - `public static Temperature fahrenheit(int degrees)` → `of(degrees, TemperatureUnit.FAHRENHEIT)`
- **Canonical string (`toCanonicalString()`):**
  - Returns `degrees + ":" + unit.getCode()` (e.g. `"180:C"`, `"-18:C"`, `"350:F"`).

---

### 4.5 `CookingStep` (`com.gastrogit.kitchen.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Fields:**
  - `StepId id`
  - `int stepNumber`
  - `String instruction`
  - `Integer durationSeconds` (nullable)
  - `Temperature temperature` (nullable)
- **Constants:**
  - `public static final int MAX_INSTRUCTION_LENGTH = 2000;`
  - `public static final int MAX_DURATION_SECONDS = 604_800;` (7 days)
- **Constructor invariants (custom `@Builder` constructor):**
  1. `id` must not be `null`; otherwise throw `InvalidCookingStepException("Cooking step id must not be null")`.
  2. `stepNumber` must be `>= 1`; otherwise throw `InvalidCookingStepException("Step number must be >= 1, got: " + stepNumber)`.
  3. `instruction` must not be `null` or blank; otherwise throw `InvalidCookingStepException("Cooking step instruction must not be null or blank")`.
  4. Trim and collapse internal whitespace: `String normInstruction = instruction.trim().replaceAll("\\s+", " ");`
  5. If `normInstruction.contains("|")`, throw `InvalidCookingStepException("Cooking step instruction must not contain '|'")`.
  6. If `normInstruction.length() > MAX_INSTRUCTION_LENGTH`, throw `InvalidCookingStepException("Cooking step instruction must not exceed 2000 characters")`.
  7. If `durationSeconds != null` and `(durationSeconds < 1 || durationSeconds > MAX_DURATION_SECONDS)`, throw `InvalidCookingStepException("Step duration must be between 1 and 604800 seconds, got: " + durationSeconds)`.
  8. Assign fields (`this.instruction = normInstruction`, etc.).
- **Canonical string (`toCanonicalString()`):**
  - Returns:
    ```java
    stepNumber
            + "|"
            + id.getValue()
            + "|"
            + instruction
            + "|"
            + (durationSeconds != null ? durationSeconds : "")
            + "|"
            + (temperature != null ? temperature.toCanonicalString() : "")
    ```

---

## 5. Required Unit Test Scenarios

### `StepIdTest`
1. Accepts valid tokens (`"step-1"`, `"render-guanciale"`, `"a"`, UUID strings from `StepId.generate()`).
2. Normalises uppercase and surrounding whitespace (`"  Render-Guanciale  "` → `"render-guanciale"`).
3. Rejects `null`, blank, leading/trailing hyphens (`"-step"`), consecutive hyphens (`"step--1"`), special characters (`"step_1"`, `"step|1"`), and strings > 64 chars with `InvalidCookingStepException`.

### `TemperatureTest`
1. Valid Celsius (`-50`, `0`, `100`, `180`, `500`) and Fahrenheit (`-58`, `32`, `350`, `932`) creation and `toCanonicalString()` (`"180:C"`, `"350:F"`).
2. `TemperatureUnit.fromCode("C")` and `fromCode("F")` succeed; `null`, `"c"`, `"K"` throw `InvalidCookingStepException`.
3. Out-of-range temperatures (`-51 °C`, `501 °C`, `-59 °F`, `933 °F`) and `unit = null` throw `InvalidCookingStepException`.

### `CookingStepTest`
1. **Carbonara steps:**
   - Step 1 (`id = "render-guanciale"`, `stepNumber = 1`, `instruction = "Crisp guanciale over medium-low heat"`, `durationSeconds = 480`, `temperature = null`) → `"1|render-guanciale|Crisp guanciale over medium-low heat|480|"`.
   - Step 2 (`id = "boil-pasta"`, `stepNumber = 2`, `instruction = "Boil spaghetti in salted water"`, `durationSeconds = 540`, `temperature = Temperature.celsius(100)`) → `"2|boil-pasta|Boil spaghetti in salted water|540|100:C"`.
   - Step 3 (`id = "emulsify"`, `stepNumber = 3`, `instruction = "Toss off heat with egg-pecorino paste"`, `durationSeconds = null`, `temperature = null`) → `"3|emulsify|Toss off heat with egg-pecorino paste||"`.
2. **Whitespace normalisation & `toBuilder()`:**
   - Instruction `"  Crisp   the   guanciale  "` normalises to `"Crisp the guanciale"`.
   - `toBuilder().stepNumber(4).build()` creates a new step with `stepNumber = 4`.
3. **Invalid inputs (must throw `InvalidCookingStepException`):**
   - `id = null`.
   - `stepNumber = 0` or `-1`.
   - `instruction = null`, `""`, `"   "`, `"> 2000 chars"`, or containing `"|"`.
   - `durationSeconds = 0`, `-10`, or `604_801`.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply test
```

- [ ] All unit tests in `StepIdTest`, `TemperatureTest`, and `CookingStepTest` pass.
- [ ] `HexagonalArchitectureTest` passes.
- [ ] Zero Error Prone warnings and Spotless check is clean.
