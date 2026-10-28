# Task 06 — Domain Components

- **Phase:** Phase 3 — Brand Identity, Design System & App Shell
- **Area:** `app/lib/design_system/domain`
- **Decision Record:** [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-006](../../decisions/006-quantities-and-units.md), [ADR-007](../../decisions/007-ingredients-identity-and-model.md), [ADR-008](../../decisions/008-cooking-steps-and-temperature.md), [ADR-011](../../decisions/011-commit-model-and-merkle-hashing.md), [ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md)
- **Depends On:** [Task 05](05-foundation-and-state-components.md)
- **Suggested Branch:** `feat/app-domain-components`

---

## 1. Objective

Build the GastroGit-specific widgets that render the versioning domain consistently across Phase 4 screens: ingredients, quantities, steps, commits, branches, hashes, recipe addresses, chefs and visibility. They take **plain view data** (small immutable UI models defined here), not generated API DTOs, so they stay reusable and testable in Widgetbook with the Carbonara showcase data.

---

## 2. Constraints

1. UI models live in `lib/design_system/domain/models/` as freezed classes, independent of `gastrogit_api`. Task 07 repositories / Phase 4 features map DTOs → these models.
2. **Quantity formatting is presentation only.** It never converts units (authored units are preserved, ADR-006). Amounts use the locale's decimal separator (`intl` `NumberFormat`), at most 3 decimals, trailing zeros stripped.
3. Monospace (`tokens.mono`) only for hashes, branch names and `owner/slug` addresses (ADR-017 §1).
4. Colour is never the only signal: lane colours are always accompanied by the branch name. Anchor/optional flags have both an icon and a text/semantic label.

---

## 3. Files to Create

```text
app/lib/design_system/domain/
├── models/
│   ├── quantity_view.dart        # {double? amount, String unitCode}
│   ├── ingredient_view.dart      # {slug, name, QuantityView quantity, String? preparation, bool optional, bool anchor}
│   ├── step_view.dart            # {String id, int number, String instruction, int? durationSeconds, TemperatureView? temperature}
│   ├── temperature_view.dart     # {int degrees, TemperatureUnitView unit (c|f)}
│   ├── commit_view.dart          # {String hash, String message, String? authorHandle, String? authorName, DateTime createdAt, bool isMerge}
│   └── branch_view.dart          # {String name, bool isDefault, int laneIndex}
├── formatters/
│   ├── quantity_formatter.dart   # String format(QuantityView, AppLocalizations, Locale)
│   ├── duration_formatter.dart   # 90 s → "1 min 30 s"; 3600 → "1 h"
│   └── relative_time_formatter.dart # "just now", "5 min ago", "yesterday", date beyond 7 days
├── quantity_chip.dart
├── ingredient_row.dart
├── step_card.dart
├── commit_hash.dart
├── commit_node.dart
├── branch_pill.dart
├── recipe_address.dart
├── chef_chip.dart
└── visibility_badge.dart

app/widgetbook/lib/domain/…          # use cases fed by fixtures/carbonara_fixtures.dart
app/widgetbook/lib/fixtures/carbonara_fixtures.dart   # mirrors the Phase 2 seeder (c1..c4, 3 branches)
app/test/design_system/domain/…       # formatter unit tests + widget tests
app/test/goldens/design_system/domain/…
```

---

## 4. Detailed Specifications

### 4.1 Quantity formatting (`QuantityFormatter`)
| `unitCode` | en | es |
| --- | --- | --- |
| `mg`, `g`, `kg`, `ml`, `cl`, `dl`, `l` | `320 g`, `0.15 kg` | `320 g`, `0,15 kg` |
| `tsp` / `tbsp` / `cup` | `1 tsp`, `2 tbsp`, `1.5 cups` | `1 cdta`, `2 cda`, `1,5 tazas` |
| `unit` | `×3` | `×3` |
| `pc` | `2 pcs` | `2 uds` |
| `clove` / `slice` / `pinch` | `1 clove`, `2 slices`, `1 pinch` | `1 diente`, `2 lonchas`, `1 pizca` |
| `to_taste` | `to taste` | `al gusto` |
| unknown code | `<amount> <code>` (log a warning) | same |

Non-metric labels use ICU plurals from ARB (`unitClove{count}` …). A non-breaking space separates amount and unit.

### 4.2 Components
| Component | API | Rendering |
| --- | --- | --- |
| `QuantityChip` | `QuantityView quantity`, `emphasis` (`normal`/`strong`) | `tokens.tabular`, surfaceVariant pill radius `sm`, min width 56 for column alignment; `to_taste` in italic muted |
| `IngredientRow` | `IngredientView ingredient`, `dense`, `onTap?` | `[QuantityChip] Name` + preparation in muted `bodyMedium` on a second line. Anchor: a Saffron `anchor` icon + semantics "anchor ingredient". Optional: an "optional" `GgChip` (neutral tone). Row min height 48. Semantics reads "320 grams Spaghetti, anchor ingredient". |
| `StepCard` | `StepView step`, `selected`, `onTap?` | step number in a 32 px Fraunces numeral circle (primaryContainer), instruction `bodyLarge`, meta row with `timer` icon + duration and `thermostat` icon + `180 °C` / `356 °F`. Meta row hidden when both are null. |
| `CommitHash` | `String hash`, `length` (default 7), `copyable` (default true) | mono text in a subtle surfaceVariant box; tap copies the **full** hash to the clipboard and shows a "Copied" snackbar; semantics reads characters separated ("commit a 3 f 8 a 8 0") plus the hint "double tap to copy" |
| `CommitNode` | `CommitView commit`, `Color laneColor`, `isHead`, `branches` (`List<BranchView>` pointing here), `onTap?` | left: 16 px lane-coloured dot (ring + filled centre if `isHead`, double ring if `isMerge`), with optional top/bottom connector lines (`showTopLine`, `showBottomLine`). Right: message (`titleMedium`, 2 lines max), meta row `CommitHash · @author · 5 min ago`, then the `BranchPill`s. This is the row building block for the Phase 4 graph. |
| `BranchPill` | `BranchView branch`, `selected`, `onTap?` | pill radius, 2 px lane-coloured border + lane-tinted (12 %) background, `branch` glyph, mono name. Default branch shows a small "default" label. Selected → filled lane colour with an accessible on-colour. |
| `RecipeAddress` | `ownerHandle`, `slug`, `onOwnerTap?` | mono `oscar/carbonara-clasica`. The owner part is tappable when `onOwnerTap` is set. Ellipsis in the middle of the slug if it overflows. |
| `ChefChip` | `handle`, `displayName?`, `onTap?` | `GgAvatar` 32 + display name (or `@handle`). A null author (deleted chef, ADR-014) renders a neutral avatar and "Deleted chef" / "Chef eliminado". |
| `VisibilityBadge` | `bool isPublic` | `public` icon + "Public" (Basil container) / `lock` icon + "Private" (surfaceVariant) |

### 4.3 Carbonara fixtures (Widgetbook + goldens)
Mirror the Phase 2 seeder: ingredients `Spaghetti 320 g [anchor]`, `Guanciale 150 g` (prep "cut into strips"), `Pecorino Romano 50 g`, `Egg yolk ×4`, `Black pepper to taste`, plus an optional `Grana Padano 20 g`. Three steps with durations/temperatures. Commits c1–c4 with the seeder messages. Branches `main` (default, lane 0), `exp/more-pepper` (lane 1), `exp/grana-padano-40` (lane 2).

---

## 5. Required Tests

1. **`quantity_formatter_test`** (table-driven, en + es): every row in §4.1, plus `0.150 kg` → `0.15 kg` / `0,15 kg`, `1.0 cup` → `1 cup`, `2 cup` → `2 cups` / `2 tazas`, `null` amount + `to_taste` → `to taste` / `al gusto`.
2. **`duration_formatter_test`**: `45 → 45 s`, `90 → 1 min 30 s`, `600 → 10 min`, `3600 → 1 h`, `5400 → 1 h 30 min` (en/es).
3. **`relative_time_formatter_test`** with an injected clock: < 1 min, minutes, hours, yesterday, > 7 days → localised short date.
4. **Widget tests:** `CommitHash` copies the full 64-char hash and shows the snackbar; `IngredientRow` semantics label includes "anchor ingredient" for the anchor; `StepCard` hides the meta row when there is no duration/temperature; `ChefChip` with a null handle shows "Deleted chef"; `BranchPill` selected state passes the contrast check (`textContrastGuideline`).
5. **Goldens** (light + dark, en + es where text differs): QuantityChip all unit families, IngredientRow (anchor, optional, with preparation), StepCard (all meta combinations), CommitNode (normal, head, merge, with branch pills), BranchPill (6 lanes, default, selected), RecipeAddress (short + overflow), ChefChip (normal, deleted), VisibilityBadge.

---

## 6. Verification Checklist

```powershell
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
```

- [ ] Widgetbook `Domain/` folder shows a "Carbonara" composite use case (ingredient list + steps + 4 commit nodes) for the visual review.
- [ ] Developer visual review approved.
