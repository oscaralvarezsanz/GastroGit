# Task 01 — Unit Normalisation (`kitchen`) & Semantic Diff Engine (`versioning`) in Pure Domain

- **Phase:** Phase 6 — Semantic Diff & Forks
- **Module:** `com.gastrogit.kitchen.domain`, `com.gastrogit.versioning.domain`
- **Decision Record:** [ADR-006](../../decisions/006-quantities-and-units.md), [ADR-007](../../decisions/007-ingredients-identity-and-model.md), [ADR-008](../../decisions/008-cooking-steps-and-temperature.md), [ADR-009](../../decisions/009-recipe-snapshot-and-metadata.md), [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md)
- **Depends On:** Phase 5
- **Suggested Branch:** `feat/domain-semantic-diff-engine`

---

## 1. Objective

Implement the pure-domain **Unit Normalisation** and **Semantic Recipe Diff Engine** specified in [ADR-021 §2](../../decisions/021-phase-6-semantic-diff-and-forks.md):

1. **Same-Dimension Unit Normalisation (`com.gastrogit.kitchen.domain.service.UnitNormalisationService`):**
   - Converts `MeasuredQuantity` within `Dimension.MASS` to base `Unit.GRAM` (`0.15 kg → 150 g`, `500 mg → 0.5 g`) and within `Dimension.VOLUME` to base `Unit.MILLILITER` (`0.25 l → 250 ml`, `2 tbsp → 30 ml`).
   - Evaluates semantic equivalence (`0.15 kg ≡ 150 g`) and computes `QuantityDelta` (absolute delta in target or base unit + rounded percentage change, or flags cross-dimension/unit incompatibility without throwing).
2. **Temperature Comparison (`TemperatureDelta`):**
   - Compares two `Temperature` instances (`180 °C → 200 °C` yields `+20 °C`; `356 °F → 200 °C` converts `356 °F` to `180 °C` and reports `+20 °C` with `unitChanged = true`).
3. **Semantic Recipe Diff Engine (`com.gastrogit.versioning.domain.service.SemanticRecipeDiffService`):**
   - Compares any `base` `RecipeSnapshot` and `target` `RecipeSnapshot` to produce an immutable `RecipeDiff`:
     - **Ingredient deltas** matched by `IngredientSlug` (`ADDED`, `REMOVED`, `MODIFIED`).
     - **Step deltas** matched via the two-pass hybrid algorithm (`D6`: exact `StepId` match first, normalised Levenshtein text similarity `>= 0.75` second) classified as `ADDED`, `REMOVED`, `MODIFIED`, or `REORDERED`.
     - **Metadata deltas** (`servingsDelta`, `prepTimeDeltaMinutes`, `cookTimeDeltaMinutes`, `difficultyChanged`, `notesChanged`).

---

## 2. Architectural Constraints

1. **Pure Java Domain (`HexagonalArchitectureTest.domain_is_pure_java`):**
   - Classes in `com.gastrogit.kitchen.domain..` and `com.gastrogit.versioning.domain..` may only import `java..`, `lombok..`, and `com.gastrogit..domain..`.
   - Zero Spring (`@Service`, `@Component`), Jackson, or JPA annotations in `domain`.
2. **Zero Module Cycles (`HexagonalArchitectureTest.modules_are_free_of_cycles`):**
   - `versioning.domain` already depends on `kitchen.domain`. `kitchen.domain` **must not** import anything from `com.gastrogit.versioning..`.
3. **Lombok Value Objects ([ADR-004](../../decisions/004-domain-model-style-lombok.md)):**
   - All domain diff models use `@Value @Builder(toBuilder = true)` with explicit constructor validation and immutable collection copies (`List.copyOf(...)`).

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/
├── kitchen/
│   └── domain/
│       ├── model/
│       │   ├── QuantityDelta.java                                    (CREATE)
│       │   └── TemperatureDelta.java                                 (CREATE)
│       └── service/
│           └── UnitNormalisationService.java                         (CREATE)
└── versioning/
    └── domain/
        ├── model/
        │   └── diff/
        │       ├── DiffSummary.java                                  (CREATE)
        │       ├── IngredientChangeType.java                         (CREATE)
        │       ├── IngredientDelta.java                              (CREATE)
        │       ├── MetadataDelta.java                                (CREATE)
        │       ├── RecipeDiff.java                                   (CREATE)
        │       ├── StepChangeType.java                               (CREATE)
        │       ├── StepDelta.java                                    (CREATE)
        │       └── StepMatchStrategy.java                            (CREATE)
        └── service/
            └── SemanticRecipeDiffService.java                        (CREATE)

backend/src/test/java/com/gastrogit/
├── kitchen/
│   └── domain/
│       └── service/
│           └── UnitNormalisationServiceTest.java                     (CREATE)
└── versioning/
    └── domain/
        └── service/
            └── SemanticRecipeDiffServiceTest.java                    (CREATE)
```

---

## 4. Detailed Specifications

### 4.1 `UnitNormalisationService`, `QuantityDelta` & `TemperatureDelta` (`com.gastrogit.kitchen.domain`)

1. **`UnitNormalisationService`:**
   - `public static Unit baseUnitFor(Dimension dimension)`:
     - `MASS` → `Unit.GRAM`
     - `VOLUME` → `Unit.MILLILITER`
     - `COUNT` / `NONE` → throws `IllegalArgumentException` (no single cross-unit base for `COUNT` or `NONE`).
   - `public static MeasuredQuantity normalizeToBase(MeasuredQuantity quantity)`:
     - Non-null check on `quantity`.
     - For `MASS`: returns amount multiplied by `quantity.getUnit().getScaleFactorToBase()` in `Unit.GRAM` (stripped of trailing zeros; Note: `MILLIGRAM` `1 mg = 0.001 g` fits within the 3-decimal scale limit of `MeasuredQuantity`, or for sub-milligram comparisons use `toBaseAmount(MeasuredQuantity)` returning `BigDecimal`).
   - `public static BigDecimal toBaseAmount(MeasuredQuantity quantity)`:
     - Returns `quantity.getAmount().multiply(quantity.getUnit().getScaleFactorToBase()).stripTrailingZeros()` (clamping scale `< 0` to `0`).
   - `public static boolean areArithmeticallyComparable(Quantity base, Quantity target)`:
     - Returns `true` iff both are `MeasuredQuantity` and:
       - `base.getUnit().getDimension() == target.getUnit().getDimension()` AND
       - Either dimension is `MASS` or `VOLUME`, OR (`dimension == COUNT` and `base.getUnit() == target.getUnit()`).
   - `public static boolean areSemanticallyEqual(Quantity base, Quantity target)`:
     - If both are `UnmeasuredQuantity`: returns `base.getUnit() == target.getUnit()`.
     - If `areArithmeticallyComparable(base, target)`: returns `toBaseAmount((MeasuredQuantity) base).compareTo(toBaseAmount((MeasuredQuantity) target)) == 0`.
     - Otherwise returns `false`.
   - `public static QuantityDelta compareQuantities(Quantity base, Quantity target)`:
     - Requires `base != null && target != null`.
     - **Case A — Both `UnmeasuredQuantity` (`TO_TASTE`):**
       - `semanticallyEqual = true`, `dimensionOrUnitIncompatible = false`, all numeric fields `null`.
     - **Case B — `areArithmeticallyComparable(base, target)` is `true`:**
       - Let `b = (MeasuredQuantity) base`, `t = (MeasuredQuantity) target`.
       - If `b.getUnit() == t.getUnit()`:
         - `comparisonUnit = t.getUnit()`
         - `normalizedBaseAmount = b.getAmount()`
         - `normalizedTargetAmount = t.getAmount()`
       - Else (different units in same `MASS` or `VOLUME` dimension, e.g. `0.15 kg` vs `150 g`, or `0.1 kg` vs `150 g`):
         - `comparisonUnit = baseUnitFor(t.getUnit().getDimension())` (`GRAM` or `MILLILITER`)
         - `normalizedBaseAmount = toBaseAmount(b)`
         - `normalizedTargetAmount = toBaseAmount(t)`
       - `deltaAmount = normalizedTargetAmount.subtract(normalizedBaseAmount)` (normalised: if `compareTo(ZERO) == 0`, `BigDecimal.ZERO`, else `stripTrailingZeros()` with negative scale clamped to `0`).
       - `semanticallyEqual = (deltaAmount.compareTo(BigDecimal.ZERO) == 0)`.
       - `percentageChange = semanticallyEqual ? BigDecimal.ZERO : deltaAmount.multiply(BigDecimal.valueOf(100)).divide(normalizedBaseAmount, 1, RoundingMode.HALF_UP).stripTrailingZeros()` (with negative scale clamped to `0`).
       - `dimensionOrUnitIncompatible = false`.
     - **Case C — Incompatible dimensions or count units (e.g. `100 g → 2 tbsp`, `1 clove → 2 pinch`, `5 g → to_taste`):**
       - `semanticallyEqual = false`, `dimensionOrUnitIncompatible = true`, `normalizedBaseAmount = null`, `normalizedTargetAmount = null`, `deltaAmount = null`, `comparisonUnit = null`, `percentageChange = null`.

2. **`QuantityDelta` (`@Value @Builder(toBuilder = true)`):**
   - Fields:
     - `Quantity baseQuantity` (non-null)
     - `Quantity targetQuantity` (non-null)
     - `BigDecimal normalizedBaseAmount` (nullable when unmeasured or incompatible)
     - `BigDecimal normalizedTargetAmount` (nullable when unmeasured or incompatible)
     - `BigDecimal deltaAmount` (nullable when unmeasured or incompatible)
     - `Unit comparisonUnit` (nullable when unmeasured or incompatible)
     - `BigDecimal percentageChange` (nullable when unmeasured or incompatible)
     - `boolean semanticallyEqual`
     - `boolean dimensionOrUnitIncompatible`
   - Helper method: `public boolean hasQuantityChange()` → `!semanticallyEqual`.

3. **`TemperatureDelta` (`@Value @Builder(toBuilder = true)`):**
   - Fields:
     - `Temperature baseTemperature` (nullable)
     - `Temperature targetTemperature` (nullable)
     - `Integer deltaDegreesInTargetUnit` (nullable when either base or target is `null`)
     - `boolean unitChanged`
   - Factory `public static TemperatureDelta compare(Temperature base, Temperature target)`:
     - If `base == null && target == null` → returns `null`.
     - If `base == null || target == null` → returns `TemperatureDelta(base, target, null, false)`.
     - Convert `base` to `target.getUnit()` if units differ:
       - `CELSIUS` to `FAHRENHEIT`: `Math.round(base.getDegrees() * 9.0 / 5.0 + 32.0)`
       - `FAHRENHEIT` to `CELSIUS`: `Math.round((base.getDegrees() - 32.0) * 5.0 / 9.0)`
     - Let `delta = target.getDegrees() - convertedBaseDegrees`.
     - Let `unitChanged = base.getUnit() != target.getUnit()`.
     - If `delta == 0 && !unitChanged` → returns `null` (no temperature change).
     - Otherwise returns `TemperatureDelta(base, target, delta, unitChanged)`.

---

### 4.2 Semantic Diff Domain Models (`com.gastrogit.versioning.domain.model.diff`)

1. **`IngredientChangeType` (`enum`):** `ADDED`, `REMOVED`, `MODIFIED`.
2. **`IngredientDelta` (`@Value @Builder(toBuilder = true)`):**
   - `IngredientSlug slug` (non-null)
   - `IngredientChangeType changeType` (non-null)
   - `RecipeIngredient baseIngredient` (nullable only when `ADDED`)
   - `RecipeIngredient targetIngredient` (nullable only when `REMOVED`)
   - `QuantityDelta quantityDelta` (nullable when `ADDED` or `REMOVED`; non-null when `MODIFIED`)
   - `boolean nameChanged`
   - `boolean preparationChanged`
   - `boolean optionalChanged`
   - `boolean anchorChanged`
3. **`StepChangeType` (`enum`):** `ADDED`, `REMOVED`, `MODIFIED`, `REORDERED`.
4. **`StepMatchStrategy` (`enum`):** `STEP_ID`, `TEXT_SIMILARITY`, `UNMATCHED`.
5. **`StepDelta` (`@Value @Builder(toBuilder = true)`):**
   - `StepId stepId` (non-null; `targetStep.getId()` when `ADDED`/`MODIFIED`/`REORDERED`, `baseStep.getId()` when `REMOVED`)
   - `StepChangeType changeType` (non-null)
   - `StepMatchStrategy matchStrategy` (non-null)
   - `BigDecimal matchConfidence` (non-null: `BigDecimal.ONE` for `STEP_ID`, `0.75..1.0` scaled to max 2 decimals for `TEXT_SIMILARITY`, `BigDecimal.ZERO` for `UNMATCHED`)
   - `CookingStep baseStep` (nullable when `ADDED`)
   - `CookingStep targetStep` (nullable when `REMOVED`)
   - `boolean instructionChanged`
   - `boolean reordered`
   - `Integer durationDeltaSeconds` (nullable; when both steps have `durationSeconds` and they differ, `target.durationSeconds - base.durationSeconds`)
   - ` boolean durationChanged` (true if duration was added, removed, or changed in value)
   - `TemperatureDelta temperatureDelta` (nullable)
   - `boolean temperatureChanged` (true if `temperatureDelta != null`)
6. **`MetadataDelta` (`@Value @Builder(toBuilder = true)`):**
   - `CookingMetadata baseMetadata` (non-null)
   - `CookingMetadata targetMetadata` (non-null)
   - `Integer servingsDelta` (nullable if unchanged, else `target.servings - base.servings`)
   - `Integer prepTimeDeltaMinutes` (nullable if unchanged, else `target.prepTimeMinutes - base.prepTimeMinutes`)
   - `Integer cookTimeDeltaMinutes` (nullable if unchanged, else `target.cookTimeMinutes - base.cookTimeMinutes`)
   - `boolean difficultyChanged`
   - `boolean notesChanged`
   - `boolean hasChanges`
7. **`DiffSummary` (`@Value @Builder(toBuilder = true)`):**
   - `int addedIngredients`, `int removedIngredients`, `int modifiedIngredients`
   - `int addedSteps`, `int removedSteps`, `int modifiedSteps`, `int reorderedSteps`
   - `boolean metadataChanged`
8. **`RecipeDiff` (`@Value @Builder(toBuilder = true)`):**
   - `boolean hasChanges`
   - `DiffSummary summary` (non-null)
   - `List<IngredientDelta> ingredientDeltas` (non-null, immutable)
   - `List<StepDelta> stepDeltas` (non-null, immutable)
   - `MetadataDelta metadataDelta` (non-null)

---

### 4.3 `SemanticRecipeDiffService` (`com.gastrogit.versioning.domain.service`)

Stateless pure-domain service (`public final class SemanticRecipeDiffService`):
- Constant: `public static final BigDecimal SIMILARITY_THRESHOLD = new BigDecimal("0.75");`
- Method: `public RecipeDiff diff(RecipeSnapshot base, RecipeSnapshot target)`:
  1. **Validate inputs:** `base` and `target` must not be `null` (throw `InvalidRecipeSnapshotException` if `null`).
  2. **Ingredient diffing:**
     - Index `base.getIngredients()` and `target.getIngredients()` in `LinkedHashMap<IngredientSlug, RecipeIngredient>`.
     - Preserve encounter order: iterate through all slugs in `target` first (emitting `MODIFIED` or `ADDED`), then iterate through `base` slugs not in `target` (emitting `REMOVED`), or iterate in deterministic order (all `base` slugs in order, then newly added `target` slugs in order). **Rule:** Iterate `base.getIngredients()` in order (emitting `MODIFIED` if present in `target` and changed, or `REMOVED` if absent in `target`), followed by `target.getIngredients()` not present in `base` (emitting `ADDED`).
     - For a slug present in both `base` (`b`) and `target` (`t`):
       - Compute `QuantityDelta qDelta = UnitNormalisationService.compareQuantities(b.getQuantity(), t.getQuantity())`.
       - `nameChanged = !b.getName().equals(t.getName())`
       - `preparationChanged = !Objects.equals(b.getPreparation(), t.getPreparation())`
       - `optionalChanged = b.isOptional() != t.isOptional()`
       - `anchorChanged = b.isAnchor() != t.isAnchor()`
       - Emit `IngredientDelta` (`MODIFIED`) iff `qDelta.hasQuantityChange() || preparationChanged || optionalChanged || anchorChanged` (note: if `0.15 kg` vs `150 g` has `qDelta.isSemanticallyEqual() == true` and no other semantic field changed, do **not** emit a delta).
  3. **Hybrid Step Matching (`D6`) & Step diffing:**
     - **Pass 1 (`STEP_ID`):** For each `baseStep` and `targetStep` where `baseStep.getId().equals(targetStep.getId())`, pair them with `StepMatchStrategy.STEP_ID` and `matchConfidence = BigDecimal.ONE`.
     - **Pass 2 (`TEXT_SIMILARITY`):** For remaining unmatched `base` steps and unmatched `target` steps:
       - Compute `BigDecimal similarity = normalizedSimilarity(baseStep.getInstruction(), targetStep.getInstruction())` for every candidate pair `(b, t)`.
       - Filter pairs with `similarity.compareTo(SIMILARITY_THRESHOLD) >= 0`.
       - Sort candidate pairs by `similarity` descending, then by `Math.abs(b.getStepNumber() - t.getStepNumber())` ascending, then by `b.getStepNumber()` ascending.
       - Greedily match `(b, t)` if neither `b` nor `t` has been matched yet.
     - **Step delta classification:**
       - Order results cleanly: iterate `target.getSteps()` in `stepNumber` order (emitting matched `MODIFIED`/`REORDERED` or unmatched `ADDED`), and insert unmatched `REMOVED` base steps in their relative position (or after matched/added steps ordered by `baseStep.stepNumber`). To make ordering 100 % deterministic:
         1. Emit all matched pairs and `ADDED` steps ordered by `targetStep.getStepNumber()` ascending.
         2. Emit all unmatched `REMOVED` steps ordered by `baseStep.getStepNumber()` ascending.
       - For a matched pair `(b, t)`:
         - `instructionChanged = !b.getInstruction().equals(t.getInstruction())`
         - `reordered = b.getStepNumber() != t.getStepNumber()`
         - `durationChanged = !Objects.equals(b.getDurationSeconds(), t.getDurationSeconds())`
         - `durationDeltaSeconds = (b.getDurationSeconds() != null && t.getDurationSeconds() != null && durationChanged) ? (t.getDurationSeconds() - b.getDurationSeconds()) : null`
         - `temperatureDelta = TemperatureDelta.compare(b.getTemperature(), t.getTemperature())`
         - `temperatureChanged = (temperatureDelta != null)`
         - If `instructionChanged || durationChanged || temperatureChanged`: emit `StepDelta` with `changeType = StepChangeType.MODIFIED`.
         - Else if `reordered`: emit `StepDelta` with `changeType = StepChangeType.REORDERED`.
         - Else: unchanged (do not emit).
  4. **Metadata diffing:**
     - Compare `base.getMetadata()` and `target.getMetadata()` into `MetadataDelta`.
  5. **Summary & `hasChanges`:**
     - Populate `DiffSummary` counts and set `hasChanges = !ingredientDeltas.isEmpty() || !stepDeltas.isEmpty() || metadataDelta.isHasChanges()`.

---

## 5. Required Test Scenarios

### 5.1 `UnitNormalisationServiceTest`
1. **Same-dimension mass equivalence (`0.15 kg` vs `150 g`):**
   - `areSemanticallyEqual(Quantity.of("0.15", Unit.KILOGRAM), Quantity.of(150, Unit.GRAM))` is `true`.
   - `compareQuantities` returns `semanticallyEqual = true`, `deltaAmount = 0`, `percentageChange = 0`, `comparisonUnit = Unit.GRAM`.
2. **Same-dimension mass change (`0.1 kg` → `150 g` and `100 g` → `150 g`):**
   - `100 g → 150 g`: `deltaAmount = 50`, `comparisonUnit = Unit.GRAM`, `percentageChange = 50`.
   - `0.1 kg → 150 g`: `normalizedBaseAmount = 100`, `normalizedTargetAmount = 150`, `deltaAmount = 50`, `comparisonUnit = Unit.GRAM`, `percentageChange = 50`.
3. **Same-dimension volume conversion (`2 tbsp` vs `30 ml`, `1 cup` → `300 ml`):**
   - `2 tbsp` (`30 ml`) vs `30 ml` is semantically equal.
   - `1 cup` (`240 ml`) → `300 ml` yields `deltaAmount = 60`, `comparisonUnit = Unit.MILLILITER`, `percentageChange = 25`.
4. **Incompatible dimensions & unmeasured (`100 g → 2 tbsp`, `1 clove → 2 slice`, `5 g → to_taste`):**
   - Returns `semanticallyEqual = false`, `dimensionOrUnitIncompatible = true`, `deltaAmount = null`, `percentageChange = null`.
5. **`TemperatureDelta.compare`:**
   - `180 °C → 200 °C` yields `deltaDegreesInTargetUnit = +20`, `unitChanged = false`.
   - `356 °F` (`180 °C`) → `200 °C` yields `deltaDegreesInTargetUnit = +20`, `unitChanged = true`.
   - `180 °C → 180 °C` returns `null`.

### 5.2 `SemanticRecipeDiffServiceTest`
1. **Identical snapshots & unit-equivalent snapshots:**
   - Snapshot with `0.15 kg` Guanciale vs `150 g` Guanciale produces `hasChanges = false`, empty `ingredientDeltas`, empty `stepDeltas`.
2. **Carbonara evolution scenario (`plan.md` §1 & §4):**
   - Base: `100 g` Guanciale, `1 unit` Whole Egg, `3 unit` Egg Yolk, Step 3 at `180 °C` for `480 s`.
   - Target: `150 g` Guanciale (`+50 g`, `+50%`), Whole Egg removed (`REMOVED`), `4 unit` Egg Yolk (`+1 unit`, `+33.3%`), `20 g` Grana Padano added (`ADDED`), Step 3 at `200 °C` (`+20 °C`) for `600 s` (`+120 s`).
   - Verifies exact `DiffSummary`, `IngredientDelta`s, and `StepDelta`s.
3. **Hybrid step matching (`D6`):**
   - Step with changed `StepId` (`step-render-old` → `step-render-new`) but minor text edit (`"Crisp the guanciale over medium-low heat for 8 minutes"` → `"Crisp the guanciale over low heat for 10 minutes"`) is matched via `StepMatchStrategy.TEXT_SIMILARITY` (`confidence >= 0.75`) as `MODIFIED` instead of `REMOVED` + `ADDED`.
   - Completely unrelated new step is classified as `ADDED`.
4. **Step reordering:**
   - Two steps swapping positions (`1 ↔ 2`) without text/time/temp edits produce `StepChangeType.REORDERED` with `reordered = true` and `instructionChanged = false`.
5. **Metadata deltas:**
   - Changing `servings` from `2` to `4` and `difficulty` from `MEDIUM` to `HARD` sets `servingsDelta = 2`, `difficultyChanged = true`, `metadataDelta.isHasChanges() = true`.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply test
```

- [ ] `UnitNormalisationServiceTest` and `SemanticRecipeDiffServiceTest` pass with 100 % branch coverage of the diff engine.
- [ ] `HexagonalArchitectureTest` passes (`domain_is_pure_java` and `modules_are_free_of_cycles`).
- [ ] Zero Error Prone warnings and Spotless check is clean.
