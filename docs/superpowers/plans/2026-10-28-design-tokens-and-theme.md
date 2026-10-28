# Design Tokens & Theme Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the immutable token layer, theme extensions, Material 3 light/dark theme data, and comprehensive test suite for GastroGit as specified in Task 02 and ADR-017.

**Architecture:** Pure design system layer where immutable token definitions (`gastro_colors`, `gastro_spacing`, `gastro_radius`, `gastro_elevation`, `gastro_motion`, `gastro_breakpoints`, `gastro_typography`) live in `app/lib/design_system/tokens/`, exposed via `GastroTokens` (`ThemeExtension`) and complete `GastroTheme.light()` / `GastroTheme.dark()` Material 3 configurations in `app/lib/design_system/theme/`, exported through `app/lib/design_system/design_system.dart`.

**Tech Stack:** Flutter 3.29+ / Dart 3.9+, Material 3 (`ThemeData`, `ColorScheme`, `ThemeExtension`), `flutter_test`.

**Spec:** `docs/tasks/phase-3/02-design-tokens-and-theme.md` and `docs/decisions/017-brand-identity-and-design-system.md`.

---

## Global Constraints

- `design_system` imports only `package:flutter/*` and its own files. No Riverpod, no `core/network`, no `features`.
- Colors, sizes, and durations live ONLY in token classes (`lib/design_system/tokens/`).
- No `Color(0x…)` literal appears outside `lib/design_system/tokens/` (enforced by `test/design_system/tokens/no_color_literals_test.dart`).
- Reduce-motion support: `GastroMotion.of(context)` returns zero durations when `MediaQuery.disableAnimationsOf(context)` is true.
- Fonts are referenced strictly by the family names registered in `pubspec.yaml`: `Fraunces`, `Inter`, `JetBrainsMono`.
- WCAG AA contrast compliance: all text pairs ≥ 4.5:1 (normal text/containers), graphical elements (lanes, outline) ≥ 3.0:1.

---

## Review Focus

1. WCAG AA contrast ratio compliance for both light and dark modes across all on-surface, on-container, and lane colors.
2. Breakpoint transitions at boundary values (`599`, `600`, `1023`, `1024`).
3. Motion duration zeroing when `disableAnimations` is enabled on `MediaQueryData`.
4. Strict absence of color literals outside `lib/design_system/tokens/`.
5. Theme extension lerping (`t=0.0`, `t=1.0`, and intermediate interpolation).

---

## Implementation Tasks

### Task 1: Spacing, Radius, Elevation, Motion, and Breakpoints Tokens

**Files:**
- Create: `app/lib/design_system/tokens/gastro_spacing.dart`
- Create: `app/lib/design_system/tokens/gastro_radius.dart`
- Create: `app/lib/design_system/tokens/gastro_elevation.dart`
- Create: `app/lib/design_system/tokens/gastro_motion.dart`
- Create: `app/lib/design_system/tokens/gastro_breakpoints.dart`
- Test: `app/test/design_system/tokens/gastro_motion_test.dart`
- Test: `app/test/design_system/tokens/gastro_breakpoints_test.dart`

**Steps:**
- [ ] Create `gastro_spacing.dart` with 4-pt grid tokens (`xxs=2.0`, `xs=4.0`, `sm=8.0`, `md=12.0`, `lg=16.0`, `xl=24.0`, `xxl=32.0`, `xxxl=48.0`, `huge=64.0`).
- [ ] Create `gastro_radius.dart` with radius values (`sm=6.0`, `md=12.0`, `lg=20.0`, `pill=999.0`) and `BorderRadius` helpers (`smBorder`, `mdBorder`, `lgBorder`, `pillBorder`, `lgTopBorder`).
- [ ] Create `gastro_elevation.dart` with Level 0 (`[]`), Level 1 (8% blur 8 y 2), and Level 2 (12% blur 24 y 8) `BoxShadow` lists for light and dark palettes.
- [ ] Write `gastro_motion_test.dart` testing base durations (120ms, 200ms, 320ms), curves, and zero duration behavior when `MediaQueryData(disableAnimations: true)`.
- [ ] Implement `gastro_motion.dart` with fast (120ms), base (200ms), slow (320ms), `enter = Easing.emphasizedDecelerate`, `exit = Curves.easeInCubic`, and `GastroMotion.of(context)`.
- [ ] Write `gastro_breakpoints_test.dart` verifying `WindowSize` from widths 599 (compact), 600 (medium), 1023 (medium), 1024 (expanded), and `WindowSize.of(context)`.
- [ ] Implement `gastro_breakpoints.dart` with `WindowSize` enum, `WindowSize.fromWidth`, `WindowSize.of`, and `GastroBreakpoints.maxContentWidth = 1200`.
- [ ] Run test suite for motion and breakpoints.

---

### Task 2: GastroColors Raw Palette, Lanes, and ColorScheme Mapping

**Files:**
- Create: `app/lib/design_system/tokens/gastro_colors.dart`
- Test: `app/test/design_system/tokens/gastro_colors_contrast_test.dart`

**Steps:**
- [ ] Write `gastro_colors_contrast_test.dart` with WCAG relative-luminance helper `contrastRatio(Color, Color)` checking:
  - Exact ADR-017 hex values for light and dark palettes (table-driven test).
  - Light mode contrast assertions (`onSurface/background ≥ 4.5`, `onSurfaceVariant/background ≥ 4.5`, `onSurfaceVariant/surfaceVariant ≥ 4.5`, `onPrimary/primary ≥ 4.5`, `primary/background ≥ 4.5`, `onSecondary/secondary ≥ 4.5`, `secondary/background ≥ 4.5`, `onTertiary/tertiary ≥ 4.5`, `error/background ≥ 4.5`, `onError/error ≥ 4.5`, `onXContainer/xContainer ≥ 4.5`, `outline/background ≥ 3.0`, lanes vs background ≥ 3.0).
  - Dark mode contrast assertions (matching the same requirements).
  - Cycling lane index helper `laneAt(index)` with 6 lanes.
- [ ] Implement `GastroColors` and `GastroColorPalette` in `gastro_colors.dart`:
  - `GastroColors.light` and `GastroColors.dark` palettes with ADR-017 values: `background`, `surface`, `surfaceVariant`, `onSurface`, `onSurfaceVariant`, `outline`, `outlineVariant`, `primary`, `onPrimary`, `secondary`, `onSecondary`, `tertiary`, `onTertiary`, `error`, `onError`.
  - 6 lanes per brightness (`laneAt(int index)` cycling with `index % 6`).
  - `toColorScheme(Brightness)` mapping 1:1, calculating `surfaceContainer*`, `*Container` (14% over surface), and high-contrast `on*Container` (≥ 4.5:1), `inverseSurface`, `onInverseSurface`, `inversePrimary`.
- [ ] Run `gastro_colors_contrast_test.dart` and ensure all contrast assertions pass.

---

### Task 3: GastroTypography Scale and Styles

**Files:**
- Create: `app/lib/design_system/tokens/gastro_typography.dart`

**Steps:**
- [ ] Implement `GastroTypography` in `gastro_typography.dart`:
  - `textTheme(ColorScheme)` scale matching ADR-017 §4:
    - `displayLarge`: Fraunces 600, 40/48, letterSpacing: -0.5
    - `headlineLarge`: Fraunces 600, 32/40, letterSpacing: -0.5
    - `headlineMedium`: Fraunces 600, 26/32, letterSpacing: -0.5
    - `titleLarge`: Inter 600, 20/28, letterSpacing: 0
    - `titleMedium`: Inter 600, 16/24, letterSpacing: 0
    - `bodyLarge`: Inter 400, 16/24, letterSpacing: 0.1
    - `bodyMedium`: Inter 400, 14/20, letterSpacing: 0.1
    - `labelLarge`: Inter 500, 14/20, letterSpacing: 0.2
    - `labelSmall`: Inter 500, 12/16, letterSpacing: 0.2
  - Monospace styles: `mono` (JetBrains Mono 500, 13/20), `monoSmall` (JetBrains Mono 500, 12/16).
  - Tabular styles: `tabular` (bodyMedium + `FontFeature.tabularFigures()`).

---

### Task 4: GastroTokens ThemeExtension and BuildContext Extension

**Files:**
- Create: `app/lib/design_system/theme/gastro_tokens.dart`
- Create: `app/lib/design_system/theme/theme_context_ext.dart`

**Steps:**
- [ ] Implement `GastroTokens extends ThemeExtension<GastroTokens>`:
  - Fields: `lanes`, `success`, `warning`, `addition`, `removal`, `spacing`, `radius`, `elevation1`, `elevation2`, `mono`, `monoSmall`, `tabular`.
  - Constructors for light and dark palettes.
  - Correct `copyWith` and `lerp` implementations (lerp colors, shadows, and text styles; snap discrete tokens).
- [ ] Implement `theme_context_ext.dart`:
  - `context.tokens => Theme.of(this).extension<GastroTokens>()!`
  - `context.colors => Theme.of(this).colorScheme`
  - `context.text => Theme.of(this).textTheme`

---

### Task 5: GastroTheme Light and Dark Material 3 Theme Builders

**Files:**
- Create: `app/lib/design_system/theme/gastro_theme.dart`
- Test: `app/test/design_system/theme/gastro_theme_test.dart`

**Steps:**
- [ ] Write `gastro_theme_test.dart`:
  - Verifies `GastroTheme.light()` and `GastroTheme.dark()` return `ThemeData` with `useMaterial3 == true`.
  - Verifies `extension<GastroTokens>()` is present and non-null.
  - Verifies `textTheme.displayLarge?.fontFamily == 'Fraunces'` and `bodyMedium?.fontFamily == 'Inter'`.
  - Verifies brightness matches light/dark.
  - Verifies `GastroTokens.lerp` at `t=0` and `t=1` returns identical endpoints.
  - Verifies component themes are populated (filledButton, outlinedButton, textButton, card, chip, navigationBar, dialog, bottomSheet, snackBar, divider, appBar).
- [ ] Implement `GastroTheme` in `gastro_theme.dart`:
  - `GastroTheme.light()` and `GastroTheme.dark()`.
  - Explicit ColorScheme and TextTheme.
  - Component themes per ADR-017 and Task 02 table:
    - `filledButtonTheme`, `outlinedButtonTheme`, `textButtonTheme`
    - `inputDecorationTheme`
    - `cardTheme`
    - `chipTheme`
    - `navigationBarTheme`, `navigationRailTheme`
    - `dialogTheme`, `bottomSheetTheme`
    - `snackBarTheme`, `dividerTheme`, `appBarTheme`
    - `focusColor`, `hoverColor`
    - `pageTransitionsTheme`
- [ ] Run `gastro_theme_test.dart`.

---

### Task 6: Barrel Export, No-Color-Literals Scan Test, and main.dart Integration

**Files:**
- Create: `app/lib/design_system/design_system.dart`
- Create: `app/test/design_system/tokens/no_color_literals_test.dart`
- Modify: `app/lib/main.dart`
- Modify: `app/test/app_smoke_test.dart`

**Steps:**
- [ ] Write `app/lib/design_system/design_system.dart` barrel file exporting tokens, theme, and brand assets.
- [ ] Write `test/design_system/tokens/no_color_literals_test.dart` scanning `lib/**/*.dart` excluding `lib/design_system/tokens/` and generated code for `Color(0x` and `Colors.` (with allow-list `Colors.transparent`).
- [ ] Update `app/lib/main.dart` to use `GastroTheme.light()`, `GastroTheme.dark()`, and `ThemeMode.system`.
- [ ] Verify `app_smoke_test.dart` still passes.

---

### Task 7: Full Verification and Analysis

**Steps:**
- [ ] Run `call_mcp_tool` `analyze_files` across `app/lib` and `app/test`.
- [ ] Run `call_mcp_tool` `run_tests` for all tests under `test/design_system` and `test/app_smoke_test.dart`.
- [ ] Verify clean git status and commit changes with descriptive commit message.
