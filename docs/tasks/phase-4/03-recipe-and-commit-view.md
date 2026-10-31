# Task 03 — Recipe View & Historical Commit View

- **Phase:** Phase 4 — MVP Features in the App
- **Area:** `app/lib/features/recipes/presentation/detail`
- **Decision Record:** [ADR-006](../../decisions/006-quantities-and-units.md)–[ADR-011](../../decisions/011-commit-model-and-merkle-hashing.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)
- **Depends On:** [Task 01](01-culinary-domain-services-and-repositories.md), [Task 02](02-explore-and-my-recipes.md)
- **Suggested Branch:** `feat/app-recipe-and-commit-view`

---

## 1. Objective

Replace `RecipeDetailPlaceholderScreen` (`/:owner/:slug` and `/:owner/:slug/tree/:branch`) and `CommitDetailPlaceholderScreen` (`/:owner/:slug/commits/:hash`) with the rich culinary Recipe & Commit Views specified in [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md):

1. **Dual-Layer Recipe Header ("Kitchen First, Git Under the Hood"):**
   - Displays `RecipeAddress` (`oscar/carbonara-clasica`), dish title (`Fraunces`), description, `ChefChip`, and `VisibilityBadge`.
   - Active **Variant (Branch) bar**: shows the current `BranchPill` (with *"Original"* subtitle on the default branch), a **Timeline (`History`)** button, and—when the signed-in user is the recipe owner—an **Edit Dish / New Iteration** button plus an owner overflow menu (*Toggle Public/Private*, *Delete recipe* with confirmation).
2. **Read-Only Display Scaling & Baker's Percentage Bar (ADR-019 §5):**
   - Quick multiplier chips (`0.5×`, `1×`, `2×`) and a `− / +` servings adjuster (`DisplayScalingService`).
   - When the snapshot contains a mass-based `anchor: true` ingredient, shows a **`⚖️ Baker's %` toggle** that displays each mass ingredient's percentage relative to the anchor (`100%`) alongside `IngredientRow`.
3. **Connected Step Blocks (`ConnectedStepCard`, ADR-019 §4):**
   - Renders `CookingStep.instruction` using `ConnectedStepParser`:
     - `@<slug>` mentions render as interactive inline pills (`@Guanciale · 150 g`) that automatically reflect the current (or scaled!) quantity from the ingredient list; tapping an `@ingredient` pill highlights/scrolls to or shows a tooltip for that ingredient.
     - Inline `[8 min]` timer tokens and `160°C` temperature tokens render as distinct Basil (`⏱`) and Saffron (`🌡`) inline pills alongside the step's metadata footer.
4. **Historical Commit View (`/:owner/:slug/commits/:hash`) & Culinary Visual Diff Card (ADR-019 §2, §3):**
   - Displays a historical banner showing the commit's `CommitHash`, timestamp, author, **What changed?** headline, and—when present—the **Chef's Tasting Note (Why)** callout box.
   - If the commit has a `parentId`, lazily fetches the parent commit and renders the **`CulinaryVisualDiffCard`** (*Ingredient Shift Chips* + *Technique Delta Highlights*) comparing this iteration against its parent.

---

## 2. Constraints

1. **Read-Only Scaling Never Mutates the Commit:**
   - Selecting `0.5×`, `2×`, or adjusting servings updates local view state only and displays a clear *"Scaled preview (2×)"* indicator with a 1-tap *Reset to 1×* button.
2. **Colour + Symbol Accessibility (ADR-017 §3, ADR-019 §2):**
   - Every chip inside `CulinaryVisualDiffCard` pairs colour with an explicit symbol (`+` for added/increased in Basil, `−` for removed/decreased in Tomato, `⇄` for swapped/blended in Saffron, `🌡` for temperature delta, `⏱` for timing delta).
3. **Responsive Layout:**
   - On `compact` (`< 600`): single-column scroll with Metadata → Ingredients → Steps (or sticky section tabs).
   - On `expanded` (`>= 1024`): 2-column culinary book layout (sticky Ingredients + Scaling/Baker's % card on the left `380 px`, Connected Step Blocks on the right).

---

## 3. Files to Create / Modify

```text
app/lib/features/recipes/presentation/
├── widgets/
│   ├── cooking_metadata_bar.dart            # servings, prep/cook/total time, difficulty chip, chef's headnote
│   ├── scaling_and_bakers_bar.dart          # 0.5x / 1x / 2x / servings stepper + Baker's % toggle
│   ├── connected_step_card.dart             # renders StepView with inline @ingredient (live qty), [timer], temp pills
│   ├── tasting_note_callout.dart            # warm editorial callout for "Why? / Tasting Note"
│   └── culinary_visual_diff_card.dart       # Ingredient Shift Chips + Technique Delta Highlights (reused in Task 05)
├── controllers/
│   ├── recipe_detail_controller.dart        # loads RecipeDetail + active branch head CommitDetail + BranchView list
│   └── commit_detail_controller.dart        # loads CommitDetail + optional parent CommitDetail + CulinaryVisualDiff
├── recipe_detail_screen.dart                # replaces RecipeDetailPlaceholderScreen
└── commit_detail_screen.dart                # replaces CommitDetailPlaceholderScreen

app/lib/core/routing/app_router.dart         # wire RecipeDetailScreen & CommitDetailScreen
app/widgetbook/lib/features/recipes/
├── recipe_detail_use_case.dart
└── culinary_visual_diff_card_use_case.dart
app/test/features/recipes/presentation/
├── connected_step_card_test.dart
├── culinary_visual_diff_card_test.dart
├── recipe_detail_screen_test.dart
└── commit_detail_screen_test.dart
app/test/goldens/features/recipes/
└── recipe_and_commit_view_golden_test.dart
```

---

## 4. Detailed Specifications

### 4.1 `CulinaryVisualDiffCard` (Shared between Commit View & Commit Composer)
- Props: `CulinaryVisualDiff diff`, `String? parentShortHash`, `bool initiallyExpanded = true`.
- Sections:
  1. **Ingredient Shifts (`diff.ingredientShifts`):**
     - `swapped` / `blended`: Saffron left-border pill with `⇄` badge, e.g. `⇄ Pecorino Romano 50 g → Pecorino 30 g + Grana Padano 20 g`.
     - `quantityChanged`: Basil (`+`) or Tomato (`−`) left-border pill with tabular figures, e.g. `+ Guanciale · 100 g → 150 g (+50%)` + italic preparation note if present.
     - `added` / `removed`: `+ Grana Padano · 20 g` or `− Whole egg · ×1`.
  2. **Technique Deltas (`diff.techniqueDeltas`):**
     - Step number in Fraunces + inline badge pills:
       - `🌡 Temp Change: 180 °C → 160 °C`
       - `⏱ Timing: 8 min → 10 min`
       - `↕ Step 2 → Step 3`
     - Followed by the updated step instruction snippet.
  3. **Metadata Deltas (`diff.metadataDeltas`):**
     - Compact chips for servings, prep/cook time, or difficulty changes.

### 4.2 `ConnectedStepCard`
- Uses `ConnectedStepParser.parse(step.instruction, currentIngredients)` (where `currentIngredients` already has the display multiplier applied!).
- Renders a `Text.rich` with `WidgetSpan(alignment: PlaceholderAlignment.middle)` for:
  - `IngredientMentionToken`: a compact pill showing `@<resolvedIngredient.name> · <formattedQuantity>` (or `@<slug>` in neutral style if unresolved).
  - `TimerToken`: a Basil pill `⏱ <DurationFormatter.format(durationSeconds)>`.
  - `TemperatureToken`: a Saffron pill `🌡 <degrees> °C/°F`.
- Retains full screen-reader semantics (`Step 1, Crisp Guanciale 150 grams...`).

### 4.3 `RecipeDetailScreen` (`/:owner/:slug` & `/:owner/:slug/tree/:branch`)
- Loads `RecipeDetail` (`GET /api/v1/recipes/{owner}/{slug}`), branches list (`GET .../branches`), and the active branch's head `CommitDetail` (`GET .../commits/{headCommitId}`).
- When `branch` parameter is null, uses `recipeDetail.defaultBranchName`.
- **Owner actions:**
  - *Edit Dish* primary button → navigates to `/recipes/${owner}/${slug}/edit?branch=${encode(activeBranch)}` (Task 05).
  - Overflow menu (`PopupMenuButton`):
    - *Make Private* / *Make Public* → calls `RecipesRepository.updateVisibility` and shows a confirmation snackbar.
    - *Delete recipe* → opens `showGgDialog(destructive: true)` requiring confirmation, calls `RecipesRepository.deleteRecipe`, and navigates to `/me/recipes`.

### 4.4 `CommitDetailScreen` (`/:owner/:slug/commits/:hash`)
- Loads `CommitDetail` (`GET /api/v1/recipes/{owner}/{slug}/commits/{hash}`).
- Shows a top card with:
  - **What changed?** (`commit.headline` in `headlineSmall`).
  - `TastingNoteCallout(tastingNote: commit.tastingNote)` when `commit.tastingNote != null`.
  - Meta row: `CommitHash(hash: commit.hash)`, `ChefChip`, relative timestamp, and a *"Start a Variant from this iteration"* action (wired in Task 04).
- If `commit.parentId != null`, loads parent `CommitDetail` and renders `CulinaryVisualDiffCard(diff: comparator.compare(parent.snapshot, commit.snapshot))`.
- Below the diff card, renders the full `RecipeSnapshotView` (with the same `ScalingAndBakersBar`, `IngredientRow`s, and `ConnectedStepCard`s).

---

## 5. Required Tests

1. **`connected_step_card_test`:**
   - Step instruction `"Boil @spaghetti for [9 min] at 100°C"` renders the `@Spaghetti · 320 g` pill, `⏱ 9 min` pill, and `🌡 100 °C` pill.
   - When the display multiplier changes from `1×` to `2×`, the inline step pill automatically updates to `@Spaghetti · 640 g`!
2. **`culinary_visual_diff_card_test`:**
   - Renders Ingredient Shift Chips (`+`, `−`, `⇄`) and Technique Delta Badges (`🌡`, `⏱`).
   - Passes `textContrastGuideline` in both light and dark themes.
3. **`recipe_detail_screen_test`:**
   - Renders Carbonara metadata, ingredients, connected steps, and latest commit tasting note.
   - Tapping `2×` doubles displayed ingredient amounts (`Spaghetti 320 g → 640 g`) and shows the scaled preview badge; tapping *Reset* restores `1×`.
   - Tapping `⚖️ Baker's %` shows `100%` on `Spaghetti` (anchor) and `46.9%` on `Guanciale (150 g)`.
   - Owner sees *Edit Dish*, visibility toggle, and delete action; guest or non-owner does not see owner mutation actions.
4. **`commit_detail_screen_test`:**
   - Renders `headline`, `TastingNoteCallout`, and `CulinaryVisualDiffCard` when `parentId` is present; omits diff card on root commit (`parentId == null`).
5. **Goldens (`recipe_and_commit_view_golden_test`):**
   - `RecipeDetailScreen` (compact + expanded, `1×` and `2× + Baker's %`), `CommitDetailScreen` with `TastingNoteCallout` + `CulinaryVisualDiffCard` in light + dark.

---

## 6. Verification Checklist

```powershell
cd app
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
```

- [ ] Deep links `/oscar/carbonara-clasica`, `/oscar/carbonara-clasica/tree/exp%2Fmore-pepper`, and `/oscar/carbonara-clasica/commits/<hash>` render full data from the backend and remain readable offline after first view.
