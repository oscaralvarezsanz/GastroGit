# Foundation & State Components Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the brand-styled, generic foundation and state components (`Gg` prefix) for GastroGit conforming to ADR-017, complete with unit/widget tests, golden tests across light and dark themes, and Widgetbook interactive use cases.

**Architecture:** Pure stateless and data-agnostic UI widgets wrapping Material 3 in `app/lib/design_system/components/`. All styling is strictly derived from design tokens (`context.tokens`, `Theme.of(context).colorScheme`, `Theme.of(context).textTheme`) without color literals. Every component is covered by widget tests in `app/test/design_system/components/`, golden snapshots via `gastroGoldenGroup` in `app/test/goldens/design_system/components/`, and interactive use cases in `app/widgetbook/`.

**Tech Stack:** Flutter 3.37 / Dart 3.10, `flutter_test`, `alchemist`, `flutter_svg`, `widgetbook`, `widgetbook_annotation`, `build_runner`.

**Spec:** `docs/tasks/phase-3/05-foundation-and-state-components.md`

## Global Constraints

- Components are **stateless and data-agnostic**: no Riverpod, no API models, no `AppFailure`.
- Visual values come strictly from tokens: zero color literals (`Color(0x...)`, `Colors.*`) outside `lib/design_system/tokens/`.
- Accessibility: interactive elements maintain ≥ 48 × 48 dp hit area; icon buttons require non-empty `semanticLabel`; loading elements declare `Semantics(liveRegion: true)`.
- Reduce-motion: shimmer animations and transitions inspect `MediaQuery.disableAnimationsOf(context)` / `GastroMotion.of(context)` and remain static when reduced motion is requested.
- Localization: read `AppLocalizations` for built-in text ("Retry", "Loading", "Show password", "Hide password", "Clear").
- Widgetbook use cases live in `app/widgetbook/lib/foundations/` and `app/widgetbook/lib/states/` and use `@widgetbook.UseCase`.

## Review Focus

1. **Tap targets and semantic labels on buttons:** Icon-only buttons must reject compilation or fail asserts without a `semanticLabel`, and buttons must guarantee 48x48 hit targets even on compact layout constraints.
2. **Loading state interactions:** When `isLoading: true` on `GgButton`, taps must be suppressed and button dimensions preserved without layout shifts or jumpy re-renders.
3. **Password obscure toggle accessibility:** Toggling `GgTextField` password visibility must synchronously toggle the semantics label between Show and Hide so screen readers announce the changed state.
4. **Reduced motion shimmer ticker:** `GgSkeleton` must not start or run continuous animation tickers when `disableAnimations: true`, avoiding CPU drain and battery impact on accessibility-configured devices.
5. **Debounce handling on SearchField:** `GgSearchField` must discard trailing keystrokes within 300 ms, firing `onChanged` exactly once for rapid typing bursts, and clearing text immediately on `onClear`.

---

### Task 1: Tone Enum, Illustration System & L10n Strings

**Files:**
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`
- Create: `app/lib/design_system/components/gg_tone.dart`
- Create: `app/lib/design_system/components/illustrations/gg_illustration.dart`
- Create: `app/test/design_system/components/illustrations/gg_illustration_test.dart`
- Create: `app/test/goldens/design_system/components/illustrations_golden_test.dart`
- Create: `app/widgetbook/lib/foundations/illustration_use_case.dart`

**Interfaces:**
- Consumes: `BrandAssets` (`assets/illustrations/*.svg`), `AppLocalizations`.
- Produces: `enum GgTone { neutral, info, success, warning, error }`, `enum GgIllustrationType { welcome, emptyRecipes, emptySearch, offline, error, notFound }`, `class GgIllustration extends StatelessWidget`.

- [ ] **Step 1: Add missing foundation l10n strings to ARB files**
  Add keys `showPassword`, `hidePassword`, `actionClear`, `loading` to both `app/lib/core/l10n/arb/app_en.arb` and `app/lib/core/l10n/arb/app_es.arb`.
  Run: `cd app; flutter gen-l10n`
  Verify generated localization getters exist in `AppLocalizations`.

- [ ] **Step 2: Write failing unit test for `GgTone` and `GgIllustration`**
  In `app/test/design_system/components/illustrations/gg_illustration_test.dart`:
  - Test mapping of every `GgIllustrationType` to its SVG path in `BrandAssets`.
  - Test `GgIllustration` defaults to `onSurface` color filter and respects custom width/height.
  Expected: FAIL (types do not exist yet).

- [ ] **Step 3: Implement `GgTone` and `GgIllustration`**
  Implement `app/lib/design_system/components/gg_tone.dart` with tone helpers (container color, on-container color, icon).
  Implement `app/lib/design_system/components/illustrations/gg_illustration.dart` using `flutter_svg.SvgPicture.asset`.

- [ ] **Step 4: Run unit tests to verify they pass**
  Run: `cd app; flutter test test/design_system/components/illustrations/`
  Expected: PASS.

- [ ] **Step 5: Add golden tests and Widgetbook use case**
  Create `app/test/goldens/design_system/components/illustrations_golden_test.dart` using `gastroGoldenGroup`.
  Create `app/widgetbook/lib/foundations/illustration_use_case.dart`.
  Run: `cd app; flutter test test/goldens/design_system/components/illustrations_golden_test.dart --tags golden`

- [ ] **Step 6: Commit**
  ```bash
  git add app/lib/core/l10n/ app/lib/design_system/components/gg_tone.dart app/lib/design_system/components/illustrations/ app/test/design_system/components/illustrations/ app/test/goldens/design_system/components/illustrations_golden_test.dart app/widgetbook/lib/foundations/illustration_use_case.dart
  git commit -m "feat(design_system): add GgTone and GgIllustration with tests and use cases"
  ```

---

### Task 2: Action Components (`GgButton` & `GgIconButton`)

**Files:**
- Create: `app/lib/design_system/components/buttons/gg_button.dart`
- Create: `app/lib/design_system/components/buttons/gg_icon_button.dart`
- Create: `app/test/design_system/components/buttons/gg_button_test.dart`
- Create: `app/test/design_system/components/buttons/gg_icon_button_test.dart`
- Create: `app/test/goldens/design_system/components/buttons_golden_test.dart`
- Create: `app/widgetbook/lib/foundations/button_use_case.dart`
- Create: `app/widgetbook/lib/foundations/icon_button_use_case.dart`

**Interfaces:**
- Consumes: `GastroTokens`, `AppLocalizations`.
- Produces: `enum GgButtonVariant { primary, secondary, tonal, ghost, destructive }`, `enum GgButtonSize { m, l }`, `class GgButton`, `enum GgIconButtonVariant { standard, filled, tonal, outlined }`, `class GgIconButton`.

- [ ] **Step 1: Write failing tests for `GgButton` and `GgIconButton`**
  In `app/test/design_system/components/buttons/gg_button_test.dart`:
  - `onPressed` fires on tap.
  - `isLoading: true` displays spinner, suppresses taps, exposes "Loading" semantics, maintains width.
  - Disabled state when `onPressed == null` (38% opacity).
  - Primary uses `colorScheme.primary`, Destructive uses `colorScheme.error`.
  In `app/test/design_system/components/buttons/gg_icon_button_test.dart`:
  - Enforces ≥ 48 dp hit target (`meetsGuideline(androidTapTargetGuideline)`).
  - Semantic label is exposed to semantics tree.
  Expected: FAIL.

- [ ] **Step 2: Implement `GgButton`**
  Implement in `app/lib/design_system/components/buttons/gg_button.dart`:
  - Sizes: `m` (48 dp), `l` (56 dp).
  - Variants: `primary` (FilledButton Tomato), `secondary` (OutlinedButton), `tonal` (FilledButton.tonal primaryContainer), `ghost` (TextButton), `destructive` (FilledButton error/Beet).
  - Expand option for full-width.
  - Focus ring: 2 px primary outline offset 2 px.

- [ ] **Step 3: Implement `GgIconButton`**
  Implement in `app/lib/design_system/components/buttons/gg_icon_button.dart`:
  - Requires non-null `semanticLabel`.
  - Tooltip defaults to `semanticLabel`.
  - Hit area 48x48 minimum, 24 dp icon.

- [ ] **Step 4: Run unit tests to verify they pass**
  Run: `cd app; flutter test test/design_system/components/buttons/`
  Expected: PASS.

- [ ] **Step 5: Add golden tests and Widgetbook use cases**
  Add `app/test/goldens/design_system/components/buttons_golden_test.dart` testing variants × sizes × {enabled, disabled, loading}.
  Add `app/widgetbook/lib/foundations/button_use_case.dart` and `app/widgetbook/lib/foundations/icon_button_use_case.dart`.
  Run: `cd app; flutter test test/goldens/design_system/components/buttons_golden_test.dart --tags golden`

- [ ] **Step 6: Commit**
  ```bash
  git add app/lib/design_system/components/buttons/ app/test/design_system/components/buttons/ app/test/goldens/design_system/components/buttons_golden_test.dart app/widgetbook/lib/foundations/*button_use_case.dart
  git commit -m "feat(design_system): add GgButton and GgIconButton with tests and goldens"
  ```

---

### Task 3: Input Components (`GgTextField` & `GgSearchField`)

**Files:**
- Create: `app/lib/design_system/components/inputs/gg_text_field.dart`
- Create: `app/lib/design_system/components/inputs/gg_search_field.dart`
- Create: `app/test/design_system/components/inputs/gg_text_field_test.dart`
- Create: `app/test/design_system/components/inputs/gg_search_field_test.dart`
- Create: `app/test/goldens/design_system/components/inputs_golden_test.dart`
- Create: `app/widgetbook/lib/foundations/text_field_use_case.dart`
- Create: `app/widgetbook/lib/foundations/search_field_use_case.dart`

**Interfaces:**
- Consumes: `GastroTokens` (`tokens.mono`, `tokens.radius.pill`), `AppLocalizations`.
- Produces: `class GgTextField extends StatefulWidget`, `class GgSearchField extends StatefulWidget`.

- [ ] **Step 1: Write failing tests for `GgTextField` and `GgSearchField`**
  In `app/test/design_system/components/inputs/gg_text_field_test.dart`:
  - Label is displayed above the field in `labelLarge`.
  - Obscure toggle toggles text obscureness and updates Show/Hide semantics.
  - Error text displays with error icon and Beet color.
  - Monospace flag applies `tokens.mono` TextStyle.
  In `app/test/design_system/components/inputs/gg_search_field_test.dart`:
  - Rapid text changes debounce 300 ms before invoking `onChanged` (`fakeAsync`).
  - Clear button clears input and triggers `onClear`.
  Expected: FAIL.

- [ ] **Step 2: Implement `GgTextField`**
  Implement in `app/lib/design_system/components/inputs/gg_text_field.dart`:
  - Static label above field (not floating).
  - Obscure suffix toggle button.
  - Monospace font support.
  - Custom error styling with error icon.

- [ ] **Step 3: Implement `GgSearchField`**
  Implement in `app/lib/design_system/components/inputs/gg_search_field.dart`:
  - Pill radius (`radius.pill`).
  - Search icon prefix.
  - Debounced `onChanged` via internal timer.
  - Clear suffix icon with tap callback.

- [ ] **Step 4: Run unit tests to verify they pass**
  Run: `cd app; flutter test test/design_system/components/inputs/`
  Expected: PASS.

- [ ] **Step 5: Add golden tests and Widgetbook use cases**
  Add `app/test/goldens/design_system/components/inputs_golden_test.dart`.
  Add `app/widgetbook/lib/foundations/text_field_use_case.dart` and `search_field_use_case.dart`.
  Run: `cd app; flutter test test/goldens/design_system/components/inputs_golden_test.dart --tags golden`

- [ ] **Step 6: Commit**
  ```bash
  git add app/lib/design_system/components/inputs/ app/test/design_system/components/inputs/ app/test/goldens/design_system/components/inputs_golden_test.dart app/widgetbook/lib/foundations/*field_use_case.dart
  git commit -m "feat(design_system): add GgTextField and GgSearchField with tests and goldens"
  ```

---

### Task 4: Container Components (`GgCard`, `GgChip`, `GgAvatar`)

**Files:**
- Create: `app/lib/design_system/components/containers/gg_card.dart`
- Create: `app/lib/design_system/components/containers/gg_chip.dart`
- Create: `app/lib/design_system/components/containers/gg_avatar.dart`
- Create: `app/test/design_system/components/containers/gg_card_test.dart`
- Create: `app/test/design_system/components/containers/gg_chip_test.dart`
- Create: `app/test/design_system/components/containers/gg_avatar_test.dart`
- Create: `app/test/goldens/design_system/components/containers_golden_test.dart`
- Create: `app/widgetbook/lib/foundations/card_use_case.dart`
- Create: `app/widgetbook/lib/foundations/chip_use_case.dart`
- Create: `app/widgetbook/lib/foundations/avatar_use_case.dart`

**Interfaces:**
- Consumes: `GastroTokens` (`tokens.lanes`, `tokens.radius`, `tokens.spacing`, `tokens.elevation1`), `GgTone`.
- Produces: `class GgCard`, `class GgChip`, `class GgAvatar`.

- [ ] **Step 1: Write failing tests for `GgCard`, `GgChip`, and `GgAvatar`**
  In `app/test/design_system/components/containers/gg_card_test.dart`:
  - `onTap` triggers callback and configures button semantics.
  - Selected state applies 2 px primary border.
  In `app/test/design_system/components/containers/gg_chip_test.dart`:
  - Tonal styles and selection callback.
  In `app/test/design_system/components/containers/gg_avatar_test.dart`:
  - "Oscar Álvarez" produces initials "OÁ".
  - "oscar" produces initial "O".
  - Identical seeds yield identical lane background colors.
  - Text contrast conforms to ≥ 4.5:1.
  Expected: FAIL.

- [ ] **Step 2: Implement `GgCard`**
  Implement in `app/lib/design_system/components/containers/gg_card.dart`:
  - OutlineVariant border (1 px) by default; 2 px primary border when selected.
  - Elevation1 on hover.
  - InkWell with `radius.md` when `onTap` provided.

- [ ] **Step 3: Implement `GgChip`**
  Implement in `app/lib/design_system/components/containers/gg_chip.dart`:
  - Radius `radius.sm`.
  - Filter/assist chip styles responding to `GgTone`.

- [ ] **Step 4: Implement `GgAvatar`**
  Implement in `app/lib/design_system/components/containers/gg_avatar.dart`:
  - Initials generation (max 2 grapheme clusters/characters).
  - Deterministic lane color from `seed.hashCode.abs() % lanes.length`.
  - High-contrast text color selection.
  - Accessible semantic label set to `name`.

- [ ] **Step 5: Run unit tests to verify they pass**
  Run: `cd app; flutter test test/design_system/components/containers/`
  Expected: PASS.

- [ ] **Step 6: Add golden tests and Widgetbook use cases**
  Add `app/test/goldens/design_system/components/containers_golden_test.dart`.
  Add `card_use_case.dart`, `chip_use_case.dart`, `avatar_use_case.dart`.
  Run: `cd app; flutter test test/goldens/design_system/components/containers_golden_test.dart --tags golden`

- [ ] **Step 7: Commit**
  ```bash
  git add app/lib/design_system/components/containers/ app/test/design_system/components/containers/ app/test/goldens/design_system/components/containers_golden_test.dart app/widgetbook/lib/foundations/*card_use_case.dart app/widgetbook/lib/foundations/*chip_use_case.dart app/widgetbook/lib/foundations/*avatar_use_case.dart
  git commit -m "feat(design_system): add GgCard, GgChip, and GgAvatar with tests and goldens"
  ```

---

### Task 5: Feedback & Overlay Components (`GgSnackbar`, `GgBanner`, `GgDialog`, `GgBottomSheet`)

**Files:**
- Create: `app/lib/design_system/components/feedback/gg_snackbar.dart`
- Create: `app/lib/design_system/components/feedback/gg_banner.dart`
- Create: `app/lib/design_system/components/overlays/gg_dialog.dart`
- Create: `app/lib/design_system/components/overlays/gg_bottom_sheet.dart`
- Create: `app/test/design_system/components/feedback/feedback_test.dart`
- Create: `app/test/design_system/components/overlays/overlays_test.dart`
- Create: `app/test/goldens/design_system/components/feedback_overlays_golden_test.dart`
- Create: `app/widgetbook/lib/foundations/feedback_use_case.dart`
- Create: `app/widgetbook/lib/foundations/overlays_use_case.dart`

**Interfaces:**
- Consumes: `GgTone`, `GastroTokens`.
- Produces: `showGgSnackbar(...)`, `class GgBanner`, `showGgDialog(...)`, `showGgBottomSheet(...)`.

- [ ] **Step 1: Write failing tests for feedback and overlays**
  In `app/test/design_system/components/feedback/feedback_test.dart`:
  - `showGgSnackbar` renders floating snackbar with tone icon.
  - `GgBanner` warning uses Saffron container, error uses Beet container, liveRegion is active.
  In `app/test/design_system/components/overlays/overlays_test.dart`:
  - `showGgDialog` caps width at 480, right-aligns actions.
  - `showGgBottomSheet` includes drag handle and top `radius.lg`.
  Expected: FAIL.

- [ ] **Step 2: Implement `GgSnackbar` and `GgBanner`**
  Implement in `app/lib/design_system/components/feedback/gg_snackbar.dart`:
  - Floating behavior with `inverseSurface` background and tone icons.
  Implement in `app/lib/design_system/components/feedback/gg_banner.dart`:
  - Full-width banner strip with tone-specific container and `Semantics(liveRegion: true)`.

- [ ] **Step 3: Implement `showGgDialog` and `showGgBottomSheet`**
  Implement in `app/lib/design_system/components/overlays/gg_dialog.dart`:
  - Dialog with `radius.lg`, max width 480, responsive action alignment.
  Implement in `app/lib/design_system/components/overlays/gg_bottom_sheet.dart`:
  - Bottom sheet with drag handle, top `radius.lg`, and safe area.

- [ ] **Step 4: Run unit tests to verify they pass**
  Run: `cd app; flutter test test/design_system/components/feedback/ test/design_system/components/overlays/`
  Expected: PASS.

- [ ] **Step 5: Add golden tests and Widgetbook use cases**
  Add `app/test/goldens/design_system/components/feedback_overlays_golden_test.dart`.
  Add `feedback_use_case.dart` and `overlays_use_case.dart`.
  Run: `cd app; flutter test test/goldens/design_system/components/feedback_overlays_golden_test.dart --tags golden`

- [ ] **Step 6: Commit**
  ```bash
  git add app/lib/design_system/components/feedback/ app/lib/design_system/components/overlays/ app/test/design_system/components/feedback/ app/test/design_system/components/overlays/ app/test/goldens/design_system/components/feedback_overlays_golden_test.dart app/widgetbook/lib/foundations/*feedback_use_case.dart app/widgetbook/lib/foundations/*overlays_use_case.dart
  git commit -m "feat(design_system): add GgSnackbar, GgBanner, GgDialog, and GgBottomSheet"
  ```

---

### Task 6: State & Loading Components (`GgLoadingIndicator`, `GgSkeleton`, `GgEmptyState`, `GgErrorState`)

**Files:**
- Create: `app/lib/design_system/components/states/gg_loading_indicator.dart`
- Create: `app/lib/design_system/components/states/gg_skeleton.dart`
- Create: `app/lib/design_system/components/states/gg_empty_state.dart`
- Create: `app/lib/design_system/components/states/gg_error_state.dart`
- Create: `app/test/design_system/components/states/states_test.dart`
- Create: `app/test/goldens/design_system/components/states_golden_test.dart`
- Create: `app/widgetbook/lib/states/states_use_case.dart`

**Interfaces:**
- Consumes: `GgIllustration`, `GgButton`, `GastroMotion`, `AppLocalizations`.
- Produces: `class GgLoadingIndicator`, `class GgSkeleton`, `class GgSkeletonList`, `class GgEmptyState`, `class GgErrorState`.

- [ ] **Step 1: Write failing tests for state components**
  In `app/test/design_system/components/states/states_test.dart`:
  - `GgLoadingIndicator`: exposes liveRegion semantics with optional label.
  - `GgSkeleton`: when `disableAnimations: true`, animation ticker is not running (`tester.hasRunningAnimations == false`).
  - `GgEmptyState`: action callback fires on tap; illustration hides when available height < 360 px.
  - `GgErrorState`: retry callback fires; full and compact variants behave correctly.
  Expected: FAIL.

- [ ] **Step 2: Implement `GgLoadingIndicator`**
  Implement in `app/lib/design_system/components/states/gg_loading_indicator.dart`:
  - Circular indicator tinted with `colorScheme.primary`.
  - Optional label below with liveRegion semantics.

- [ ] **Step 3: Implement `GgSkeleton` and `GgSkeletonList`**
  Implement in `app/lib/design_system/components/states/gg_skeleton.dart`:
  - Constructors: `.box()`, `.line()`, `.circle()`.
  - Shimmer highlight with 1.2 s loop duration.
  - Static frame when `disableAnimationsOf(context)` is true.
  - `ExcludeSemantics` for individual bones + single liveRegion loading label on `GgSkeletonList`.

- [ ] **Step 4: Implement `GgEmptyState` and `GgErrorState`**
  Implement in `app/lib/design_system/components/states/gg_empty_state.dart`:
  - Centered layout, max 200 px illustration, hides if height < 360 px.
  Implement in `app/lib/design_system/components/states/gg_error_state.dart`:
  - Full variant and compact (inline row) variant.
  - Secondary retry button with `AppLocalizations.of(context).actionRetry`.

- [ ] **Step 5: Run unit tests to verify they pass**
  Run: `cd app; flutter test test/design_system/components/states/`
  Expected: PASS.

- [ ] **Step 6: Add golden tests and Widgetbook use cases**
  Add `app/test/goldens/design_system/components/states_golden_test.dart`.
  Add `app/widgetbook/lib/states/states_use_case.dart`.
  Run: `cd app; flutter test test/goldens/design_system/components/states_golden_test.dart --tags golden`

- [ ] **Step 7: Commit**
  ```bash
  git add app/lib/design_system/components/states/ app/test/design_system/components/states/ app/test/goldens/design_system/components/states_golden_test.dart app/widgetbook/lib/states/states_use_case.dart
  git commit -m "feat(design_system): add GgLoadingIndicator, GgSkeleton, GgEmptyState, and GgErrorState"
  ```

---

### Task 7: Design System Barrel Exports, Widgetbook Code Gen & Verification

**Files:**
- Modify: `app/lib/design_system/design_system.dart`
- Modify: `app/widgetbook/lib/main.directories.g.dart`

**Interfaces:**
- Consumes: All components from Tasks 1-6.
- Produces: Complete exported component API from `design_system.dart`.

- [ ] **Step 1: Export all foundation components in `design_system.dart`**
  Update `app/lib/design_system/design_system.dart` to export all new component files and enums.

- [ ] **Step 2: Run build_runner in widgetbook package**
  Run: `cd app/widgetbook; dart run build_runner build -d`
  Verify `app/widgetbook/lib/main.directories.g.dart` regenerates with all new use cases.

- [ ] **Step 3: Run comprehensive analysis and test suite**
  Run:
  - `cd app; flutter analyze`
  - `cd app/widgetbook; flutter analyze`
  - `cd app; flutter test --exclude-tags golden`
  - `cd app; flutter test --tags golden`
  - `cd app/widgetbook; flutter test`

- [ ] **Step 4: Commit**
  ```bash
  git add app/lib/design_system/design_system.dart app/widgetbook/lib/main.directories.g.dart
  git commit -m "chore(design_system): export components and update Widgetbook directory tree"
  ```
