# Task 01 — Brand Assets (Logo, App Icons, Splash, Fonts, Illustrations)

- **Phase:** Phase 3 — Brand Identity, Design System & App Shell
- **Area:** `app/assets`, platform runners (`android/`, `ios/`, `web/`)
- **Decision Record:** [ADR-017](../../decisions/017-brand-identity-and-design-system.md)
- **Depends On:** —
- **Suggested Branch:** `feat/app-brand-assets`

---

## 1. Objective

Produce the GastroGit brand assets defined in ADR-017 as source SVGs, bundle the three OFL font families, and wire the app icon, splash screen, web favicon/PWA manifest and app display name on every platform. The placeholder app (`lib/main.dart`) launches with the new icon and splash on iOS, Android and web.

---

## 2. Constraints

1. **SVG is the source of truth.** Every raster (PNG icons, splash images) is generated from the SVGs in `app/assets/brand/`. Rasters are never edited by hand. Regeneration is scripted (`flutter_launcher_icons`, `flutter_native_splash`, plus `app/tool/brand/export_icons.ps1` for the 1024 px / maskable masters from SVG, e.g. via `rsvg-convert` or Inkscape CLI. Document the tool used in the script header).
2. **Fonts are bundled, never fetched at runtime** (no `google_fonts` package). Only the weights listed below are shipped. Include each family's `OFL.txt` license next to the files and register them with `LicenseRegistry` (done in Task 03).
3. **Exact colours from ADR-017 only:** Tomato `#B8321C`, Paper `#FBF7F0`, Cast Iron `#17140F`, Ink `#1F1B16`, Saffron `#E0A526`.
4. **Glyph grid:** custom icons are 24 × 24 viewBox, 2 px stroke, round caps/joins, no fills except where specified. They must align visually with Material Symbols Rounded (weight 400).
5. **Visual review gate:** before merging, export a one-page `app/assets/brand/preview.png` (symbol, wordmark light/dark, icon at 1024/180/48 px, glyphs, illustrations) and get developer approval.

---

## 3. Files to Create / Modify

```text
app/
├── assets/
│   ├── brand/
│   │   ├── symbol.svg                 # Fork Graph, Ink, transparent bg
│   │   ├── symbol_mono.svg            # single colour (currentColor) for themed icons
│   │   ├── wordmark_light.svg         # "Gastro"+"Git" in Ink, outlined text (no font dependency)
│   │   ├── wordmark_dark.svg          # same in #F3EDE3
│   │   ├── app_icon.svg               # 1024 master: Tomato rounded square + Paper symbol
│   │   ├── app_icon_foreground.svg    # Android adaptive foreground (symbol inside 66 % safe zone)
│   │   ├── app_icon_background.svg    # solid Tomato
│   │   ├── app_icon_maskable.svg      # web maskable (symbol inside 80 % safe circle)
│   │   ├── splash_light.svg / splash_dark.svg
│   │   └── preview.png
│   ├── icons/                         # commit, branch, fork, merge, history, recipe_repo .svg
│   ├── illustrations/                 # empty_recipes, empty_search, offline, error, not_found, welcome .svg
│   ├── fonts/
│   │   ├── fraunces/  Fraunces-SemiBold.ttf, OFL.txt
│   │   ├── inter/     Inter-Regular.ttf, Inter-Medium.ttf, Inter-SemiBold.ttf, OFL.txt
│   │   └── jetbrains_mono/ JetBrainsMono-Medium.ttf, OFL.txt
│   └── generated/                     # PNG exports used by icon/splash tools (committed)
├── tool/brand/export_icons.ps1
├── flutter_launcher_icons.yaml
├── flutter_native_splash.yaml
├── pubspec.yaml                       # assets, fonts, dev deps flutter_launcher_icons, flutter_native_splash; dep flutter_svg
├── web/index.html, web/manifest.json  # name, theme_color #B8321C, background_color #FBF7F0, icons
├── android/app/src/main/AndroidManifest.xml   # android:label="GastroGit"
└── ios/Runner/Info.plist                      # CFBundleDisplayName = GastroGit
```

> If static Fraunces SemiBold is not distributed, use the variable `Fraunces[SOFT,WONK,opsz,wght].ttf` and set `FontVariation('wght', 600)` / `opsz` in Task 02. Record which file was used in this task's PR.

---

## 4. Detailed Specifications

### 4.1 Symbol "Fork Graph" (`symbol.svg`)
- Viewbox `0 0 96 96`. A vertical fork: a handle (rounded stroke, 8 px wide) from y=92 up to y=52, splitting into **three tines** (left, centre, right) that curve upward like branch lines in a commit graph. The centre tine is straight, the side tines leave the handle with a smooth S-curve.
- Each tine ends in a **filled circle** (commit node, r=6) at y≈14. Add one extra node on the centre tine at y≈36 so it reads as a history line.
- Stroke 6 px, round caps/joins, colour Ink `#1F1B16`. Optional accent: the top node of the centre tine in Saffron `#E0A526` (only in the full-colour symbol, not the mono version).
- Must stay legible at 16 px (favicon): test the export at 16/32/48 px and simplify (drop the middle node) for `favicon-16.png` if needed.

### 4.2 Wordmark
- `Gastro` in Fraunces SemiBold + `Git` in JetBrains Mono Medium, baseline-aligned, optical kerning, cap-height matched (scale mono ≈ 0.92×). Convert text to outlines so the SVG does not depend on installed fonts.
- Lockups: horizontal (symbol left of wordmark, gap = 0.5 × symbol height) used on the Welcome screen and the expanded navigation rail.

### 4.3 App icon & platforms
- `flutter_launcher_icons.yaml`: `android: true`, `ios: true`, `remove_alpha_ios: true`, `adaptive_icon_background: "#B8321C"`, `adaptive_icon_foreground: assets/generated/app_icon_foreground.png`, `adaptive_icon_monochrome: assets/generated/symbol_mono.png`, `web: generate: true, background_color: "#FBF7F0", theme_color: "#B8321C"`.
- `flutter_native_splash.yaml`: `color: "#FBF7F0"`, `image: assets/generated/splash_light.png`, `color_dark: "#17140F"`, `image_dark: assets/generated/splash_dark.png`, `android_12` section with the same values and icon background, `web: true`.
- App display name **GastroGit** on Android (`android:label`), iOS (`CFBundleDisplayName`) and web (`<title>`, manifest `name`/`short_name`).

### 4.4 Custom glyphs (`assets/icons/`)
| File | Drawing |
| --- | --- |
| `commit.svg` | horizontal line with a ring node (r=4) in the middle |
| `branch.svg` | vertical line with a second line curving off to the upper right, 3 nodes |
| `fork.svg` | the simplified Fork Graph (3 tines, no extra node) |
| `merge.svg` | two lines converging into one, node at the junction |
| `history.svg` | vertical line with 3 stacked nodes and a small clock arc |
| `recipe_repo.svg` | an open book whose spine is a commit line with 2 nodes |

### 4.5 Illustrations (`assets/illustrations/`)
240 × 180 viewBox, 2.5 px Ink line art, one accent fill (Saffron or Tomato at most 15 % of the area), transparent background. They must work on both Paper and Cast Iron. Use `currentColor` for the lines so Task 05 can tint them with `onSurface`, and keep the accent as a fixed colour.

| File | Subject |
| --- | --- |
| `welcome.svg` | a cutting board with a commit graph drawn like herb sprigs |
| `empty_recipes.svg` | an empty pan with a single sprig of basil (Basil accent) |
| `empty_search.svg` | a magnifying glass over a cookbook |
| `offline.svg` | a pot with a disconnected plug cord |
| `error.svg` | slightly burnt toast (Tomato accent) |
| `not_found.svg` | an empty plate with a fork and a question-mark-shaped noodle |

---

## 5. Required Tests

- `test/brand/brand_assets_test.dart`:
  1. Every asset path declared in a `BrandAssets` constants class (`lib/design_system/brand_assets.dart`) exists in the asset bundle (`rootBundle.load` succeeds).
  2. Every SVG in `assets/brand`, `assets/icons` and `assets/illustrations` parses with `flutter_svg` (`SvgPicture` renders without exceptions in a widget test).
- Existing `app_smoke_test.dart` still passes.

---

## 6. Verification Checklist

Run from `app/`:

```powershell
dart run flutter_launcher_icons
dart run flutter_native_splash:create
flutter analyze
flutter test
flutter build web --release
```

- [ ] Icon and splash are correct on the Android emulator (light + dark, Android 12+ splash, themed monochrome icon), the iOS simulator and the web (favicon, PWA install icon).
- [ ] App name shows as "GastroGit" on all platforms.
- [ ] `preview.png` approved by the developer.
- [ ] OFL license files present for all three font families.
