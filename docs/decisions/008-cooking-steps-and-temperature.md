# ADR-008: Cooking Steps, `StepId`, and `Temperature` domain model

- **Status:** Accepted
- **Date:** 2026-10-18
- **Gate:** G1 / G2 (partially resolves D6: step identity in P1)
- **Feature / Phase:** Phase 1 – Feature 3 (Cooking Steps)

## Context

Recipe commits must capture ordered cooking instructions along with structured parameters (duration in seconds for Cook Run timers in Phase 9, and cooking temperature for semantic diffs in Phase 6). Furthermore, when a chef edits the text of a step or reorders steps across iterations, the diff and merge engines (Phases 6–7) need a stable step identifier (`StepId`) alongside the explicit 1-based `stepNumber`.

## Decision

### 1. Domain Model (G1) — `com.gastrogit.kitchen.domain`

`StepId`, `TemperatureUnit`, `Temperature`, and `CookingStep` live in `com.gastrogit.kitchen.domain` so they can be shared across `versioning`, `kitchen` (scaling), and future `cookruns`.

- **`StepId` (`@Value @Builder(toBuilder = true)`):**
  - Wraps a normalised `String value` (`[a-z0-9]+(-[a-z0-9]+)*`, 1–64 chars).
  - Can be constructed from a meaningful token/slug (`StepId.of("render-guanciale")`, `StepId.of("step-1")`) or generated via `StepId.generate()` (random UUID string).
- **`TemperatureUnit` (`enum`):**
  - `CELSIUS("C", -50, 500)`
  - `FAHRENHEIT("F", -58, 932)`
- **`Temperature` (`@Value @Builder(toBuilder = true)`):**
  - `int degrees` — integer degrees validated within the unit's culinary bounds (`-50..500 °C` or `-58..932 °F`).
  - `TemperatureUnit unit` — non-null.
  - `toCanonicalString()` returns `<degrees>:<unit.code>` (e.g. `"180:C"`, `"-18:C"`, `"350:F"`).
- **`CookingStep` (`@Value @Builder(toBuilder = true)`):**
  - `StepId id` — required stable identifier.
  - `int stepNumber` — required explicit 1-based step position (`>= 1`).
  - `String instruction` — required text instruction (trimmed, internal whitespace collapsed, 1–2000 chars).
  - `Integer durationSeconds` — optional duration in seconds (nullable; when present, `1..604_800` seconds, i.e. up to 7 days).
  - `Temperature temperature` — optional target temperature (nullable).
- **Exceptions (`com.gastrogit.kitchen.domain.exception`):**
  - `InvalidCookingStepException` (extends `RuntimeException`).

### 2. Invariants & Behaviour (G2)

1. **`id` validation:** Must not be `null`. `StepId` input is trimmed and lowercased (`Locale.ROOT`); must match `[a-z0-9]+(-[a-z0-9]+)*` and have length `1..64`.
2. **`stepNumber` validation:** Must be `>= 1` (`1`-based). *(Contiguous numbering `1..N` across all steps of a recipe is enforced by `RecipeSnapshot` in Feature 4.)*
3. **`instruction` validation:** Must not be `null` or blank; after trimming and collapsing internal whitespace (`\s+` → `" "`), length must be `1..2000` characters and must not contain `"|"`.
4. **`durationSeconds` validation:** Nullable. When non-null, must satisfy `1 <= durationSeconds <= 604_800` (7 days in seconds).
5. **`temperature` validation:** Nullable. When non-null, `unit` must not be `null` and `degrees` must fall within `[unit.minDegrees, unit.maxDegrees]`.
6. **Canonical representation (`toCanonicalString()`):**
   - Includes `stepNumber` and `id` alongside content:
     `<stepNumber>|<id.value>|<instruction>|<durationSeconds-or-empty>|<temperature.toCanonicalString()-or-empty>`
   - Example: `"1|render-guanciale|Crisp the guanciale over medium-low heat|480|"`
   - Example with temperature: `"3|bake|Bake until golden brown|1200|200:C"`

### 3. Concrete Examples

- **Given** `stepNumber = 1`, `id = StepId.of("boil-pasta")`, `instruction = "Boil spaghetti in salted water"`, `durationSeconds = 540`, `temperature = Temperature.celsius(100)` **when** built **then** `toCanonicalString()` is `"1|boil-pasta|Boil spaghetti in salted water|540|100:C"`.
- **Given** `stepNumber = 2`, `id = StepId.of("emulsify")`, `instruction = "Toss pasta off the heat with egg and pecorino paste"`, `durationSeconds = null`, `temperature = null` **when** built **then** `toCanonicalString()` is `"2|emulsify|Toss pasta off the heat with egg and pecorino paste||"`.
- **Given** `stepNumber = 0`, `durationSeconds = 0`, `temperature = Temperature.celsius(600)`, or blank `instruction` **when** built **then** `InvalidCookingStepException` is thrown.

## Alternatives considered

- **Implicit list position only (no `stepNumber` field):** rejected because explicit 1-based `stepNumber` on `CookingStep` makes each step self-describing in logs, diffs, and API/domain payloads.
- **Excluding `StepId` from `toCanonicalString()`:** rejected because keeping `StepId` in the canonical snapshot ensures two commits that re-identify steps produce distinct hashes and keeps step identity verifiable.

## Consequences

- `CookingStep` is self-contained with both stable identity (`id`) and explicit sequence (`stepNumber`).
- `RecipeSnapshot` (Feature 4) will enforce unique `StepId`s and contiguous `stepNumber`s (`1..N`).
