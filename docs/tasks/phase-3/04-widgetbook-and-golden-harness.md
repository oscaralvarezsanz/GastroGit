# Task 04 — Widgetbook Catalogue & Golden-Test Harness

- **Phase:** Phase 3 — Brand Identity, Design System & App Shell
- **Area:** `app/widgetbook/`, `app/test/goldens/`, CI
- **Decision Record:** [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md)
- **Depends On:** [Task 02](02-design-tokens-and-theme.md), [Task 03](03-app-core-config-l10n-failures.md)
- **Suggested Branch:** `feat/app-widgetbook-goldens`

---

## 1. Objective

Set up the two review tools that every later design-system task relies on:
1. A **Widgetbook** catalogue app where the developer can browse every component in light/dark, es/en, at different text scales and device sizes, without running the full app or the backend.
2. A **golden-test harness** based on `alchemist` that renders components with the bundled brand fonts, producing stable CI goldens for light + dark.

Seed both with the token showcases (colours, typography, spacing, radius, elevation, motion) so the design system can already be reviewed visually.

---

## 2. Constraints

1. Widgetbook lives in a **separate Flutter package** `app/widgetbook/` that depends on the main app via `path: ..`. It must not add dependencies to the main app.
2. Use Widgetbook's generator (`widgetbook_annotation` + `widgetbook_generator`, `@UseCase`) so new use cases are picked up automatically.
3. Goldens are tagged `golden` (`@Tags(['golden'])` + `dart_test.yaml` declaring the tag) and use `alchemist`'s **CI mode** (text rendered as blocks only where fonts would differ). Platform goldens are generated locally for review but **only CI goldens are committed**.
4. Font loading for tests: `test/flutter_test_config.dart` loads Fraunces, Inter and JetBrains Mono from `assets/fonts` before tests run (`FontLoader`), plus `MaterialSymbolsRounded`.

---

## 3. Files to Create / Modify

```text
app/
├── dart_test.yaml                         # tags: golden
├── test/
│   ├── flutter_test_config.dart           # loads fonts, AlchemistConfig (ci: true, platform: false on CI)
│   ├── helpers/
│   │   ├── pump_app.dart                  # tester.pumpGastro(widget, {theme, locale, textScale, size})
│   │   └── golden_scenarios.dart          # gastroGoldenGroup(...) → light/dark × en/es helper
│   └── goldens/design_system/tokens/
│       └── tokens_golden_test.dart        # palette, typography, spacing, radius, elevation sheets
└── widgetbook/
    ├── pubspec.yaml                       # widgetbook, widgetbook_annotation; dev widgetbook_generator, build_runner
    ├── lib/main.dart                      # @App() WidgetbookApp.material
    ├── lib/addons.dart                    # theme, locale, text-scale, device-frame, alignment, inspector addons
    └── lib/tokens/
        ├── color_palette_use_case.dart
        ├── typography_use_case.dart
        ├── spacing_radius_use_case.dart
        ├── elevation_use_case.dart
        ├── lane_colors_use_case.dart
        └── motion_use_case.dart
```

---

## 4. Detailed Specifications

### 4.1 Widgetbook app
- Addons:
  - `MaterialThemeAddon`: themes `Light` (`GastroTheme.light()`), `Dark` (`GastroTheme.dark()`).
  - `LocalizationAddon`: `en`, `es` with `AppLocalizations` delegates.
  - `TextScaleAddon`: `1.0`, `1.3`, `2.0`.
  - `ViewportAddon`/`DeviceFrameAddon`: iPhone 15, Pixel 8, iPad Air 11", Desktop 1440×900.
  - `AlignmentAddon`, `InspectorAddon`.
- Folder structure in the navigation tree: `Tokens/`, `Foundations/`, `States/`, `Domain/`, `Layout/` (later tasks add to the last four).
- Token use cases: swatches with name, hex and contrast ratio vs background (reuse the `contrastRatio` helper from Task 02), the full type scale with sample text "Carbonara clásica — 320 g spaghetti", spacing/radius rulers, elevation cards, lane colours drawn as short graph lines with nodes, and motion demo boxes (respecting reduce motion).

### 4.2 Golden harness
- `gastroGoldenGroup(String name, List<GoldenScenario> scenarios, {bool locales = false})` wraps `goldenTest`, producing a grid: columns = light/dark, optional rows = en/es.
- Default constraint: max width 400 for components, plus a `wide` variant at 1024 when relevant.
- File naming: `test/goldens/<area>/<component>/goldens/ci/<name>.png`.

### 4.3 CI
Update `.github/workflows/ci.yml` (app job):
1. `flutter test --exclude-tags golden` and `flutter test --tags golden` as separate steps. Golden failures upload `test/**/failures/` as an artifact.
2. A new job `widgetbook` runs `cd app/widgetbook && flutter pub get && dart run build_runner build --delete-conflicting-outputs && flutter build web --release --base-href /` and uploads `app/widgetbook/build/web` as an artifact named `widgetbook-web` (hosting it on GitHub Pages is optional, Phase 5).

---

## 5. Required Tests

- `tokens_golden_test.dart`: palette sheet, type scale sheet, spacing/radius sheet, elevation sheet, light + dark.
- `widgetbook/test/widgetbook_smoke_test.dart`: the generated `directories` list contains the `Tokens` folder with ≥ 6 use cases, and the app pumps without exceptions.

---

## 6. Verification Checklist

```powershell
flutter test --tags golden
cd widgetbook; dart run build_runner build --delete-conflicting-outputs; flutter run -d chrome
```

- [ ] Developer can switch theme, locale, text scale and device in Widgetbook.
- [ ] Token goldens committed, and CI green with the new golden and widgetbook jobs.
- [ ] `app/README.md` documents how to run Widgetbook and update goldens (`flutter test --tags golden --update-goldens`).
