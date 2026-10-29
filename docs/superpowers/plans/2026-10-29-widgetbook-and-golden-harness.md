# Widgetbook Catalogue & Golden-Test Harness Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Establish the component review infrastructure for the design system by creating an isolated Widgetbook catalogue app in `app/widgetbook/` with code-generated use cases for all design tokens, and an `alchemist`-based golden-test harness with bundled brand fonts, CI/platform modes, and CI workflow integration.

**Architecture:** Separate package architecture for Widgetbook (`app/widgetbook/`) consuming `gastrogit` via local path dependency to ensure zero overhead on production builds. The golden harness is built on `alchemist` in `app/test/helpers/` with custom scenario runners (`gastroGoldenGroup`), preloaded brand fonts (`Fraunces`, `Inter`, `JetBrainsMono`, and `MaterialSymbolsRounded`), and tag-based test execution (`golden`). GitHub Actions CI is updated to isolate unit and golden tests and generate a static web build of Widgetbook.

**Tech Stack:** Flutter 3.37 / Dart 3.10, `alchemist`, `widgetbook`, `widgetbook_annotation`, `widgetbook_generator`, `build_runner`, `flutter_test`.

**Spec:** `docs/tasks/phase-3/04-widgetbook-and-golden-harness.md`

## Global Constraints

- Widgetbook lives in a **separate Flutter package** `app/widgetbook/` that depends on `gastrogit` via `path: ..`. No Widgetbook dependencies in the main `app/pubspec.yaml`.
- Use Widgetbook's code generator (`widgetbook_annotation` + `widgetbook_generator`, `@UseCase`, `@App`) so new use cases are auto-registered into the directory tree.
- Goldens are tagged `golden` (`@Tags(['golden'])` + `dart_test.yaml` declaring the tag) and use `alchemist`'s **CI mode**. Platform goldens may be generated locally for visual review, but **only CI goldens are committed**.
- Font loading for tests: `test/flutter_test_config.dart` loads Fraunces, Inter and JetBrains Mono from `assets/fonts` before tests run (`FontLoader`), plus `MaterialSymbolsRounded`.
- All use cases and token sheets must conform to ADR-017 tokens: colours, typography, spacing, radius, elevation, motion, and branch lane colours.
- Widgetbook navigation folder structure: `Tokens/`, `Foundations/`, `States/`, `Domain/`, `Layout/`.
- CI runs `flutter test --exclude-tags golden` and `flutter test --tags golden` separately, uploading test failure diffs on error, plus a separate `widgetbook` job building and archiving the web artifact.

## Review Focus

1. Font loading in `test/flutter_test_config.dart` must load all bundled weights and font families asynchronously and reliably before any test runs without timing out or throwing missing asset errors.
2. `AlchemistConfig` must enforce CI mode in CI environments while allowing platform goldens locally, preventing brittle pixel mismatch failures across OS/GPU rendering differences.
3. Component golden scenarios in `gastroGoldenGroup` must enforce 400px default width constraints (and 1024px for wide variants) so that layout wrapping and responsive overflows are captured accurately.
4. Widgetbook addons (`MaterialThemeAddon`, `LocalizationAddon`, `TextScalerAddon`, `DeviceFrameAddon`, `AlignmentAddon`, `InspectorAddon`) must work smoothly without runtime exceptions or missing localizations/delegates.
5. Motion token use case must respect the system accessibility setting `accessibleNavigation` / `disableAnimations` (`MediaQuery.of(context).disableAnimations`) and show instantaneous transitions when reduced motion is preferred.

---

### Task 1: Golden Test Harness Setup & Font Loader

**Files:**
- Create: `app/dart_test.yaml`
- Modify: `app/pubspec.yaml`
- Create: `app/test/flutter_test_config.dart`
- Create: `app/test/helpers/pump_app.dart`
- Create: `app/test/helpers/golden_scenarios.dart`

**Interfaces:**
- Consumes: `alchemist`, `gastrogit/design_system/theme/gastro_theme.dart`, `gastrogit/core/l10n/gen/app_localizations.dart`.
- Produces: `testExecutable` entrypoint with font loading and `AlchemistConfig`, `tester.pumpGastro(...)`, `gastroGoldenGroup(...)`.

- [ ] **Step 1: Declare golden tag in `app/dart_test.yaml` and add `alchemist` to `app/pubspec.yaml`**
  Create `app/dart_test.yaml`:
  ```yaml
  tags:
    golden:
  ```
  In `app/pubspec.yaml`, add `alchemist: ^0.14.1` under `dev_dependencies`. Run `flutter pub get`.

- [ ] **Step 2: Implement font loading and `AlchemistConfig` in `app/test/flutter_test_config.dart`**
  Implement `testExecutable(FutureOr<void> Function() testMain) async`:
  - Load fonts: `Fraunces` (`assets/fonts/fraunces/Fraunces-SemiBold.ttf`), `Inter` (`assets/fonts/inter/Inter-Regular.ttf`, `assets/fonts/inter/Inter-Medium.ttf`, `assets/fonts/inter/Inter-SemiBold.ttf`), `JetBrainsMono` (`assets/fonts/jetbrains_mono/JetBrainsMono-Medium.ttf`), and `MaterialSymbolsRounded` (or bundled fallback icon font) via `FontLoader`.
  - Configure `AlchemistConfig`:
    ```dart
    const isCi = bool.fromEnvironment('CI') || bool.hasEnvironment('CI');
    ```
    Set `ciGoldensConfig` with standard block text font matching for cross-platform stability, and `platformGoldensConfig: PlatformGoldensConfig(enabled: !isCi)`.

- [ ] **Step 3: Implement `app/test/helpers/pump_app.dart`**
  Create `pumpGastro` extension on `WidgetTester`:
  ```dart
  extension GastroTesterX on WidgetTester {
    Future<void> pumpGastro(
      Widget widget, {
      ThemeData? theme,
      Locale? locale,
      double? textScale,
      Size? size,
      List<Override> overrides = const [],
    }) async { ... }
  }
  ```
  Wraps widget in `ProviderScope(overrides: overrides)`, `MaterialApp` with `AppLocalizations.localizationsDelegates`, `AppLocalizations.supportedLocales`, the specified `theme` (defaulting to `GastroTheme.light()`), and `MediaQuery` with custom size and `TextScaler.linear(textScale ?? 1.0)`.

- [ ] **Step 4: Implement `app/test/helpers/golden_scenarios.dart`**
  Implement `gastroGoldenGroup(String name, {required List<GoldenTestScenario> Function() scenarios, bool includeLocales = false, double? maxWidth})`:
  - Wraps `goldenTest` from `alchemist`.
  - Configures light and dark theme columns (`GastroTheme.light()`, `GastroTheme.dark()`).
  - When `includeLocales: true`, renders cross product of (light, dark) × (en, es).
  - Defaults component constraints to max width 400 (or `maxWidth` if provided, e.g. 1024 for wide variant).

- [ ] **Step 5: Verify test harness boots cleanly**
  Run: `flutter test test/app_smoke_test.dart`
  Expected: PASS (verifying `flutter_test_config.dart` font loading initializes without error).

- [ ] **Step 6: Commit**
  ```bash
  git add app/dart_test.yaml app/pubspec.yaml app/pubspec.lock app/test/flutter_test_config.dart app/test/helpers/
  git commit -m "feat(app): configure alchemist golden test harness and font loading"
  ```

---

### Task 2: Token Golden Tests

**Files:**
- Create: `app/test/goldens/design_system/tokens/tokens_golden_test.dart`
- Create: `app/test/goldens/design_system/tokens/token_sheets.dart` (reusable widgets representing palette, typography, spacing/radius, elevation, and lane sheets)

**Interfaces:**
- Consumes: `app/test/helpers/golden_scenarios.dart`, `gastrogit/design_system/tokens/`, `gastrogit/design_system/theme/gastro_theme.dart`.
- Produces: Committed CI goldens under `app/test/goldens/design_system/tokens/goldens/ci/`.

- [ ] **Step 1: Create token sheet widgets in `app/test/goldens/design_system/tokens/token_sheets.dart`**
  - `ColorPaletteSheet`: Renders swatches for background, surface, surfaceVariant, primary, secondary, tertiary, error, outline, outlineVariant with labels, hex codes, and WCAG contrast ratio against background.
  - `TypographySheet`: Renders the full type scale (displayLarge, headlineLarge, titleLarge, bodyLarge, bodyMedium, labelLarge, code/mono) using sample text `"Carbonara clásica — 320 g spaghetti"`.
  - `SpacingRadiusSheet`: Renders spacing ruler blocks (`GastroSpacing.xxs` through `GastroSpacing.xxxl`) and radius samples (`GastroRadius.sm` through `GastroRadius.full`).
  - `ElevationSheet`: Renders cards for `GastroElevation.level0` through `level4` with light/dark surface elevation and shadows.
  - `BranchLaneColorsSheet`: Renders the 6 branch lane colors with node dots and connecting lines.

- [ ] **Step 2: Write golden tests in `app/test/goldens/design_system/tokens/tokens_golden_test.dart`**
  Add `@Tags(['golden'])` at file level:
  ```dart
  @Tags(['golden'])
  import 'package:flutter_test/flutter_test.dart';
  import 'package:alchemist/alchemist.dart';
  ...
  ```
  Define tests for:
  - `palette_sheet`: Light and Dark
  - `typography_sheet`: Light and Dark
  - `spacing_radius_sheet`: Light and Dark
  - `elevation_sheet`: Light and Dark
  - `lane_colors_sheet`: Light and Dark

- [ ] **Step 3: Generate and verify CI goldens**
  Run: `flutter test --tags golden --update-goldens`
  Expected: Goldens generated in `app/test/goldens/design_system/tokens/goldens/ci/*.png`.
  Run: `flutter test --tags golden`
  Expected: PASS (all golden assertions pass).

- [ ] **Step 4: Commit**
  ```bash
  git add app/test/goldens/
  git commit -m "feat(app): add design tokens golden tests and CI golden baselines"
  ```

---

### Task 3: Widgetbook Package Scaffolding & Addons

**Files:**
- Create: `app/widgetbook/pubspec.yaml`
- Create: `app/widgetbook/analysis_options.yaml`
- Create: `app/widgetbook/lib/addons.dart`
- Create: `app/widgetbook/lib/main.dart`

**Interfaces:**
- Consumes: `gastrogit` (path: `..`), `widgetbook`, `widgetbook_annotation`.
- Produces: Running Widgetbook shell with theme, locale, text-scale, device frame, inspector, and alignment addons.

- [ ] **Step 1: Create `app/widgetbook/pubspec.yaml` and `analysis_options.yaml`**
  Configure dependencies:
  ```yaml
  name: gastrogit_widgetbook
  description: "GastroGit Widgetbook component catalogue"
  publish_to: 'none'
  version: 0.0.1+1

  environment:
    sdk: '>=3.9.0 <4.0.0'

  dependencies:
    flutter:
      sdk: flutter
    flutter_localizations:
      sdk: flutter
    gastrogit:
      path: ..
    widgetbook: ^3.25.0
    widgetbook_annotation: ^3.11.0

  dev_dependencies:
    build_runner: ^2.4.15
    flutter_test:
      sdk: flutter
    widgetbook_generator: ^3.24.0
  ```
  Run: `cd app/widgetbook && flutter pub get`

- [ ] **Step 2: Implement addons in `app/widgetbook/lib/addons.dart`**
  Configure all required addons:
  - `MaterialThemeAddon`: `Light` (`GastroTheme.light()`), `Dark` (`GastroTheme.dark()`).
  - `LocalizationAddon`: `locales: AppLocalizations.supportedLocales`, `localizationsDelegates: AppLocalizations.localizationsDelegates`.
  - `TextScalerAddon`: `[TextScaler.linear(1.0), TextScaler.linear(1.3), TextScaler.linear(2.0)]`.
  - `DeviceFrameAddon`: iPhone 15, Pixel 8, iPad Air 11", Desktop (1440×900).
  - `AlignmentAddon()`, `InspectorAddon()`.

- [ ] **Step 3: Create `app/widgetbook/lib/main.dart` with `@App()` annotation**
  Annotate `WidgetbookApp` with `@App()`:
  ```dart
  import 'package:flutter/material.dart';
  import 'package:widgetbook/widgetbook.dart';
  import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
  import 'addons.dart';
  import 'main.directories.g.dart';

  void main() {
    runApp(const GastroWidgetbookApp());
  }

  @widgetbook.App()
  class GastroWidgetbookApp extends StatelessWidget {
    const GastroWidgetbookApp({super.key});

    @override
    Widget build(BuildContext context) {
      return Widgetbook.material(
        directories: directories,
        addons: widgetbookAddons,
      );
    }
  }
  ```

- [ ] **Step 4: Run build runner to generate initial `main.directories.g.dart`**
  Run: `cd app/widgetbook && dart run build_runner build --delete-conflicting-outputs`
  Expected: Generates `main.directories.g.dart` without errors.

- [ ] **Step 5: Commit**
  ```bash
  git add app/widgetbook/
  git commit -m "feat(widgetbook): scaffold widgetbook app package and configure addons"
  ```

---

### Task 4: Token Use Cases & Navigation Structure

**Files:**
- Create: `app/widgetbook/lib/tokens/color_palette_use_case.dart`
- Create: `app/widgetbook/lib/tokens/typography_use_case.dart`
- Create: `app/widgetbook/lib/tokens/spacing_radius_use_case.dart`
- Create: `app/widgetbook/lib/tokens/elevation_use_case.dart`
- Create: `app/widgetbook/lib/tokens/lane_colors_use_case.dart`
- Create: `app/widgetbook/lib/tokens/motion_use_case.dart`

**Interfaces:**
- Consumes: `gastrogit/design_system/tokens/`, `widgetbook_annotation`.
- Produces: 6 `@UseCase` components under the `Tokens` category folder in Widgetbook navigation.

- [ ] **Step 1: Implement `color_palette_use_case.dart`**
  Annotate with `@widgetbook.UseCase(name: 'Color Palette', type: ColorPaletteUseCase, path: 'tokens')`.
  Display light and dark color roles (background, surface, surfaceVariant, primary, secondary, tertiary, error, outline, outlineVariant) with color swatches, hex codes, and calculated WCAG contrast ratio vs background.

- [ ] **Step 2: Implement `typography_use_case.dart`**
  Annotate with `@widgetbook.UseCase(name: 'Typography Scale', type: TypographyUseCase, path: 'tokens')`.
  Display all text styles from `Theme.of(context).textTheme` with style name, font family, font size, line height, letter spacing, and preview text `"Carbonara clásica — 320 g spaghetti"`.

- [ ] **Step 3: Implement `spacing_radius_use_case.dart`**
  Annotate with `@widgetbook.UseCase(name: 'Spacing & Radius', type: SpacingRadiusUseCase, path: 'tokens')`.
  Display visual rulers for `GastroSpacing` (xxs=2, xs=4, sm=8, md=12, lg=16, xl=24, xxl=32, xxxl=48, huge=64) and radius cards for `GastroRadius` (sm=4, md=8, lg=12, xl=16, full=999).

- [ ] **Step 4: Implement `elevation_use_case.dart`**
  Annotate with `@widgetbook.UseCase(name: 'Elevation Levels', type: ElevationUseCase, path: 'tokens')`.
  Display elevation cards for levels 0 to 4 (`GastroElevation.level0` through `level4`) demonstrating surface elevation and drop shadow depths.

- [ ] **Step 5: Implement `lane_colors_use_case.dart`**
  Annotate with `@widgetbook.UseCase(name: 'Lane Colors', type: LaneColorsUseCase, path: 'tokens')`.
  Display the 6 recipe branch lane colours (Tomato, Basil, Saffron Deep, Plum, Ocean, Paprika for light, and dark counterparts) rendered as short Git graph lines with branch commit nodes.

- [ ] **Step 6: Implement `motion_use_case.dart`**
  Annotate with `@widgetbook.UseCase(name: 'Motion & Durations', type: MotionUseCase, path: 'tokens')`.
  Display interactive animated boxes testing `GastroMotion.fast`, `medium`, `slow` with easeInOut/easeOut curves. When reduced motion is enabled (`MediaQuery.of(context).disableAnimations`), transitions execute instantaneously.

- [ ] **Step 7: Regenerate Widgetbook directories**
  Run: `cd app/widgetbook && dart run build_runner build --delete-conflicting-outputs`
  Expected: `main.directories.g.dart` includes all 6 use cases under `tokens`.

- [ ] **Step 8: Commit**
  ```bash
  git add app/widgetbook/lib/
  git commit -m "feat(widgetbook): add token use cases for colors, typography, spacing, elevation, lanes and motion"
  ```

---

### Task 5: Widgetbook Smoke Test & Web Build

**Files:**
- Create: `app/widgetbook/test/widgetbook_smoke_test.dart`

**Interfaces:**
- Consumes: `app/widgetbook/lib/main.dart`, `app/widgetbook/lib/main.directories.g.dart`.
- Produces: Automated smoke test verifying >= 6 token use cases exist and widgetbook app pumps without exceptions.

- [ ] **Step 1: Write smoke test in `app/widgetbook/test/widgetbook_smoke_test.dart`**
  Write tests:
  1. `directories contains Tokens folder with at least 6 use cases`: Inspect `directories` list recursively, verify category `tokens` or `Tokens` has >= 6 use cases (Color Palette, Typography Scale, Spacing & Radius, Elevation Levels, Lane Colors, Motion & Durations).
  2. `GastroWidgetbookApp pumps without throwing exceptions`: Pump `const GastroWidgetbookApp()`, call `pumpAndSettle()`, verify no exceptions thrown.

- [ ] **Step 2: Run smoke test**
  Run: `cd app/widgetbook && flutter test`
  Expected: PASS

- [ ] **Step 3: Verify Web release build**
  Run: `cd app/widgetbook && flutter build web --release --base-href /`
  Expected: Build succeeds with output in `app/widgetbook/build/web`.

- [ ] **Step 4: Commit**
  ```bash
  git add app/widgetbook/test/
  git commit -m "test(widgetbook): add widgetbook smoke test and verify web build"
  ```

---

### Task 6: CI Integration & Documentation

**Files:**
- Modify: `.github/workflows/ci.yml`
- Modify: `app/README.md`

**Interfaces:**
- Consumes: GitHub Actions runner, `flutter-action`.
- Produces: Separate golden test step with failure artifact upload, `widgetbook` web build job, and updated developer README.

- [ ] **Step 1: Update `.github/workflows/ci.yml`**
  In the `app` job:
  - Separate unit/widget and golden test steps:
    ```yaml
    - name: Run unit and widget tests
      run: flutter test --exclude-tags golden
    - name: Run golden tests
      run: flutter test --tags golden
    - name: Upload golden test failure diffs
      if: failure()
      uses: actions/upload-artifact@v4
      with:
        name: golden-failures
        path: app/test/**/failures/
        if-no-files-found: ignore
    ```
  Add `widgetbook` job:
  ```yaml
  widgetbook:
    name: Widgetbook (analyze, build web)
    needs: changes
    if: needs.changes.outputs.app == 'true' || github.event_name != 'pull_request'
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: app/widgetbook
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true
      - run: flutter pub get
      - name: Verify generated directories up to date
        run: |
          dart run build_runner build --delete-conflicting-outputs
          git diff --exit-code lib/main.directories.g.dart
      - run: flutter test
      - name: Build Widgetbook Web
        run: flutter build web --release --base-href /
      - name: Upload Widgetbook Web artifact
        uses: actions/upload-artifact@v4
        with:
          name: widgetbook-web
          path: app/widgetbook/build/web
  ```

- [ ] **Step 2: Update `app/README.md` with Widgetbook & Golden instructions**
  Document:
  - Running Widgetbook locally:
    ```bash
    cd widgetbook
    dart run build_runner build --delete-conflicting-outputs
    flutter run -d chrome
    ```
  - Running golden tests:
    ```bash
    flutter test --tags golden
    ```
  - Updating golden baselines:
    ```bash
    flutter test --tags golden --update-goldens
    ```

- [ ] **Step 3: Run full verification suite**
  1. `flutter test --exclude-tags golden` (app)
  2. `flutter test --tags golden` (app)
  3. `flutter test` (widgetbook)
  4. `dart format --output=none --set-exit-if-changed lib test` (app and widgetbook)

- [ ] **Step 4: Commit**
  ```bash
  git add .github/workflows/ci.yml app/README.md
  git commit -m "ci(app): integrate golden tests and widgetbook web build in CI, update docs"
  ```
