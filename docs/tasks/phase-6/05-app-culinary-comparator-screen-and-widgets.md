# Task 05 — App Culinary Comparator Screen (`/:owner/:slug/compare`), Side-by-Side / Stacked Diff Widgets & Entry Points

- **Phase:** Phase 6 — Semantic Diff & Forks
- **Area:** `app/lib/core/routing`, `app/lib/core/l10n/arb`, `app/lib/features/recipes/presentation/compare`, `app/widgetbook`
- **Decision Record:** [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md), [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md)
- **Depends On:** [Task 04](04-app-api-client-and-diff-fork-repositories.md)
- **Suggested Branch:** `feat/app-culinary-comparator`

---

## 1. Objective

Implement the dedicated **Culinary Comparator (`RecipeCompareScreen`)** and its responsive diff components as approved in Gate G4 ([ADR-021 §4](../../decisions/021-phase-6-semantic-diff-and-forks.md)):

1. **Deep-Linkable Route (`/:owner/:slug/compare?base=...&target=...`):**
   - Added to `AppRoutes` (`comparePattern = '/:owner/:slug/compare'`, `AppRoutes.compare(owner, slug, {String? base, String? target})`) and `appRouter`.
2. **Base / Target Reference Selector & Swap Bar (`DiffRefSelectorBar`):**
   - Displays the active `base` and `target` commit/branch pills with commit hashes, headlines, and chef handles.
   - Tapping either pill opens `CompareRefPickerSheet` allowing the user to pick any branch (`main`, `exp/...`), any recent commit from the recipe history, or the upstream fork reference (`<sourceOwner>/<sourceSlug>@main` or `@<sourceCommitHash>` when the recipe is a fork).
   - Includes a one-tap **Swap (`⇄`)** button that flips `base` and `target` in the URL/controller.
3. **Responsive Culinary Diff Layout:**
   - **Wide / Desktop / Tablet (`>= 840 px` — `WindowSize.expanded`):** Side-by-side two-column layout (`Base` on the left, `Target` on the right) with aligned ingredient delta rows (`IngredientDiffRow`), step delta cards (`StepDiffCard`), and metadata comparison (`MetadataDiffBanner`).
   - **Compact / Medium (`< 840 px` — phones/portrait):** Stacked unified delta cards displaying `before → after` quantities, absolute + `%` badges (`100 g → 150 g (+50%)`), and step parameter delta chips (`🌡 180 °C → 200 °C (+20 °C)`, `⏱ 8 min → 10 min (+2 min)`, `↕ Step 2 → Step 3`).
   - **Strict adherence to the "Red Rule" ([ADR-017 §3](../../decisions/017-brand-identity-and-design-system.md)):** Every colour highlight (Basil green for added/increased, Tomato red for removed/decreased, Saffron amber for reordered/temperature/unit change) is paired with an explicit symbol (`+`, `−`, `⇄`, `🌡`, `⏱`, `↕`, `✎`) and semantic screen-reader label.
4. **"Compare…" Entry Points:**
   - **Recipe Detail Screen (`RecipeDetailScreen`):** *"Compare variants / iterations"* action in the branch/action bar (defaults to comparing the active branch with `main`, or opening the ref picker).
   - **Commit Detail Screen (`CommitDetailScreen`):** *"Open in Culinary Comparator"* action on the `CulinaryVisualDiffCard` (comparing `parent` vs `commit`, or `commit` vs `main`).
   - **History Graph Screen (`RecipeHistoryScreen`):** *"Compare with current head"* button in the selected commit pane, plus a *"Compare two iterations"* toggle in the timeline header.

---

## 2. Files to Create / Modify

```text
app/lib/
├── core/
│   ├── l10n/arb/
│   │   ├── app_en.arb                                                (MODIFY — comparator strings)
│   │   └── app_es.arb                                                (MODIFY — comparator strings)
│   └── routing/
│       ├── app_routes.dart                                           (MODIFY — add comparePattern & compare())
│       └── app_router.dart                                           (MODIFY — register RecipeCompareScreen route)
└── features/
    └── recipes/
        └── presentation/
            ├── compare/
            │   ├── recipe_compare_controller.dart                    (CREATE)
            │   ├── recipe_compare_screen.dart                        (CREATE)
            │   └── widgets/
            │       ├── compare_ref_picker_sheet.dart                 (CREATE)
            │       ├── diff_ref_selector_bar.dart                    (CREATE)
            │       ├── diff_summary_ribbon.dart                      (CREATE)
            │       ├── ingredient_diff_row.dart                      (CREATE)
            │       ├── step_diff_card.dart                           (CREATE)
            │       └── metadata_diff_banner.dart                     (CREATE)
            ├── recipe_detail_screen.dart                             (MODIFY — add Compare entry point)
            ├── commit_detail_screen.dart                             (MODIFY — add Open in Comparator action)
            └── history/
                └── recipe_history_screen.dart                        (MODIFY — add Compare with head / 2-node compare)

app/widgetbook/lib/use_cases/
└── culinary_comparator_use_cases.dart                                (CREATE)

app/test/
├── features/recipes/presentation/compare/
│   ├── recipe_compare_controller_test.dart                           (CREATE)
│   └── recipe_compare_screen_test.dart                               (CREATE)
└── goldens/
    └── recipe_compare_golden_test.dart                               (CREATE)
```

---

## 3. Detailed Specifications

### 3.1 Routing (`AppRoutes` & `appRouter`)
- In `AppRoutes`:
  - `static const String comparePattern = '/:owner/:slug/compare';`
  - Builder:
    ```dart
    static String compare(
      String owner,
      String slug, {
      String? base,
      String? target,
    }) {
      final params = <String, String>{
        if (base != null && base.isNotEmpty) 'base': base,
        if (target != null && target.isNotEmpty) 'target': target,
      };
      if (params.isEmpty) return '/$owner/$slug/compare';
      final query = Uri(queryParameters: params).query;
      return '/$owner/$slug/compare?$query';
    }
    ```
- In `appRouter`:
  - Register `GoRoute(path: AppRoutes.comparePattern, ...)` reading `state.pathParameters['owner']!`, `state.pathParameters['slug']!`, `state.uri.queryParameters['base']`, and `state.uri.queryParameters['target']`.

### 3.2 `RecipeCompareController` (`@riverpod`)
- Parameters: `(String owner, String slug, {String? initialBase, String? initialTarget})`.
- Initial load:
  1. Loads recipe detail (`RecipesRepository.getRecipe`), branches (`BranchesRepository.listBranches`), and first page of history (`CommitsRepository.getRecipeHistory`).
  2. Resolves default `base` and `target` when omitted:
     - If `initialTarget` is null → defaults to `recipe.defaultBranchName` (`main`).
     - If `initialBase` is null → if the recipe is a fork and has `forkAttribution` (`!isSourceRecipeDeleted`), defaults to `'${attr.sourceOwnerHandle}/${attr.sourceRecipeSlug}@${attr.sourceCommitHash}'` (or if the recipe has a parent commit on `main`, defaults to `headCommit.parentId ?? headCommit.hash`).
  3. Calls `CommitsRepository.compareCommits(owner: owner, slug: slug, base: resolvedBase, target: resolvedTarget)`.
- Actions:
  - `Future<void> selectBase(String newBase)`
  - `Future<void> selectTarget(String newTarget)`
  - `Future<void> swapRefs()` → swaps `baseRef` and `targetRef` and reloads the diff.

### 3.3 Responsive Diff Components
1. **`IngredientDiffRow`:**
   - **Wide mode (`isSideBySide: true`):** Left cell shows `baseIngredient` (with muted Tomato background and `−` icon if removed/decreased, or empty placeholder if `ADDED`); right cell shows `targetIngredient` (with muted Basil background and `+` icon if added/increased, or empty placeholder if `REMOVED`) plus the delta badge (`+50 g · +50%`, `−1 unit`, or `⇄ Unit changed: 100 g → 2 tbsp`).
   - **Compact mode (`isSideBySide: false`):** Single card with ingredient name, `before → after` quantity pills, and delta badge.
2. **`StepDiffCard`:**
   - **Wide mode (`isSideBySide: true`):** Side-by-side step comparison showing `baseStep` on the left and `targetStep` on the right, with inline parameter delta badges (`🌡 180 °C → 200 °C (+20 °C)`, `⏱ 8 min → 10 min (+2 min)`, `↕ Step 2 → Step 3`, `≈ Matched by similarity` when `matchStrategy == textSimilarity`).
   - **Compact mode (`isSideBySide: false`):** Stacked step card showing parameter delta chips at the top, struck-through base instruction (when `instructionChanged` or `REMOVED`), and highlighted target instruction.
3. **Zero-Changes State:**
   - When `diff.hasChanges == false`, renders a calm `GgEmptyState` (*"These two iterations are culinarily identical — ingredients (including normalised units), steps, and metadata match."*).

---

## 4. Required Test Scenarios

### Unit & Widget Tests
1. **`recipe_compare_controller_test.dart`:**
   - Loads diff for explicit `base` and `target` refs; `swapRefs()` exchanges `base` and `target` and re-queries `compareCommits`.
2. **`recipe_compare_screen_test.dart`:**
   - Renders `DiffSummaryRibbon`, `IngredientDiffRow`s (`ADDED`, `REMOVED`, `MODIFIED` with `+50 g (+50%)`), `StepDiffCard`s (`MODIFIED` with temperature/duration delta, `REORDERED`), and `MetadataDiffBanner`.
   - Renders side-by-side two-column layout at `1280×800` viewport and stacked layout at `390×844` viewport.
   - Tapping the swap (`⇄`) button triggers `swapRefs()`.
   - Renders identical-snapshots empty state when `hasChanges == false`.

### Golden Tests (`recipe_compare_golden_test.dart`)
- Captures golden snapshots for `RecipeCompareScreen` in both **compact stacked (`390×844`)** and **expanded side-by-side (`1280×800`)** layouts (light & dark themes).

---

## 5. Verification Checklist

Run from `app/`:

```powershell
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
```

- [ ] Bilingual `en` and `es` ARB strings added with zero untranslated keys.
- [ ] Widget, controller, and golden tests pass.
