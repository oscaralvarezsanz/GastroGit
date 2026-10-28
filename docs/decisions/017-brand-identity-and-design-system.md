# ADR-017: Brand identity and design system ("kitchen meets terminal")

- **Status:** Accepted
- **Date:** 2026-10-28
- **Gate:** G4 (UX) / D7 (product name)
- **Feature / Phase:** Phase 3 – Brand Identity, Design System & App Shell

## Context

The developer is backend-focused and the agent owns frontend quality (`PROJECT_PLAN.md` §0). The app needs a recognisable identity from the first screen. It must be accessible (WCAG AA), work in light and dark mode, render consistently on iOS, Android and web (ADR-002), and support the custom-drawn widgets that come later (commit graph in Phase 4, diff viewer in Phase 6).

## Decision

### 1. Name & concept
- **Product name: GastroGit** (closes D7). It is already used for packages (`com.gastrogit`), the repo and the API.
- **Concept: "kitchen meets terminal", warm editorial.** A cookbook on cream paper with a developer's precise margin notes. Serif headings and food colours carry the warmth. Monospace is reserved for meaningful technical tokens (commit hashes, branch names, `owner/slug` addresses), never body text.

### 2. Logo, icon, splash
- **Symbol "Fork Graph":** a dinner fork whose three tines are branch lines, each ending in a round commit node. The lines join into the handle (shared history).
- **Wordmark:** `Gastro` (Fraunces SemiBold) + `Git` (JetBrains Mono Medium), same colour.
- **App icon:** cream (`#FBF7F0`) symbol on a Tomato (`#B8321C`) rounded square. Android adaptive (foreground/background + monochrome), iOS 1024 px master, web favicon + PWA maskable icons.
- **Splash:** symbol centred on Paper (light) / Cast Iron (dark).
- Source of truth: hand-authored SVGs in `app/assets/brand/`. Rasters are generated from them.

### 3. Colour palette (all text pairs WCAG AA verified)

| Role | Name | Light | Dark |
| --- | --- | --- | --- |
| Background | Paper / Cast Iron | `#FBF7F0` | `#17140F` |
| Surface | Plate | `#FFFFFF` | `#211D17` |
| Surface variant | Parchment / Ember | `#F2EBDF` | `#2C2720` |
| Text (onSurface) | Ink | `#1F1B16` | `#F3EDE3` |
| Text muted (onSurfaceVariant) | Ink 60 | `#5E554A` | `#B7AC9C` |
| Outline | Crust | `#8F8576` | `#7A7062` |
| Primary / onPrimary | Tomato | `#B8321C` / `#FFFFFF` | `#FF8A70` / `#3B0A02` |
| Secondary / onSecondary | Basil | `#2F6B3A` / `#FFFFFF` | `#8FCB97` / `#0B2410` |
| Tertiary / onTertiary | Saffron | `#E0A526` / `#1F1B16` | `#F2C14E` / `#1F1B16` |
| Error / onError | Beet | `#8E1B3A` / `#FFFFFF` | `#FF8FA8` / `#3B0712` |

Measured contrast: Ink/Paper 16.0, Ink 60/Paper 6.8, Tomato/Paper 5.6, white/Tomato 6.0, white/Basil 6.4, Ink/Saffron 7.8, Beet/Paper 8.3, Crust/Paper 3.4 (UI). Dark: text 15.8, muted 8.2, Tomato 8.0, onPrimary/Tomato 7.4, Basil 9.8, Saffron 10.9, Beet 8.5, Crust 3.8 (UI).

**Branch lane colours** (assigned in order, cycling): Tomato, Basil, Saffron, Plum `#6B4C9A` / `#C3A8EB`, Ocean `#1F6F8B` / `#7CC6DE`, Paprika `#C25E00` / `#FFB27A`. Lanes are graphical objects and must reach ≥ 3:1 against the background (WCAG 1.4.11). Light Saffron `#E0A526` only reaches 2.05:1 on Paper, so the **light-theme Saffron lane uses "Saffron Deep" `#A86F00`** (3.98:1). Dark lanes all exceed 7.9:1. Lanes are always shown together with the branch name, never by colour alone.

**The red rule:** Tomato is the brand colour and (in Phase 6) the "removed/reduced" diff colour. **Errors always use Beet plus an icon.** Diff and state meaning is never conveyed by colour alone; it is always paired with a sign (`+`/`−`) or an icon.

### 4. Typography
Bundled OFL fonts (no runtime Google Fonts fetching):

| Style | Font | Size/line (sp) |
| --- | --- | --- |
| displayLarge | Fraunces 600 | 40/48 |
| headlineLarge | Fraunces 600 | 32/40 |
| headlineMedium | Fraunces 600 | 26/32 |
| titleLarge | Inter 600 | 20/28 |
| titleMedium | Inter 600 | 16/24 |
| bodyLarge | Inter 400 | 16/24 |
| bodyMedium | Inter 400 | 14/20 |
| labelLarge | Inter 500 | 14/20 |
| labelSmall | Inter 500 | 12/16 |
| mono (extension) | JetBrains Mono 500 | 13/20 |

Quantities use Inter tabular figures (`FontFeature.tabularFigures()`). All styles must survive 200 % text scale without clipping.

### 5. Iconography & illustration
- Material Symbols Rounded (weight 400, opsz 24) via `material_symbols_icons`.
- Custom 24 px / 2 px-stroke SVG glyphs: `commit`, `branch`, `fork`, `merge`, `history`, `recipe_repo`.
- Line illustrations in Ink with one Saffron or Tomato accent fill: `empty_recipes`, `empty_search`, `offline`, `error`, `not_found`, `welcome`.

### 6. Tone of voice
Friendly, short and confident. At most one light git/kitchen pun per screen, none in blocking error messages. Spanish and English are written natively, not translated word for word. Reference strings:

| Key | en | es |
| --- | --- | --- |
| `emptyMyRecipes` | No recipes yet. Every great dish starts with a first commit. | Aún no tienes recetas. Todo gran plato empieza con un primer commit. |
| `errorNonFastForward` | This branch moved on while you were cooking. Review the latest version before saving. | Esta rama avanzó mientras cocinabas. Revisa la última versión antes de guardar. |
| `offlineBanner` | You're offline. Showing recipes you've already opened. | Sin conexión. Mostrando recetas que ya has abierto. |
| `errorGeneric` | Something burned on our side. Try again in a moment. | Algo se ha quemado por nuestra parte. Inténtalo de nuevo en un momento. |

### 7. Design tokens
- **Spacing (4-pt):** `xxs 2`, `xs 4`, `sm 8`, `md 12`, `lg 16`, `xl 24`, `xxl 32`, `xxxl 48`, `huge 64`.
- **Radius:** `sm 6` (chips, inputs), `md 12` (cards, buttons), `lg 20` (sheets, dialogs), `pill 999`.
- **Elevation:** flat with 1 px Crust outlines by default. Level 1 (`Ink` 8 % blur 8 y 2) and level 2 (`Ink` 12 % blur 24 y 8) only for raised/hover cards and menus/sheets.
- **Motion:** `fast 120 ms`, `base 200 ms`, `slow 320 ms`. Enter with `Easing.emphasizedDecelerate`, exit with `Curves.easeInCubic`. With reduce-motion (`MediaQuery.disableAnimations`), all durations are 0 and shimmer is static.
- **Tap target:** ≥ 48 × 48 dp.
- **Breakpoints:** compact `< 600`, medium `600–1023`, expanded `≥ 1024`. Max content width `1200`.

### 8. Component library (Phase 3 scope)
- **Foundations:** `GgButton` (primary/secondary/tonal/ghost/destructive; M/L; loading), `GgIconButton`, `GgTextField`, `GgSearchField`, `GgCard`, `GgChip`, `GgAvatar`, `GgDialog`, `GgBottomSheet`, `GgSnackbar`, `GgBanner`.
- **States:** `GgEmptyState`, `GgErrorState`, `GgSkeleton`, `GgLoadingIndicator`.
- **Domain:** `IngredientRow`, `QuantityChip`, `StepCard`, `CommitNode`, `BranchPill`, `CommitHash`, `RecipeAddress`, `ChefChip`, `VisibilityBadge`.
- Diff components → Phase 6. Full commit-graph painter → Phase 4.

## Alternatives considered

- **Terminal-first (dark default, neon, monospace-heavy):** distinctive, but cold for a cooking audience and harder to read for long recipes.
- **Clean minimal (neutral + one accent):** safe, but no recognisable identity.
- **Seed-generated Material 3 scheme:** loses the exact brand colours and the controlled contrast pairs.
- **CommitCook / Fork & Knife names:** rejected in favour of the name already used across the codebase.

## Consequences

- One exact palette and token set drives the theme, goldens and Widgetbook. Brand changes go through a new ADR.
- Bundled fonts add roughly 1 MB to the app but give offline, privacy-friendly and golden-stable rendering.
- Phase 6 diff widgets must follow the red rule (sign or icon plus colour).
