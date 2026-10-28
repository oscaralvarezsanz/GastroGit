# Task 05 — Foundation & State Components

- **Phase:** Phase 3 — Brand Identity, Design System & App Shell
- **Area:** `app/lib/design_system/components`
- **Decision Record:** [ADR-017](../../decisions/017-brand-identity-and-design-system.md)
- **Depends On:** [Task 04](04-widgetbook-and-golden-harness.md)
- **Suggested Branch:** `feat/app-foundation-components`

---

## 1. Objective

Build the generic, brand-styled building blocks (prefix `Gg`) that every screen uses: actions, inputs, containers, overlays, feedback and the loading/empty/error state widgets. Each component ships with a Widgetbook use case (all variants) and light/dark goldens.

---

## 2. Constraints

1. Components wrap Material 3 widgets and rely on the theme from Task 02. Visual values come from tokens only (no literals, enforced by the Task 02 scan).
2. Components are **stateless and data-agnostic**: no Riverpod, no API models, no `AppFailure` (mapping failures to `GgErrorState` happens in `core/errors/failure_view.dart` in Task 07). They may read `AppLocalizations` for built-in labels (e.g. "Retry", password "Show"/"Hide").
3. Accessibility built in:
   - every interactive component has ≥ 48 × 48 dp hit area and a semantic label (required `semanticLabel` for icon-only buttons);
   - focus ring visible on keyboard focus (web/desktop): 2 px primary outline offset 2 px;
   - loading state announces with `Semantics(liveRegion: true)`.
4. Reduce-motion: shimmer and transitions use `GastroMotion.of(context)`.

---

## 3. Files to Create

```text
app/lib/design_system/components/
├── buttons/gg_button.dart            # GgButton + GgButtonVariant + GgButtonSize
├── buttons/gg_icon_button.dart
├── inputs/gg_text_field.dart
├── inputs/gg_search_field.dart
├── containers/gg_card.dart
├── containers/gg_chip.dart
├── containers/gg_avatar.dart
├── overlays/gg_dialog.dart           # showGgDialog(...)
├── overlays/gg_bottom_sheet.dart     # showGgBottomSheet(...)
├── feedback/gg_snackbar.dart         # showGgSnackbar(context, message, {GgTone tone, action})
├── feedback/gg_banner.dart
├── states/gg_empty_state.dart
├── states/gg_error_state.dart
├── states/gg_skeleton.dart           # GgSkeleton.box / .line / .circle + GgSkeletonList
├── states/gg_loading_indicator.dart
├── illustrations/gg_illustration.dart # enum GgIllustrationType → SVG from Task 01, tinted onSurface
└── gg_tone.dart                      # enum GgTone { neutral, info, success, warning, error }

app/widgetbook/lib/foundations/…  and  app/widgetbook/lib/states/…   # one use-case file per component
app/test/design_system/components/…                                    # widget tests
app/test/goldens/design_system/components/…                            # golden tests
```

---

## 4. Detailed Specifications

| Component | API (key params) | Behaviour & styling |
| --- | --- | --- |
| `GgButton` | `label`, `onPressed`, `variant` (`primary`, `secondary`, `tonal`, `ghost`, `destructive`), `size` (`m` 48 / `l` 56), `icon?`, `trailingIcon?`, `isLoading`, `expand` | primary = FilledButton (Tomato); secondary = OutlinedButton; tonal = FilledButton.tonal (primaryContainer); ghost = TextButton; destructive = FilledButton with Beet. `isLoading` keeps the width, replaces the content with a 20 px spinner, disables taps and sets semantics "Loading". `onPressed == null` → disabled (38 % opacity content). |
| `GgIconButton` | `icon`, `onPressed`, **required** `semanticLabel`, `variant` (`standard`, `filled`, `tonal`, `outlined`), `tooltip?` (defaults to semanticLabel) | 48 dp target, 24 dp icon |
| `GgTextField` | `label`, `controller`, `hint?`, `helper?`, `errorText?`, `obscure` (adds Show/Hide toggle), `prefixIcon?`, `textInputAction`, `keyboardType`, `autofillHints`, `onSubmitted`, `maxLength?`, `monospace` | label above the field (not floating) in `labelLarge`. Error text in Beet with `error` icon. `monospace: true` uses `tokens.mono` (handles, branch names). |
| `GgSearchField` | `controller`, `hint`, `onChanged` (debounced 300 ms internally), `onClear` | pill radius, search icon prefix, clear button when not empty |
| `GgCard` | `child`, `onTap?`, `padding` (default `lg`), `selected` | flat with outlineVariant border; hover → elevation1 (web/desktop); selected → 2 px primary border; `onTap` adds an InkWell with radius `md` and button semantics |
| `GgChip` | `label`, `icon?`, `selected?`, `onSelected?`, `tone` | filter/assist chip styles, radius `sm` |
| `GgAvatar` | `name`, `seed` (handle), `size` (32/40/56), `imageUrl?` | initials (max 2) on a lane colour picked from `seed.hashCode % 6`, text colour chosen for ≥ 4.5:1. Semantics = name. |
| `showGgDialog` | `title`, `content`, `primaryAction`, `secondaryAction?`, `destructive` | radius `lg`, max width 480, actions right-aligned (stacked on compact when they don't fit) |
| `showGgBottomSheet` | `builder`, `title?`, `isScrollControlled` | drag handle, radius `lg` top, safe-area padding |
| `showGgSnackbar` | `message`, `tone`, `actionLabel?`, `onAction?` | floating, inverseSurface, icon per tone (error tone uses the Beet icon) |
| `GgBanner` | `message`, `tone`, `icon?`, `action?`, `onDismiss?` | full-width strip under the app bar: warning tone = Saffron container (used for offline), error = Beet container. `Semantics(liveRegion: true)`. |
| `GgEmptyState` | `illustration` (`GgIllustrationType`), `title`, `message?`, `actionLabel?`, `onAction?` | centred, illustration max 200 px wide (hidden when height < 360), title `headlineMedium`, message `bodyLarge` muted |
| `GgErrorState` | `title`, `message`, `onRetry?`, `illustration` (default `error`), `compact` | full and compact (inline row) variants. Retry uses `GgButton.secondary`. |
| `GgSkeleton` | `.box(w,h)`, `.line(width%)`, `.circle(d)`; `GgSkeletonList(itemBuilder, count)` | surfaceVariant base with a moving highlight (1.2 s loop), static when reduce motion is on, `ExcludeSemantics` + a single "Loading" label on the list |
| `GgLoadingIndicator` | `size`, `label?` | primary-coloured circular indicator, optional label below |

---

## 5. Required Tests

**Widget tests** (per component, light theme, `en`):
1. `GgButton`: tap fires `onPressed`; `isLoading` blocks taps, keeps the size and exposes "Loading" semantics; disabled when `onPressed` is null; each variant uses the expected colours (primary → `colorScheme.primary`, destructive → `colorScheme.error`).
2. `GgIconButton`: missing `semanticLabel` does not compile (required param); tap target ≥ 48 dp (`meetsGuideline(androidTapTargetGuideline)`).
3. `GgTextField`: obscure toggle switches visibility and its semantics label (Show/Hide password); `errorText` renders with the error colour and an icon; `monospace` uses JetBrainsMono.
4. `GgSearchField`: `onChanged` fires once after 300 ms for rapid typing (`fakeAsync`); clear resets the text and calls `onClear`.
5. `GgAvatar`: `"Oscar Álvarez"` → `"OÁ"`; `"oscar"` → `"O"`; same seed → same colour.
6. `GgSkeleton`: with `disableAnimations: true` no ticker is active (`tester.hasRunningAnimations == false`).
7. `GgEmptyState` / `GgErrorState`: retry/CTA callbacks fire; the illustration is hidden under 360 px height.

**Goldens** (`gastroGoldenGroup`, light + dark): every button variant × size × {enabled, disabled, loading}, the text field {empty, filled, error, obscure, monospace}, search field, card {default, selected}, chips, avatars, banner tones, snackbar tones, dialog, empty state, error state {full, compact}, skeleton list (static frame).

---

## 6. Verification Checklist

```powershell
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
```

- [ ] Every component has a Widgetbook use case with knobs for its main params.
- [ ] Developer visual review of the Widgetbook build (light/dark, es/en, text scale 2.0) approved.
