# Task 06 — App Fork ("Adapt Recipe") Flow, Attribution Banner, Forks Sheet & Phase 6 Exit Verification

- **Phase:** Phase 6 — Semantic Diff & Forks
- **Area:** `app/lib/features/recipes/presentation/{forks,widgets}`, `app/lib/core/l10n/arb`, `cross-cutting`
- **Decision Record:** [ADR-017](../../decisions/017-brand-identity-and-design-system.md)–[ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md)
- **Depends On:** [Task 04](04-app-api-client-and-diff-fork-repositories.md), [Task 05](05-app-culinary-comparator-screen-and-widgets.md)
- **Suggested Branch:** `feat/app-forks-attribution-and-phase6-exit`

---

## 1. Objective

Complete the Phase 6 user experience by implementing the **Fork ("Adapt Recipe") Flow**, **Fork Attribution Banner** (including upstream deletion resilience and one-tap *"Compare with original"*), **Public Forks List Sheet**, and the **Phase 6 End-to-End & Exit Verification Suite** ([ADR-021 §§1, 4](../../decisions/021-phase-6-semantic-diff-and-forks.md)):

1. **Adapt Recipe Sheet (`AdaptRecipeSheet`):**
   - Displayed on `RecipeDetailScreen` when viewing a public recipe owned by another chef (`!isOwner`).
   - Primary action button **"Adapt recipe (Fork)"** (`🍴` / `Icons.call_split_rounded`):
     - If the user is a guest (`!authState.isAuthenticated`), presents `RequireAuthSheet` preserving return navigation to `/:owner/:slug`.
     - If authenticated, opens `AdaptRecipeSheet` showing:
       - Attribution preview: *"Starts from `@owner/slug` (`branch` head `shortHash`) with full credit to `@owner`."*
       - Optional custom recipe title (pre-filled with the source recipe name; explains that if you already have a recipe with that name, `-fork` will be appended automatically unless you pick a custom title).
       - Source variant (`branch`) selector (defaults to the currently viewed branch or `defaultBranchName`).
       - Visibility toggle (`PUBLIC` by default).
     - On submit, calls `RecipesRepository.forkRecipe(...)`, shows a confirmation snackbar, and navigates directly to `/:myHandle/:newSlug`.
2. **Fork Attribution Banner (`ForkAttributionBanner`):**
   - Rendered beneath the recipe header on `RecipeDetailScreen` and `RecipeHistoryScreen` (and as a compact chip on `RecipeCard`) whenever `recipe.summary.forkAttribution != null`:
     - Shows *"Adapted from `@sourceOwner/sourceSlug` (`shortHash`)"*.
     - **If the original recipe still exists (`!forkAttribution.isSourceRecipeDeleted`):**
       - Tapping `@sourceOwner/sourceSlug` navigates to `AppRoutes.recipe(sourceOwnerHandle, sourceRecipeSlug)`.
       - **"Compare with original"** button navigates to `AppRoutes.compare(owner, slug, base: '${attr.sourceOwnerHandle}/${attr.sourceRecipeSlug}@${attr.sourceCommitHash}', target: activeBranch)`.
     - **If the original recipe was deleted (`forkAttribution.isSourceRecipeDeleted`):**
       - Displays a subtle *"Original deleted by author"* pill next to `@sourceOwner/sourceSlug` (non-clickable link so it never 404s).
       - **"Compare with initial adaptation"** button navigates to `AppRoutes.compare(owner, slug, base: rootCommitHash, target: activeBranch)` so the chef can still compare their current recipe against the fork point!
3. **Recipe Forks List Sheet (`RecipeForksSheet`):**
   - On `RecipeDetailScreen`, displays the recipe's `forkCount` badge (*"N adaptations"*). Tapping it opens `RecipeForksSheet` listing public forks (`RecipesRepository.listRecipeForks`) with cursor pagination and one-tap navigation to any fork or *"Compare with this adaptation"*.

---

## 2. Files to Create / Modify

```text
app/lib/
├── core/
│   └── l10n/arb/
│       ├── app_en.arb                                                (MODIFY — fork & attribution strings)
│       └── app_es.arb                                                (MODIFY — fork & attribution strings)
└── features/
    └── recipes/
        └── presentation/
            ├── forks/
            │   ├── adapt_recipe_sheet.dart                           (CREATE)
            │   └── recipe_forks_sheet.dart                           (CREATE)
            ├── widgets/
            │   ├── fork_attribution_banner.dart                      (CREATE)
            │   └── recipe_card.dart                                  (MODIFY — show compact fork attribution chip)
            ├── controllers/
            │   └── recipe_detail_controller.dart                     (MODIFY — add forkRecipe action)
            ├── recipe_detail_screen.dart                             (MODIFY — wire Adapt button, ForkAttributionBanner & forks count)
            └── history/
                └── recipe_history_screen.dart                        (MODIFY — show ForkAttributionBanner)

app/test/
├── features/recipes/presentation/forks/
│   ├── adapt_recipe_sheet_test.dart                                  (CREATE)
│   ├── fork_attribution_banner_test.dart                             (CREATE)
│   └── recipe_forks_sheet_test.dart                                  (CREATE)
├── integration_smoke/
│   └── phase6_fork_and_diff_journey_test.dart                        (CREATE)
└── goldens/
    └── fork_attribution_golden_test.dart                             (CREATE)
```

---

## 3. Detailed Specifications

### 3.1 `ForkAttributionBanner` (`app/lib/features/recipes/presentation/widgets/fork_attribution_banner.dart`)
- Props:
  - `required ForkAttributionView attribution`
  - `required String currentOwner`
  - `required String currentSlug`
  - `required String activeBranch`
  - `VoidCallback? onCompareWithOriginal`
- Visual design:
  - Warm Parchment / Surface container with `Icons.call_split_rounded` (Saffron / Copper accent), `RecipeAddress` for `attribution.sourceOwnerHandle` / `attribution.sourceRecipeSlug`, and `CommitHash(hash: attribution.sourceCommitHash)`.
  - When `attribution.isSourceRecipeDeleted == true`, renders a muted badge (`l10n.forkOriginalDeletedBadge`: *"Original removed"* / *"Original eliminada"*) and disables navigation to the deleted upstream recipe while keeping the attribution text and `CommitHash` visible.

### 3.2 `AdaptRecipeSheet` (`app/lib/features/recipes/presentation/forks/adapt_recipe_sheet.dart`)
- Opened via `showAdaptRecipeSheet(BuildContext context, {required RecipeDetail sourceRecipe, required List<BranchView> branches, required String activeBranch})`.
- Form fields:
  - `GgTextField` for optional custom recipe name (initialised to `sourceRecipe.summary.name`).
  - Choice chips / dropdown for source branch (defaults to `activeBranch`).
  - Visibility selector (`PUBLIC` / `PRIVATE`, defaulting to `PUBLIC`).
- Submit button (`GgButton` primary: *"Create adaptation"* / *"Crear adaptación"*):
  - Calls `recipeDetailController.forkRecipe(...)`.
  - On success, pops the sheet and navigates to `AppRoutes.recipe(forked.summary.ownerHandle, forked.summary.slug)`.

### 3.3 `RecipeForksSheet` (`app/lib/features/recipes/presentation/forks/recipe_forks_sheet.dart`)
- Displays paginated `RecipeSummary` items from `RecipesRepository.listRecipeForks(owner: owner, slug: slug)`.
- Each row shows `ChefChip`, `RecipeAddress`, creation date, and two actions:
  - Tap row → navigate to the fork (`AppRoutes.recipe(fork.ownerHandle, fork.slug)`).
  - *"Compare"* icon button → navigate to `AppRoutes.compare(owner, slug, base: 'main', target: '${fork.ownerHandle}/${fork.slug}@main')`.

---

## 4. Required Test Scenarios

### Widget & Golden Tests
1. **`fork_attribution_banner_test.dart` & `fork_attribution_golden_test.dart`:**
   - Renders live upstream link and *"Compare with original"* CTA when `forkedFromRecipeId != null`.
   - Renders *"Original removed"* badge when `forkedFromRecipeId == null` (`isSourceRecipeDeleted == true`) without broken navigation.
2. **`adapt_recipe_sheet_test.dart`:**
   - Submitting `AdaptRecipeSheet` calls `forkRecipe` and navigates to the new fork route `/:newOwner/:newSlug`.
   - Unauthenticated tap on *"Adapt recipe"* opens `RequireAuthSheet`.
3. **`recipe_forks_sheet_test.dart`:**
   - Lists public forks and navigates to the cross-fork `RecipeCompareScreen` when *"Compare"* is tapped.

### End-to-End Journey Test (`phase6_fork_and_diff_journey_test.dart`)
- Exercises the full Phase 6 user journey:
  1. Chef `mario` views `oscar/carbonara-clasica`.
  2. Taps **"Adapt recipe (Fork)"**, confirms in `AdaptRecipeSheet`, and lands on `mario/carbonara-clasica` showing the `ForkAttributionBanner` (*"Adapted from `oscar/carbonara-clasica`"*).
  3. Records a new iteration changing `0.15 kg` Guanciale (normalised equal to `150 g`) and increasing Pecorino Romano from `50 g` to `80 g` (`+30 g / +60%`), plus raising oven/pan temp from `180 °C` to `200 °C`.
  4. Taps **"Compare with original"** on the `ForkAttributionBanner` and verifies `RecipeCompareScreen` displays the Pecorino `+30 g (+60%)` delta and `+20 °C` step delta while treating `0.15 kg` vs `150 g` Guanciale as unchanged.
  5. Verifies that if `oscar/carbonara-clasica` is deleted (`forkedFromRecipeId == null`), `mario/carbonara-clasica` remains accessible and displays the preserved attribution with the *"Original removed"* badge.

---

## 5. Phase 6 Exit Verification Checklist

Run the full backend and frontend verification suites from the repository root:

```powershell
# 1. Backend unit, ArchUnit, Spotless, Error Prone & Testcontainers ITs
mvn -f backend/pom.xml spotless:apply verify

# 2. Frontend codegen, formatting, analyzer, unit/widget/smoke tests & goldens
cd app
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
```

- [ ] All backend unit tests, `HexagonalArchitectureTest`, and `ForkAndDiffApiIT` pass.
- [ ] All Flutter unit, widget, golden, accessibility, architecture import rules, and Phase 6 E2E smoke tests pass in `en` and `es` (light and dark).
- [ ] All Phase 6 exit criteria in [`PROJECT_PLAN.md` §5](../../../PROJECT_PLAN.md) and [ADR-021](../../decisions/021-phase-6-semantic-diff-and-forks.md) are satisfied.
