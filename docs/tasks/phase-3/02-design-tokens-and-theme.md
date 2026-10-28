# Task 02 — Design Tokens & Theme (Light / Dark)

- **Phase:** Phase 3 — Brand Identity, Design System & App Shell
- **Area:** `app/lib/design_system/tokens`, `app/lib/design_system/theme`
- **Decision Record:** [ADR-017](../../decisions/017-brand-identity-and-design-system.md)
- **Depends On:** [Task 01](01-brand-assets.md)
- **Suggested Branch:** `feat/app-design-tokens-theme`

---

## 1. Objective

Turn ADR-017 into code: an immutable token layer (colours, lane colours, spacing, radius, elevation, motion, breakpoints, typography) and a `GastroTheme` that builds Material 3 `ThemeData` for light and dark from **explicit** `ColorScheme`s (not seed-generated). It also exposes brand-specific values through a `GastroTokens` `ThemeExtension`. Every Material widget used later must look on-brand without per-widget styling.

---

## 2. Constraints

1. `design_system` imports only `package:flutter/*` and its own files. No Riverpod, no `core/network`, no `features`.
2. Colours, sizes and durations live **only** in token classes. Widgets read them through `Theme.of(context)` / `context.tokens`. A test enforces that no `Color(0x…)` literal appears outside `lib/design_system/tokens/` (simple file scan test).
3. Reduce-motion support: `GastroMotion.of(context)` returns zero durations when `MediaQuery.disableAnimationsOf(context)` is true.
4. Fonts are referenced by the family names registered in `pubspec.yaml` in Task 01: `Fraunces`, `Inter`, `JetBrainsMono`.

---

## 3. Files to Create

```text
app/lib/design_system/
├── design_system.dart                 # barrel export
├── tokens/
│   ├── gastro_colors.dart             # raw palette (light/dark) + lane colours
│   ├── gastro_spacing.dart            # xxs..huge
│   ├── gastro_radius.dart             # sm, md, lg, pill (+ BorderRadius helpers)
│   ├── gastro_elevation.dart          # level0..2 BoxShadow lists (light/dark)
│   ├── gastro_motion.dart             # durations, curves, reduce-motion aware accessor
│   ├── gastro_breakpoints.dart        # WindowSize enum + WindowSize.of(context)
│   └── gastro_typography.dart         # TextTheme + mono / tabular styles
└── theme/
    ├── gastro_tokens.dart             # ThemeExtension<GastroTokens>
    ├── gastro_theme.dart              # GastroTheme.light() / GastroTheme.dark()
    └── theme_context_ext.dart         # context.tokens, context.colors, context.text

app/test/design_system/
├── tokens/gastro_colors_contrast_test.dart
├── tokens/no_color_literals_test.dart
├── tokens/gastro_motion_test.dart
├── tokens/gastro_breakpoints_test.dart
└── theme/gastro_theme_test.dart
```

---

## 4. Detailed Specifications

### 4.1 `GastroColors`
Static palettes `GastroColors.light` / `GastroColors.dark` with fields matching ADR-017 §3: `background, surface, surfaceVariant, onSurface, onSurfaceVariant, outline, primary, onPrimary, secondary, onSecondary, tertiary, onTertiary, error, onError`, plus `outlineVariant` (light `#D9CFC0`, dark `#3A342B`, decorative dividers only, not used as a contrast-bearing border).
- `List<Color> lanes` (6 entries from ADR-017: light `#B8321C, #2F6B3A, #A86F00 (Saffron Deep), #6B4C9A, #1F6F8B, #C25E00`; dark `#FF8A70, #8FCB97, #F2C14E, #C3A8EB, #7CC6DE, #FFB27A`) and `Color laneAt(int index)` cycling with `index % 6`.
- `ColorScheme toColorScheme(Brightness)`: maps the fields 1:1. `surfaceContainerLowest = surface`, `surfaceContainerLow = background`, `surfaceContainer = surfaceVariant`, `surfaceContainerHigh/Highest` = surfaceVariant darkened/lightened 4 %/8 % toward onSurface. `primaryContainer` = primary at 14 % over surface, `onPrimaryContainer` = primary darkened (light) / lightened (dark) for ≥ 4.5:1. Same approach for secondary/tertiary/error containers. `inverseSurface = onSurface`, `onInverseSurface = background`, `inversePrimary` = the opposite theme's primary.

### 4.2 `GastroTokens extends ThemeExtension<GastroTokens>`
Fields: `List<Color> lanes`, `Color success` (= secondary), `Color warning` (= tertiary), `Color addition` (= secondary, reserved for Phase 6), `Color removal` (= primary, reserved for Phase 6), `GastroSpacing spacing`, `GastroRadius radius`, `List<BoxShadow> elevation1`, `List<BoxShadow> elevation2`, `TextStyle mono`, `TextStyle monoSmall` (12/16), `TextStyle tabular` (bodyMedium + tabular figures). `copyWith` and `lerp` are implemented (lerp colours and shadows, snap the rest).

### 4.3 Typography (`GastroTypography.textTheme(ColorScheme)`)
Exactly the scale in ADR-017 §4. Display/headline styles use `Fraunces` (if variable: `fontVariations: [FontVariation('wght', 600), FontVariation('opsz', <size>)]`). Everything else uses `Inter`. `letterSpacing`: display/headline `-0.5`, title `0`, body `0.1`, label `0.2`. Heights are line/size ratios. `GastroTypography.mono` = JetBrainsMono 500 13/20.

### 4.4 `GastroTheme`
`ThemeData` with `useMaterial3: true`, the explicit color scheme, the text theme, `extensions: [GastroTokens…]`, `visualDensity: VisualDensity.standard`, `materialTapTargetSize: padded`, `scaffoldBackgroundColor = background`, and component themes:

| Component theme | Key values |
| --- | --- |
| `filledButtonTheme` | radius `md`, min height 48 (M) / 56 (L), `labelLarge`, horizontal padding `xl` |
| `outlinedButtonTheme` | 1 px `outline` border, same shape |
| `textButtonTheme` | primary foreground, same shape |
| `inputDecorationTheme` | filled `surface`, `OutlineInputBorder` radius `sm`, 1 px `outline`, focused 2 px `primary`, error 2 px `error`, content padding `lg/md` |
| `cardTheme` | `surface`, elevation 0, 1 px `outlineVariant` border, radius `md`, margin 0 |
| `chipTheme` | radius `sm`, `labelLarge`, `surfaceVariant` background, selected `primaryContainer` |
| `navigationBarTheme` / `navigationRailTheme` | background `surface`, indicator `primaryContainer`, selected icon `onPrimaryContainer`, labels `labelSmall`/`labelLarge` |
| `dialogTheme` / `bottomSheetTheme` | radius `lg`, `surface`, elevation2 shadows, drag handle on |
| `snackBarTheme` | `inverseSurface`, floating, radius `md` |
| `dividerTheme` | `outlineVariant`, 1 px |
| `appBarTheme` | `background`, no tint, elevation 0, scrolled-under elevation 0 with bottom 1 px `outlineVariant`, title `headlineMedium` on compact / `titleLarge` when scrolled |
| `focusColor` / `hoverColor` | primary at 12 % / 8 % |
| `pageTransitionsTheme` | `FadeForwardsPageTransitionsBuilder` (or `ZoomPageTransitionsBuilder` if unavailable) for Android/web/desktop, `CupertinoPageTransitionsBuilder` for iOS |

### 4.5 Motion & breakpoints
- `GastroMotion`: `fast 120 ms`, `base 200 ms`, `slow 320 ms`, `enter = Easing.emphasizedDecelerate`, `exit = Curves.easeInCubic`. `GastroMotion.of(context)` returns an instance with `Duration.zero` when reduce-motion is on.
- `WindowSize { compact, medium, expanded }` with `WindowSize.fromWidth(double)` (`< 600`, `< 1024`, else) and `WindowSize.of(context)` using `MediaQuery.sizeOf`. `GastroBreakpoints.maxContentWidth = 1200`.

---

## 5. Required Tests

1. **Contrast (`gastro_colors_contrast_test`):** a WCAG relative-luminance helper (`contrastRatio(Color, Color)`) asserts, for light and dark: `onSurface/background ≥ 4.5`, `onSurfaceVariant/background ≥ 4.5`, `onSurfaceVariant/surfaceVariant ≥ 4.5`, `onPrimary/primary ≥ 4.5`, `primary/background ≥ 4.5`, `onSecondary/secondary ≥ 4.5`, `secondary/background ≥ 4.5`, `onTertiary/tertiary ≥ 4.5`, `error/background ≥ 4.5`, `onError/error ≥ 4.5`, `onXContainer/xContainer ≥ 4.5` for primary/secondary/tertiary/error, `outline/background ≥ 3.0`, every lane colour vs background ≥ 3.0.
2. **Exact values:** `GastroColors.light.primary == Color(0xFFB8321C)` and so on for every ADR-017 entry (a table-driven test, so the ADR and the code cannot silently diverge).
3. **No literals:** scan `lib/**/*.dart` excluding `lib/design_system/tokens/` and generated code (`*.g.dart`, `*.freezed.dart`, `lib/core/l10n/gen/`) for `Color(0x` and `Colors.` (allow-list: `Colors.transparent`) and fail if found.
4. **Motion:** with `MediaQueryData(disableAnimations: true)` all durations are zero, otherwise the ADR values.
5. **Breakpoints:** `599 → compact`, `600 → medium`, `1023 → medium`, `1024 → expanded`.
6. **Theme:** `GastroTheme.light().extension<GastroTokens>()` is non-null. `textTheme.displayLarge.fontFamily == 'Fraunces'`, `bodyMedium.fontFamily == 'Inter'`, `colorScheme.brightness` is correct for light/dark, `GastroTokens.lerp` at `t=0/1` returns the endpoints.

---

## 6. Verification Checklist

```powershell
flutter analyze
flutter test test/design_system
```

- [ ] All contrast assertions pass for both themes.
- [ ] `main.dart` placeholder uses `GastroTheme.light()/dark()` with `ThemeMode.system` (temporary until Task 03), and the screenshot looks on-brand in both modes.
