# ADR-006: Quantities & Units domain model and behaviour

- **Status:** Accepted
- **Date:** 2026-10-18
- **Gate:** G1 / G2
- **Feature / Phase:** Phase 1 – Feature 1 (Quantities & Units)

## Context

Recipes require a precise, immutable representation of ingredient quantities across culinary measurement systems (mass, volume, count, and unmeasured expressions like "to taste"). Because commits are content-addressed via SHA-256 (Feature 4), quantities must also have a deterministic canonical string representation and strict equality semantics without floating-point drift.

## Decision

### 1. Domain Model (G1) — `com.gastrogit.kitchen.domain`

- **`Dimension` (`enum`):**
  - `MASS` (`requiresAmount = true`)
  - `VOLUME` (`requiresAmount = true`)
  - `COUNT` (`requiresAmount = true`)
  - `NONE` (`requiresAmount = false`)
- **`Unit` (`enum`):**
  - **Mass** (base `GRAM`): `MILLIGRAM` (`"mg"`, `0.001`), `GRAM` (`"g"`, `1`), `KILOGRAM` (`"kg"`, `1000`).
  - **Volume** (base `MILLILITER`): `MILLILITER` (`"ml"`, `1`), `CENTILITER` (`"cl"`, `10`), `DECILITER` (`"dl"`, `100`), `LITER` (`"l"`, `1000`), `TEASPOON` (`"tsp"`, `5`), `TABLESPOON` (`"tbsp"`, `15`), `CUP` (`"cup"`, `240`).
  - **Count** (base `UNIT`): `UNIT` (`"unit"`, `1`), `PIECE` (`"pc"`, `1`), `CLOVE` (`"clove"`, `1`), `SLICE` (`"slice"`, `1`), `PINCH` (`"pinch"`, `1`).
  - **Unmeasured (`NONE`)**: `TO_TASTE` (`"to_taste"`, `null` factor).
  - Imperial units (`oz`, `lb`, `fl_oz`) are out of scope for the MVP.
- **`Quantity` (`sealed interface`):**
  - Permits two Lombok `@Value @Builder(toBuilder = true)` implementations (aligned with [ADR-004](004-domain-model-style-lombok.md)):
    1. `MeasuredQuantity`: holds `BigDecimal amount` and `Unit unit`.
    2. `UnmeasuredQuantity`: holds `Unit unit`.
  - Provides static factory helpers (`Quantity.of(BigDecimal, Unit)`, `Quantity.of(long, Unit)`, `Quantity.toTaste()`) and `String toCanonicalString()`.
- **Exceptions (`com.gastrogit.kitchen.domain.exception`):**
  - `InvalidQuantityException` (extends `RuntimeException`).

### 2. Invariants & Behaviour (G2)

1. **Non-null unit:** `unit` must never be `null` in any `Quantity`.
2. **Dimension / implementation match:**
   - `MeasuredQuantity` only accepts a `Unit` whose `requiresAmount()` is `true` (`MASS`, `VOLUME`, `COUNT`).
   - `UnmeasuredQuantity` only accepts a `Unit` whose `requiresAmount()` is `false` (`NONE`, i.e. `TO_TASTE`).
3. **Amount validation & normalisation (`MeasuredQuantity`):**
   - `amount` must not be `null` and must be strictly positive (`amount.compareTo(BigDecimal.ZERO) > 0`).
   - Trailing fractional zeros are stripped on construction (`stripTrailingZeros()`, clamping negative scales back to `0` so `150`, `150.0`, and `150.00` all normalise to `BigDecimal("150")` with `scale = 0`, guaranteeing `@Value` `.equals()` and `.hashCode()` consistency).
   - After stripping trailing zeros, `scale()` must be at most `3`. Any amount with more than 3 decimal places (e.g. `0.1234`) is rejected with `InvalidQuantityException`.
4. **Canonical representation (`toCanonicalString()`):**
   - `MeasuredQuantity`: `<amount.toPlainString()>:<unit.code()>` (e.g. `"150:g"`, `"0.15:kg"`, `"4:unit"`).
   - `UnmeasuredQuantity`: `<unit.code()>` (e.g. `"to_taste"`).
   - Authored units are preserved in snapshots and commit hashes (`"0.15:kg"` != `"150:g"` at the hash level). Semantic equivalence across compatible units (`0.15 kg ≡ 150 g`) is deferred to Phase 6 (Semantic Diff).

### 3. Concrete Examples

- **Given** `Quantity.of(new BigDecimal("150.00"), Unit.GRAM)` **when** constructed **then** it returns a `MeasuredQuantity` with `amount = 150` (`scale = 0`), equals `Quantity.of(150, Unit.GRAM)`, and `toCanonicalString()` returns `"150:g"`.
- **Given** `Quantity.of(new BigDecimal("0.15"), Unit.KILOGRAM)` **when** constructed **then** `toCanonicalString()` returns `"0.15:kg"`.
- **Given** `Quantity.toTaste()` **when** constructed **then** it returns an `UnmeasuredQuantity(Unit.TO_TASTE)` and `toCanonicalString()` returns `"to_taste"`.
- **Given** `MeasuredQuantity` with `amount = 0`, `-5`, `0.1234`, or `unit = Unit.TO_TASTE` **when** constructed **then** `InvalidQuantityException` is thrown.
- **Given** `UnmeasuredQuantity` with `unit = Unit.GRAM` **when** constructed **then** `InvalidQuantityException` is thrown.

## Alternatives considered

- **Single `Quantity` class with nullable `amount`:** simpler class hierarchy, but forces callers to null-check `getAmount()` and weakens compile-time exhaustiveness compared to a `sealed interface` with Java 21 pattern matching.
- **Normalising to base unit on construction (`0.15 kg` → `150 g`):** loses the chef's authored presentation unit (`0.15 kg` vs `150 g`, `2 tbsp` vs `30 ml`).
- **Auto-rounding > 3 decimals on construction:** hides precision loss silently; strict rejection forces scaling/UI layers to round explicitly.

## Consequences

- Java 21 `switch (quantity)` pattern matching is exhaustive over `MeasuredQuantity` and `UnmeasuredQuantity` without a `default` branch.
- `MeasuredQuantity` guarantees `equals`/`hashCode` equivalence across `BigDecimal` scales (`150` vs `150.00`).
- `Unit` carries `scaleFactorToBase` from day one, enabling Phase 6 unit normalisation and Phase 8 scaling without breaking changes.
