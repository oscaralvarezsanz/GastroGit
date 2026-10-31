# Domain Components Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the GastroGit domain components and presentation models conforming to ADR-017, ADR-006, ADR-007, ADR-008, ADR-011, and ADR-012, complete with unit/widget tests, golden tests across light and dark themes (and en/es locales), and Widgetbook interactive use cases with Carbonara showcase data.

**Architecture:** Immutable plain view models (freezed) in `app/lib/design_system/domain/models/`, formatters in `app/lib/design_system/domain/formatters/`, and domain widgets in `app/lib/design_system/domain/`. Widgets consume view models and design tokens (`context.tokens`, `context.colors`, `context.text`) without API dependencies. Interactive use cases and golden snapshots verify visual layout, contrast, and accessibility.

**Tech Stack:** Flutter 3.37 / Dart 3.10, `freezed`, `freezed_annotation`, `intl`, `flutter_test`, `alchemist`, `widgetbook`, `widgetbook_annotation`, `build_runner`.

**Spec:** `docs/tasks/phase-3/06-domain-components.md`

## Global Constraints

- UI models live in `lib/design_system/domain/models/` as freezed classes, independent of `gastrogit_api`.
- Quantity formatting is presentation only: authored units are preserved (never converted), amounts use locale decimal separator via `intl`, up to 3 decimals with trailing zeros stripped, and non-breaking space (`\u00A0`) separating amount and unit.
- Monospace (`tokens.mono`) is reserved for technical tokens: hashes, branch names, and `owner/slug` addresses.
- Colour is never the only signal: lane colours always accompany the branch name; anchor and optional indicators have both an icon and semantic/text labels.
- Tap targets maintain >= 48x48 dp hit area; accessibility labels and contrast adhere to WCAG AA guidelines (`textContrastGuideline`).

## Review Focus

1. **Locale-aware decimal and plural formatting:** `QuantityFormatter` must format amounts according to locale (e.g. `0.15 kg` in EN vs `0,15 kg` in ES; `1 cup` vs `2 cups` / `2 tazas`) and cleanly handle `null` amount with `to_taste`.
2. **CommitHash clipboard copy and semantics:** `CommitHash` must copy the full 64-character hash (not just the truncated prefix) and announce spaced characters ("commit a 3 f 8 a 8 0") with double-tap hint.
3. **StepCard meta row visibility:** When both `durationSeconds` and `temperature` are null, the meta row container must not be rendered at all.
4. **BranchPill contrast:** Selected branch pills across all 6 lane colors must pass `textContrastGuideline` by computing a high-contrast on-lane foreground color.
5. **Deleted chef fallback:** A null author or handle in `ChefChip` must safely render the localized "Deleted chef" fallback without null pointer errors.

---

### Task 1: Domain L10n Strings & View Models

**Files:**
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`
- Create: `app/lib/design_system/domain/models/quantity_view.dart`
- Create: `app/lib/design_system/domain/models/temperature_view.dart`
- Create: `app/lib/design_system/domain/models/ingredient_view.dart`
- Create: `app/lib/design_system/domain/models/step_view.dart`
- Create: `app/lib/design_system/domain/models/commit_view.dart`
- Create: `app/lib/design_system/domain/models/branch_view.dart`
- Test: `app/test/design_system/domain/models/domain_models_test.dart`

**Interfaces:**
- Consumes: `freezed_annotation`.
- Produces: `QuantityView`, `TemperatureUnitView`, `TemperatureView`, `IngredientView`, `StepView`, `CommitView`, `BranchView`.

- [ ] **Step 1: Add domain localization keys to ARB files**
  Add keys for domain components:
  - `labelAnchorIngredient`: "Anchor ingredient" / "Ingrediente ancla"
  - `labelOptional`: "optional" / "opcional"
  - `labelDefault`: "default" / "por defecto"
  - `deletedChef`: "Deleted chef" / "Chef eliminado"
  - `visibilityPublic`: "Public" / "Público"
  - `visibilityPrivate`: "Private" / "Privado"
  - `relativeTimeJustNow`: "just now" / "ahora mismo"
  - `relativeTimeMinutesAgo`: "{minutes} min ago" / "hace {minutes} min"
  - `relativeTimeHoursAgo`: "{hours, plural, one{1 h ago} other{{hours} h ago}}" / "{hours, plural, one{hace 1 h} other{hace {hours} h}}"
  - `relativeTimeYesterday`: "yesterday" / "ayer"
  - `unitSeconds`: "s" / "s"
  - `unitMinutes`: "min" / "min"
  - `unitHours`: "h" / "h"
  - `semanticsDoubleTapToCopy`: "double tap to copy" / "toca dos veces para copiar"
  - `semanticsCommitHash`: "commit {spacedHash}" / "commit {spacedHash}"
  Run: `cd app; flutter gen-l10n`

- [ ] **Step 2: Write unit test for domain view models**
  In `app/test/design_system/domain/models/domain_models_test.dart`:
  - Test instantiating each model with defaults (`optional: false`, `anchor: false`, `isMerge: false`, `isDefault: false`, `laneIndex: 0`).
  - Test value equality and `copyWith`.
  Expected: FAIL (types do not exist).

- [ ] **Step 3: Implement freezed domain view models**
  Create the 6 view model files under `app/lib/design_system/domain/models/`.
  Run build_runner: `cd app; dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 4: Verify tests pass**
  Run: `cd app; flutter test test/design_system/domain/models/domain_models_test.dart`
  Expected: PASS.

- [ ] **Step 5: Commit**
  ```bash
  git add app/lib/core/l10n/ app/lib/design_system/domain/models/ app/test/design_system/domain/models/
  git commit -m "feat(design_system): add domain l10n keys and freezed domain view models"
  ```

---

### Task 2: Domain Formatters (`QuantityFormatter`, `DurationFormatter`, `RelativeTimeFormatter`)

**Files:**
- Create: `app/lib/design_system/domain/formatters/quantity_formatter.dart`
- Create: `app/lib/design_system/domain/formatters/duration_formatter.dart`
- Create: `app/lib/design_system/domain/formatters/relative_time_formatter.dart`
- Test: `app/test/design_system/domain/formatters/quantity_formatter_test.dart`
- Test: `app/test/design_system/domain/formatters/duration_formatter_test.dart`
- Test: `app/test/design_system/domain/formatters/relative_time_formatter_test.dart`

**Interfaces:**
- Consumes: `QuantityView`, `AppLocalizations`, `intl`.
- Produces: `QuantityFormatter.format(QuantityView quantity, AppLocalizations l10n, Locale locale)`, `DurationFormatter.format(int durationSeconds, AppLocalizations l10n)`, `RelativeTimeFormatter.format(DateTime dateTime, AppLocalizations l10n, Locale locale, {DateTime Function()? clock})`.

- [ ] **Step 1: Write table-driven tests for formatters**
  In `quantity_formatter_test.dart`:
  - Test en + es for: `320 g`, `0.15 kg` / `0,15 kg` (from `0.150`), `1.0 cup` -> `1 cup` / `1 taza`, `2 cup` -> `2 cups` / `2 tazas`, `unit` 3 -> `×3`, `pc` 2 -> `2 pcs` / `2 uds`, `to_taste` (with null or value) -> `to taste` / `al gusto`, unknown code `100 oz` -> `100 oz` (with warning log).
  In `duration_formatter_test.dart`:
  - `45` -> `45 s`, `90` -> `1 min 30 s`, `600` -> `10 min`, `3600` -> `1 h`, `5400` -> `1 h 30 min`.
  In `relative_time_formatter_test.dart`:
  - Injected fixed clock `2026-10-30T12:00:00Z`:
    - 30s ago -> "just now" / "ahora mismo"
    - 5m ago -> "5 min ago" / "hace 5 min"
    - 2h ago -> "2 h ago" / "hace 2 h"
    - 24h ago (yesterday) -> "yesterday" / "ayer"
    - 14 days ago -> localised date (e.g. "16 Oct" / "16 oct")
  Expected: FAIL (formatters do not exist).

- [ ] **Step 2: Implement formatters**
  Implement `QuantityFormatter`, `DurationFormatter`, and `RelativeTimeFormatter` with clean formatting logic, logging for unknown units, non-breaking spaces `\u00A0`, and clock injection.

- [ ] **Step 3: Run tests to verify they pass**
  Run: `cd app; flutter test test/design_system/domain/formatters/`
  Expected: PASS.

- [ ] **Step 4: Commit**
  ```bash
  git add app/lib/design_system/domain/formatters/ app/test/design_system/domain/formatters/
  git commit -m "feat(design_system): add quantity, duration, and relative time formatters"
  ```

---

### Task 3: QuantityChip & IngredientRow

**Files:**
- Create: `app/lib/design_system/domain/quantity_chip.dart`
- Create: `app/lib/design_system/domain/ingredient_row.dart`
- Test: `app/test/design_system/domain/quantity_chip_test.dart`
- Test: `app/test/design_system/domain/ingredient_row_test.dart`

**Interfaces:**
- Consumes: `QuantityView`, `IngredientView`, `QuantityFormatter`, `GastroTokens`, `GgChip`.
- Produces: `enum QuantityEmphasis { normal, strong }`, `class QuantityChip extends StatelessWidget`, `class IngredientRow extends StatelessWidget`.

- [ ] **Step 1: Write widget tests for `QuantityChip` and `IngredientRow`**
  In `quantity_chip_test.dart`:
  - Renders formatted quantity with tabular figures style.
  - Has min width 56 and pill radius `sm`.
  - `to_taste` renders italic muted style.
  - Strong emphasis styling vs normal emphasis.
  In `ingredient_row_test.dart`:
  - Renders `QuantityChip`, ingredient name, and optional preparation note on second line.
  - Anchor ingredient renders Saffron `anchor` icon and semantics label containing "anchor ingredient" / "ingrediente ancla".
  - Optional ingredient renders `GgChip` with "optional" label.
  - Row has min height 48.
  - `onTap` callback fires when tapped.
  Expected: FAIL.

- [ ] **Step 2: Implement `QuantityChip` and `IngredientRow`**
  Build widgets using tokens (`context.tokens`, `context.colors`, `context.text`), `GgChip`, and semantics.

- [ ] **Step 3: Verify tests pass**
  Run: `cd app; flutter test test/design_system/domain/quantity_chip_test.dart test/design_system/domain/ingredient_row_test.dart`
  Expected: PASS.

- [ ] **Step 4: Commit**
  ```bash
  git add app/lib/design_system/domain/quantity_chip.dart app/lib/design_system/domain/ingredient_row.dart app/test/design_system/domain/quantity_chip_test.dart app/test/design_system/domain/ingredient_row_test.dart
  git commit -m "feat(design_system): implement QuantityChip and IngredientRow"
  ```

---

### Task 4: StepCard

**Files:**
- Create: `app/lib/design_system/domain/step_card.dart`
- Test: `app/test/design_system/domain/step_card_test.dart`

**Interfaces:**
- Consumes: `StepView`, `DurationFormatter`, `GastroTokens`.
- Produces: `class StepCard extends StatelessWidget`.

- [ ] **Step 1: Write widget tests for `StepCard`**
  In `step_card_test.dart`:
  - Renders step number in 32 px Fraunces numeral circle (`primaryContainer`).
  - Instruction displayed in `bodyLarge`.
  - When duration and temperature are present, meta row displays timer and thermostat icons with formatted duration and temperature (`180 °C`).
  - When both duration and temperature are null, meta row is completely hidden.
  - Selected state styling and `onTap` callback triggering.
  Expected: FAIL.

- [ ] **Step 2: Implement `StepCard`**
  Build `StepCard` widget with card container, Fraunces number badge, instruction text, and conditional meta row.

- [ ] **Step 3: Verify tests pass**
  Run: `cd app; flutter test test/design_system/domain/step_card_test.dart`
  Expected: PASS.

- [ ] **Step 4: Commit**
  ```bash
  git add app/lib/design_system/domain/step_card.dart app/test/design_system/domain/step_card_test.dart
  git commit -m "feat(design_system): implement StepCard"
  ```

---

### Task 5: CommitHash & BranchPill

**Files:**
- Create: `app/lib/design_system/domain/commit_hash.dart`
- Create: `app/lib/design_system/domain/branch_pill.dart`
- Test: `app/test/design_system/domain/commit_hash_test.dart`
- Test: `app/test/design_system/domain/branch_pill_test.dart`

**Interfaces:**
- Consumes: `BranchView`, `GastroTokens`, `GastroColors`, `GastroContrast`, `showGgSnackbar`.
- Produces: `class CommitHash extends StatelessWidget`, `class BranchPill extends StatelessWidget`.

- [ ] **Step 1: Write widget tests for `CommitHash` and `BranchPill`**
  In `commit_hash_test.dart`:
  - Displays truncated hash (default length 7) in monospace (`tokens.mono`).
  - Tap copies the FULL 64-char hash to `Clipboard` and shows "Copied" snackbar.
  - Semantics has spaced characters ("commit a 3 f 8 a 8 0") and "double tap to copy" hint.
  In `branch_pill_test.dart`:
  - Renders branch icon, mono branch name, and 2px lane-coloured border with lane-tinted background.
  - Default branch renders small "default" badge.
  - Selected state fills background with lane colour and uses an accessible on-colour passing `textContrastGuideline` across all 6 lane colours.
  - `onTap` callback fires when clicked.
  Expected: FAIL.

- [ ] **Step 2: Implement `CommitHash` and `BranchPill`**
  Implement `CommitHash` with clipboard integration, snackbar feedback, and accessibility semantics.
  Implement `BranchPill` with lane border/background calculation, high-contrast text resolution, and branch glyph.

- [ ] **Step 3: Verify tests pass**
  Run: `cd app; flutter test test/design_system/domain/commit_hash_test.dart test/design_system/domain/branch_pill_test.dart`
  Expected: PASS.

- [ ] **Step 4: Commit**
  ```bash
  git add app/lib/design_system/domain/commit_hash.dart app/lib/design_system/domain/branch_pill.dart app/test/design_system/domain/commit_hash_test.dart app/test/design_system/domain/branch_pill_test.dart
  git commit -m "feat(design_system): implement CommitHash and BranchPill"
  ```

---

### Task 6: CommitNode, RecipeAddress, ChefChip & VisibilityBadge

**Files:**
- Create: `app/lib/design_system/domain/commit_node.dart`
- Create: `app/lib/design_system/domain/recipe_address.dart`
- Create: `app/lib/design_system/domain/chef_chip.dart`
- Create: `app/lib/design_system/domain/visibility_badge.dart`
- Test: `app/test/design_system/domain/commit_node_test.dart`
- Test: `app/test/design_system/domain/recipe_address_test.dart`
- Test: `app/test/design_system/domain/chef_chip_test.dart`
- Test: `app/test/design_system/domain/visibility_badge_test.dart`

**Interfaces:**
- Consumes: `CommitView`, `BranchView`, `CommitHash`, `BranchPill`, `GgAvatar`, `RelativeTimeFormatter`, `GastroTokens`.
- Produces: `class CommitNode extends StatelessWidget`, `class RecipeAddress extends StatelessWidget`, `class ChefChip extends StatelessWidget`, `class VisibilityBadge extends StatelessWidget`.

- [ ] **Step 1: Write widget tests**
  In `commit_node_test.dart`:
  - Renders 16 px lane-coloured dot (filled for head, double ring for merge, simple dot for regular), connector lines (`showTopLine`, `showBottomLine`).
  - Right: message (max 2 lines), meta row (`CommitHash`, `@author`, relative time), and branch pills.
  - `onTap` fires when tapped.
  In `recipe_address_test.dart`:
  - Renders `ownerHandle/slug` in monospace.
  - `onOwnerTap` is tappable when provided.
  - Middle ellipsis or overflow handling for long slugs.
  In `chef_chip_test.dart`:
  - Displays `GgAvatar` 32 and display name (or `@handle`).
  - Deleted chef (null handle or author) displays neutral avatar and "Deleted chef" / "Chef eliminado".
  - `onTap` fires when tapped.
  In `visibility_badge_test.dart`:
  - `isPublic: true` renders `public` icon and "Public" in Basil container.
  - `isPublic: false` renders `lock` icon and "Private" in surfaceVariant.
  Expected: FAIL.

- [ ] **Step 2: Implement components**
  Implement `CommitNode`, `RecipeAddress`, `ChefChip`, and `VisibilityBadge`.
  Export all domain models, formatters, and widgets from `app/lib/design_system/design_system.dart`.

- [ ] **Step 3: Verify tests pass**
  Run: `cd app; flutter test test/design_system/domain/`
  Expected: PASS.

- [ ] **Step 4: Commit**
  ```bash
  git add app/lib/design_system/domain/ app/lib/design_system/design_system.dart app/test/design_system/domain/
  git commit -m "feat(design_system): implement CommitNode, RecipeAddress, ChefChip, and VisibilityBadge"
  ```

---

### Task 7: Carbonara Fixtures, Golden Tests & Widgetbook Use Cases

**Files:**
- Create: `app/widgetbook/lib/fixtures/carbonara_fixtures.dart`
- Create: `app/widgetbook/lib/domain/domain_use_cases.dart`
- Create: `app/test/goldens/design_system/domain/domain_golden_test.dart`
- Modify: `app/widgetbook/lib/main.directories.g.dart` (generated)

**Interfaces:**
- Consumes: Carbonara seeder fixtures, all domain widgets and models, `gastroGoldenGroup`.
- Produces: Carbonara showcase fixtures, Widgetbook use cases under `[Domain]`, and multi-theme golden test snapshots.

- [ ] **Step 1: Create Carbonara fixtures**
  Implement `app/widgetbook/lib/fixtures/carbonara_fixtures.dart` mirroring Phase 2 seeder:
  - Ingredients: Spaghetti (anchor, 320 g), Guanciale (150 g, cut into strips), Pecorino Romano (50 g), Egg yolk (×4), Black pepper (to taste), optional Grana Padano (20 g).
  - 3 Steps with durations and temperatures.
  - 4 Commits (c1..c4 with seeder messages, merge commit, head commit).
  - 3 Branches (`main` default lane 0, `exp/more-pepper` lane 1, `exp/grana-padano-40` lane 2).

- [ ] **Step 2: Write Golden Tests**
  In `app/test/goldens/design_system/domain/domain_golden_test.dart`:
  - `QuantityChip` across all unit families.
  - `IngredientRow` (anchor, optional, with preparation).
  - `StepCard` (all meta combinations: duration only, temp only, both, none).
  - `CommitNode` (normal, head, merge, with branch pills).
  - `BranchPill` (6 lanes, default, selected).
  - `RecipeAddress` (short + overflow).
  - `ChefChip` (normal, deleted).
  - `VisibilityBadge` (public, private).
  Run: `cd app; flutter test test/goldens/design_system/domain/domain_golden_test.dart --update-goldens`

- [ ] **Step 3: Implement Widgetbook use cases**
  In `app/widgetbook/lib/domain/domain_use_cases.dart`:
  - Interactive use cases for each domain component with Knobs.
  - Composite "Carbonara" showcase use case (ingredient list + steps + 4 commit nodes).
  Run build_runner in widgetbook: `cd app/widgetbook; dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 4: Run full verification checklist**
  Run:
  - `cd app; flutter analyze`
  - `cd app; flutter test --exclude-tags golden`
  - `cd app; flutter test --tags golden`
  - `cd app/widgetbook; flutter analyze`
  Verify all tests pass and analysis is clean with zero warnings.

- [ ] **Step 5: Commit**
  ```bash
  git add app/widgetbook/ app/test/goldens/design_system/domain/
  git commit -m "feat(design_system): add Carbonara fixtures, golden tests, and Widgetbook domain use cases"
  ```
