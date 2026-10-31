# Recipe View & Historical Commit View Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the production Recipe View (`/:owner/:slug` and `/:owner/:slug/tree/:branch`) and Historical Commit View (`/:owner/:slug/commits/:hash`) with dual-layer culinary header, variant/branch bar, read-only display scaling & Baker's percentage bar, connected step cards with live `@ingredient` quantities and timer/temperature pills, tasting note callouts, culinary visual diff card (ingredient shifts & technique deltas), and owner actions (visibility toggle & delete confirmation).

**Architecture:**
- **Presentation Widgets:** 
  - `CookingMetadataBar`: Servings, prep/cook/total time, difficulty chip, chef's headnote.
  - `ScalingAndBakersBar`: `0.5×`, `1×`, `2×` quick chips, `− / +` servings stepper, reset to 1× badge, and `⚖️ Baker's %` toggle for recipes with a mass anchor.
  - `ConnectedStepCard`: Uses `ConnectedStepParser` to format `@slug` mentions into inline pills with live scaled quantities, `⏱` Basil timer pills, and `🌡` Saffron temperature pills.
  - `TastingNoteCallout`: Warm editorial callout for commit chef's tasting notes.
  - `CulinaryVisualDiffCard`: Displays ingredient shifts (`+`, `−`, `⇄`), technique deltas (`🌡`, `⏱`, `↕`), and metadata deltas comparing iterations against parent commits.
- **State Layer:**
  - `RecipeDetailController`: Loads `RecipeDetail`, branches list, and active branch head `CommitDetail`; maintains display multiplier, baker's % toggle, branch switching, visibility mutation, and recipe deletion.
  - `CommitDetailController`: Loads target `CommitDetail`, lazily loads parent `CommitDetail` if `parentId != null`, runs `CulinarySnapshotComparator.compare`, and manages snapshot display multiplier and Baker's % mode.
- **Screens & Responsive Layout:**
  - `RecipeDetailScreen`: Single-column scroll on compact viewports (`< 600`), 2-column culinary book layout on expanded (`>= 1024`) with sticky left ingredient column (380 px) and right connected step blocks.
  - `CommitDetailScreen`: Historical banner with commit hash, author chip, timestamp, "What changed?" headline, tasting note, culinary visual diff card, and full recipe snapshot preview.
- **Routing:** Replace placeholder screens in `app_router.dart` and wire deep link parameters.

**Tech Stack:** Flutter 3.29+, Dart 3.9+, Riverpod 2.6 (`AsyncNotifier`), GoRouter 14.8, Freezed 2.5, Alchemist (goldens), Widgetbook.

**Spec:** `docs/tasks/phase-4/03-recipe-and-commit-view.md` (and references `ADR-006`–`ADR-011`, `ADR-017`, `ADR-018`, `ADR-019`).

## Global Constraints

- **Kitchen-First, Git Under the Hood (ADR-019 §1):** Primary recipe header is culinary dish title (`headlineMedium` / Fraunces), monospace `RecipeAddress` (`owner/slug`) sits above as a quiet margin note.
- **Read-Only Scaling Never Mutates Underlying Data (ADR-019 §5):** Multipliers (`0.5×`, `2×`) and servings stepper operate strictly in memory via `DisplayScalingService` and display a clear *"Scaled preview (N×)"* badge with a 1-tap *"Reset to 1×"* button.
- **Colour + Symbol Accessibility (ADR-017 §3, ADR-019 §2):** Diff chips and badges always pair tone colors with explicit symbols (`+` Basil, `−` Tomato, `⇄` Saffron, `🌡`, `⏱`, `↕`) and pass `textContrastGuideline` in both light and dark themes.
- **Responsive Layout (ADR-019 §1):** On compact (`< 600`), single-column layout; on expanded (`>= 1024`), 2-column culinary book layout with 380 px left pane and right steps pane.
- **Owner Mutation Safety:** Non-owners and guests never see mutation buttons ("Edit Dish", "Make Public/Private", "Delete recipe"). Deletion requires explicit destructive confirmation dialog.

## Review Focus

1. **Live quantity scaling synchronization in step instruction mentions:** When the user switches display multiplier from `1×` to `2×`, all inline `@ingredient` mentions in step instructions must reflect the new scaled quantity (e.g. `@Spaghetti · 640 g` instead of `320 g`) without mutating original commit snapshot state.
2. **Baker's percentage toggle visibility & anchor percentage validation:** When snapshot contains a mass-based anchor ingredient (`anchor: true`, measured in `g`, `kg`, `mg`), the `⚖️ Baker's %` toggle appears. When active, anchor shows `100%` and other mass ingredients display relative percentage (e.g. `46.9%`); non-mass ingredients gracefully omit Baker's percentage without crashing.
3. **Culinary visual diff symbol + color pairings & contrast accessibility:** `CulinaryVisualDiffCard` renders `+` (Basil), `−` (Tomato), `⇄` (Saffron), `🌡`, `⏱` with explicit symbols ensuring readability for color-blind users and passing `textContrastGuideline` in both light and dark themes.
4. **Owner mutation permissions & non-owner safety:** When viewing a recipe as owner (`ownerHandle == authenticatedUser.handle`), the "Edit Dish / New Iteration" button and overflow menu (visibility toggle, delete) are displayed; when viewing as a guest or non-owner, owner actions are completely hidden. Deleting a recipe shows a confirmation dialog with destructive styling before calling `RecipesRepository.deleteRecipe` and navigating to `/me/recipes`.
5. **Historical commit view root commit handling:** When viewing a commit where `parentId == null` (root commit), `CulinaryVisualDiffCard` is omitted without network calls for parent commit; when `parentId != null`, parent commit is loaded and diff card renders changes.

---

### Task 1: ARB Localizations for Recipe & Commit Views

**Files:**
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`

**Interfaces:**
- Produces:
  - ARB keys:
    - `actionEditDish`: "Edit Dish" / "Editar plato"
    - `actionTimelineHistory`: "History" / "Historial"
    - `actionStartVariant`: "Start a Variant" / "Crear variante"
    - `actionMakePublic`: "Make Public" / "Hacer pública"
    - `actionMakePrivate`: "Make Private" / "Hacer privada"
    - `actionDeleteRecipe`: "Delete recipe" / "Eliminar receta"
    - `deleteRecipeDialogTitle`: "Delete this recipe?" / "¿Eliminar esta receta?"
    - `deleteRecipeDialogMessage`: "This action cannot be undone. All variants and commits will be deleted permanently." / "Esta acción no se puede deshacer. Se eliminarán todas las variantes y confirmaciones permanentemente."
    - `recipeDeletedMessage`: "Recipe deleted" / "Receta eliminada"
    - `recipeVisibilityUpdated`: "Recipe visibility updated" / "Visibilidad de la receta actualizada"
    - `scaledPreviewBadge`: "Scaled preview ({multiplier}×)" / "Vista escalada ({multiplier}×)"
    - `actionResetScaling`: "Reset to 1×" / "Restablecer a 1×"
    - `labelBakersPercentage`: "Baker's %" / "% Panadero"
    - `labelBakersAnchor`: "Anchor (100%)" / "Base (100%)"
    - `labelServingsCount`: "{count, plural, =1{1 serving} other{{count} servings}}" / "{count, plural, =1{1 porción} other{{count} porciones}}"
    - `labelPrepTime`: "Prep: {minutes}m" / "Prep: {minutes}m"
    - `labelCookTime`: "Cook: {minutes}m" / "Cocción: {minutes}m"
    - `labelTotalTime`: "Total: {minutes}m" / "Total: {minutes}m"
    - `labelDifficulty`: "Difficulty: {difficulty}" / "Dificultad: {difficulty}"
    - `labelChefHeadnote`: "Chef's Notes" / "Notas del chef"
    - `labelTastingNoteTitle`: "Chef's Tasting Note" / "Nota de cata del chef"
    - `labelWhatChangedTitle`: "What changed?" / "¿Qué cambió?"
    - `sectionIngredients`: "Ingredients" / "Ingredientes"
    - `sectionMethod`: "Method" / "Preparación"
    - `sectionIngredientShifts`: "Ingredient Shifts" / "Cambios de ingredientes"
    - `sectionTechniqueDeltas`: "Technique Deltas" / "Cambios de técnica"
    - `sectionMetadataDeltas`: "Recipe Details" / "Detalles de la receta"
    - `labelOriginalVariant`: "Original" / "Original"

- [ ] **Step 1: Add new ARB strings and descriptions to `app_en.arb`**
- [ ] **Step 2: Add Spanish translations to `app_es.arb`**
- [ ] **Step 3: Run `flutter gen-l10n` in `app` and verify compilation passes**

Run: `cd app; flutter gen-l10n`
Expected: Passes without error.

- [ ] **Step 4: Commit**

```bash
git add app/lib/core/l10n/arb/app_en.arb app/lib/core/l10n/arb/app_es.arb
git commit -m "feat(l10n): add recipe detail and commit view localized strings"
```

---

### Task 2: `CookingMetadataBar` & `TastingNoteCallout` Widgets

**Files:**
- Create: `app/lib/features/recipes/presentation/widgets/cooking_metadata_bar.dart`
- Create: `app/lib/features/recipes/presentation/widgets/tasting_note_callout.dart`
- Create: `app/test/features/recipes/presentation/widgets/cooking_metadata_bar_test.dart`
- Create: `app/test/features/recipes/presentation/widgets/tasting_note_callout_test.dart`

**Interfaces:**
- Consumes: `CookingMetadataView`, `GgChip`, `GgCard`, `GgTone`, `context.colors`, `context.tokens`.
- Produces:
  - `CookingMetadataBar`: `const CookingMetadataBar({required CookingMetadataView metadata, super.key})`
  - `TastingNoteCallout`: `const TastingNoteCallout({required String tastingNote, super.key})`

- [ ] **Step 1: Write failing unit test for `CookingMetadataBar` in `cooking_metadata_bar_test.dart`**
  - Verify servings chip renders formatted count.
  - Verify prep, cook, and total time chips render when provided.
  - Verify difficulty chip renders with appropriate tone.
  - Verify chef's notes / headnote renders when notes is non-null.
- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/features/recipes/presentation/widgets/cooking_metadata_bar_test.dart`
Expected: FAIL (file not found)

- [ ] **Step 3: Implement `CookingMetadataBar` in `cooking_metadata_bar.dart`**
- [ ] **Step 4: Write failing unit test for `TastingNoteCallout` in `tasting_note_callout_test.dart`**
  - Verify warm editorial container styling (saffron tint, subtle border, quote icon).
  - Verify tasting note text displays correctly.
- [ ] **Step 5: Run test to verify failure**

Run: `cd app; flutter test test/features/recipes/presentation/widgets/tasting_note_callout_test.dart`
Expected: FAIL (file not found)

- [ ] **Step 6: Implement `TastingNoteCallout` in `tasting_note_callout.dart`**
- [ ] **Step 7: Run tests to verify they pass**

Run: `cd app; flutter test test/features/recipes/presentation/widgets/cooking_metadata_bar_test.dart test/features/recipes/presentation/widgets/tasting_note_callout_test.dart`
Expected: PASS

- [ ] **Step 8: Commit**

```bash
git add app/lib/features/recipes/presentation/widgets/cooking_metadata_bar.dart app/lib/features/recipes/presentation/widgets/tasting_note_callout.dart app/test/features/recipes/presentation/widgets/cooking_metadata_bar_test.dart app/test/features/recipes/presentation/widgets/tasting_note_callout_test.dart
git commit -m "feat(recipes): implement CookingMetadataBar and TastingNoteCallout widgets"
```

---

### Task 3: `ScalingAndBakersBar` & `IngredientRow` Baker's % Support

**Files:**
- Modify: `app/lib/design_system/domain/ingredient_row.dart`
- Create: `app/lib/features/recipes/presentation/widgets/scaling_and_bakers_bar.dart`
- Modify: `app/test/design_system/domain/ingredient_row_test.dart`
- Create: `app/test/features/recipes/presentation/widgets/scaling_and_bakers_bar_test.dart`

**Interfaces:**
- Consumes: `DisplayScalingService`, `RecipeSnapshotView`, `IngredientView`, `GgChip`, `GgButton`, `GgIconButton`.
- Produces:
  - `IngredientRow` update: optional `double? bakersPercentage` parameter. When provided, renders a percentage chip/pill next to the quantity.
  - `ScalingAndBakersBar`:
    ```dart
    const ScalingAndBakersBar({
      required double currentMultiplier,
      required int currentServings,
      required int baseServings,
      required bool hasMassAnchor,
      required bool isBakersPercentageActive,
      required ValueChanged<double> onMultiplierSelected,
      required ValueChanged<int> onServingsChanged,
      required VoidCallback onResetScaling,
      required VoidCallback onToggleBakersPercentage,
      super.key,
    });
    ```

- [ ] **Step 1: Write failing test in `ingredient_row_test.dart` for Baker's % rendering**
  - Verify that when `bakersPercentage: 100.0` is provided, "100%" chip is rendered.
  - Verify that when `bakersPercentage: 46.9` is provided, "46.9%" chip is rendered.
- [ ] **Step 2: Update `IngredientRow` to accept optional `double? bakersPercentage` and render badge**
- [ ] **Step 3: Run `ingredient_row_test.dart` and verify PASS**

Run: `cd app; flutter test test/design_system/domain/ingredient_row_test.dart`
Expected: PASS

- [ ] **Step 4: Write failing tests for `ScalingAndBakersBar` in `scaling_and_bakers_bar_test.dart`**
  - Verify chips `0.5×`, `1×`, `2×` select respective multipliers.
  - Verify servings stepper increments and decrements servings.
  - Verify "Scaled preview (2×)" badge and "Reset to 1×" button are shown when `currentMultiplier != 1.0`.
  - Verify `⚖️ Baker's %` toggle is visible when `hasMassAnchor: true` and triggers callback; hidden when `hasMassAnchor: false`.
- [ ] **Step 5: Implement `ScalingAndBakersBar` in `scaling_and_bakers_bar.dart`**
- [ ] **Step 6: Run `scaling_and_bakers_bar_test.dart` and verify PASS**

Run: `cd app; flutter test test/features/recipes/presentation/widgets/scaling_and_bakers_bar_test.dart`
Expected: PASS

- [ ] **Step 7: Commit**

```bash
git add app/lib/design_system/domain/ingredient_row.dart app/test/design_system/domain/ingredient_row_test.dart app/lib/features/recipes/presentation/widgets/scaling_and_bakers_bar.dart app/test/features/recipes/presentation/widgets/scaling_and_bakers_bar_test.dart
git commit -m "feat(recipes): implement ScalingAndBakersBar and Baker's percentage support in IngredientRow"
```

---

### Task 4: `ConnectedStepCard` Widget & Unit Tests

**Files:**
- Create: `app/lib/features/recipes/presentation/widgets/connected_step_card.dart`
- Create: `app/test/features/recipes/presentation/connected_step_card_test.dart`

**Interfaces:**
- Consumes: `StepView`, `IngredientView`, `ConnectedStepParser`, `StepToken`, `DurationFormatter`, `GgCard`, `GgTone`.
- Produces:
  - `ConnectedStepCard`:
    ```dart
    const ConnectedStepCard({
      required StepView step,
      required List<IngredientView> currentIngredients,
      void Function(IngredientView ingredient)? onIngredientTap,
      super.key,
    });
    ```

- [ ] **Step 1: Write failing unit test in `connected_step_card_test.dart`**
  - Test instruction `"Boil @spaghetti for [9 min] at 100°C"`:
    - Renders `@Spaghetti · 320 g` inline pill.
    - Renders `⏱ 9 min` Basil pill.
    - Renders `🌡 100 °C` Saffron pill.
  - Test live scaling update:
    - With scaled ingredient list (`spaghetti = 640 g`), inline step pill updates to `@Spaghetti · 640 g`.
  - Test tapping ingredient pill triggers `onIngredientTap`.
  - Test accessible semantics label covers step number, description, and token contents.
- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/features/recipes/presentation/connected_step_card_test.dart`
Expected: FAIL (file not found)

- [ ] **Step 3: Implement `ConnectedStepCard` in `connected_step_card.dart`**
  - Parse tokens using `ConnectedStepParser.parseInstruction(step.instruction, ingredients: currentIngredients)`.
  - Build `Text.rich` using `TextSpan` and `WidgetSpan(alignment: PlaceholderAlignment.middle)`.
  - Style `@slug` mention pill with neutral/subtle background, `@` icon/symbol, and bold ingredient name + formatted amount.
  - Style timer pill in Basil tone with `⏱` icon.
  - Style temperature pill in Saffron tone with `🌡` icon.
  - Include step number header in Fraunces and metadata footer when duration/temperature are present.
- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/recipes/presentation/connected_step_card_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/widgets/connected_step_card.dart app/test/features/recipes/presentation/connected_step_card_test.dart
git commit -m "feat(recipes): implement ConnectedStepCard with live scaled ingredient pills and timer/temp tokens"
```

---

### Task 5: `CulinaryVisualDiffCard` Widget & Unit Tests

**Files:**
- Create: `app/lib/features/recipes/presentation/widgets/culinary_visual_diff_card.dart`
- Create: `app/test/features/recipes/presentation/culinary_visual_diff_card_test.dart`

**Interfaces:**
- Consumes: `CulinaryVisualDiff`, `IngredientShift`, `TechniqueDelta`, `MetadataDelta`, `GgCard`, `GgChip`, `GgTone`.
- Produces:
  - `CulinaryVisualDiffCard`:
    ```dart
    const CulinaryVisualDiffCard({
      required CulinaryVisualDiff diff,
      String? parentShortHash,
      bool initiallyExpanded = true,
      super.key,
    });
    ```

- [ ] **Step 1: Write failing unit test in `culinary_visual_diff_card_test.dart`**
  - Test Ingredient Shifts rendering:
    - `swapped` / `blended` renders Saffron border/pill with `⇄`.
    - `quantityChanged` renders Basil (`+`) or Tomato (`−`) pill with tabular percentages.
    - `added` renders `+` (Basil), `removed` renders `−` (Tomato).
  - Test Technique Deltas rendering:
    - Step number in Fraunces, `🌡 Temp Change`, `⏱ Timing`, `↕ Step Reorder`.
  - Test Metadata Deltas rendering:
    - Servings and prep time changes.
  - Test textContrastGuideline in light and dark themes.
  - Test collapsible header when toggled.
- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/features/recipes/presentation/culinary_visual_diff_card_test.dart`
Expected: FAIL (file not found)

- [ ] **Step 3: Implement `CulinaryVisualDiffCard` in `culinary_visual_diff_card.dart`**
  - Pair each tone with explicit symbol per ADR-017 §3 & ADR-019 §2 (`+` Basil, `−` Tomato, `⇄` Saffron, `🌡`, `⏱`).
  - Provide collapsible section using `ExpansionTile` or custom animated header.
- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/recipes/presentation/culinary_visual_diff_card_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/widgets/culinary_visual_diff_card.dart app/test/features/recipes/presentation/culinary_visual_diff_card_test.dart
git commit -m "feat(recipes): implement CulinaryVisualDiffCard with accessible symbol and color pairings"
```

---

### Task 6: `RecipeDetailController` & `CommitDetailController`

**Files:**
- Create: `app/lib/features/recipes/presentation/controllers/recipe_detail_controller.dart`
- Create: `app/lib/features/recipes/presentation/controllers/commit_detail_controller.dart`
- Create: `app/test/features/recipes/presentation/controllers/recipe_detail_controller_test.dart`
- Create: `app/test/features/recipes/presentation/controllers/commit_detail_controller_test.dart`

**Interfaces:**
- Consumes: `RecipesRepository`, `CommitsRepository`, `BranchesRepository`, `RecipeDetail`, `CommitDetail`, `BranchView`, `DisplayScalingService`, `CulinarySnapshotComparator`.
- Produces:
  - `RecipeDetailState`:
    ```dart
    @freezed
    class RecipeDetailState with _$RecipeDetailState {
      const factory RecipeDetailState({
        required RecipeDetail recipe,
        required List<BranchView> branches,
        required BranchView activeBranch,
        required CommitDetail headCommit,
        required double multiplier,
        required int servings,
        required bool isBakersPercentageActive,
        @Default(false) bool isMutating,
      }) = _RecipeDetailState;
    }
    ```
  - `RecipeDetailController`: Family AsyncNotifier keyed by `({required String owner, required String slug, String? branch})`.
    - Methods: `setMultiplier(double)`, `setServings(int)`, `resetScaling()`, `toggleBakersPercentage()`, `switchBranch(String branchName)`, `toggleVisibility()`, `deleteRecipe()`.
  - `CommitDetailState`:
    ```dart
    @freezed
    class CommitDetailState with _$CommitDetailState {
      const factory CommitDetailState({
        required CommitDetail commit,
        CommitDetail? parentCommit,
        CulinaryVisualDiff? diff,
        required double multiplier,
        required int servings,
        required bool isBakersPercentageActive,
      }) = _CommitDetailState;
    }
    ```
  - `CommitDetailController`: Family AsyncNotifier keyed by `({required String owner, required String slug, required String hash})`.
    - Methods: `setMultiplier(double)`, `setServings(int)`, `resetScaling()`, `toggleBakersPercentage()`.

- [ ] **Step 1: Write failing tests for `RecipeDetailController` in `recipe_detail_controller_test.dart`**
  - Verify initial fetch loads recipe, branches, and head commit.
  - Verify `branch` parameter fallback to `recipeDetail.defaultBranchName`.
  - Verify `setMultiplier(2.0)` updates multiplier and recalculates servings.
  - Verify `toggleBakersPercentage()` toggles Baker's % state.
  - Verify `toggleVisibility()` calls repository and updates state.
  - Verify `deleteRecipe()` calls repository.
- [ ] **Step 2: Implement `RecipeDetailController` in `recipe_detail_controller.dart`**
- [ ] **Step 3: Write failing tests for `CommitDetailController` in `commit_detail_controller_test.dart`**
  - Verify fetch loads target commit; when `parentId != null`, fetches parent commit and computes `diff`.
  - When `parentId == null`, `parentCommit` and `diff` remain null.
- [ ] **Step 4: Implement `CommitDetailController` in `commit_detail_controller.dart`**
- [ ] **Step 5: Run `build_runner` to generate Freezed and Riverpod code**

Run: `cd app; dart run build_runner build --delete-conflicting-outputs`
Expected: Generation succeeds.

- [ ] **Step 6: Run controller tests and verify they pass**

Run: `cd app; flutter test test/features/recipes/presentation/controllers/`
Expected: PASS

- [ ] **Step 7: Commit**

```bash
git add app/lib/features/recipes/presentation/controllers/ app/test/features/recipes/presentation/controllers/
git commit -m "feat(recipes): implement RecipeDetailController and CommitDetailController"
```

---

### Task 7: `RecipeDetailScreen` & Unit Tests

**Files:**
- Create: `app/lib/features/recipes/presentation/recipe_detail_screen.dart`
- Create: `app/test/features/recipes/presentation/recipe_detail_screen_test.dart`

**Interfaces:**
- Consumes: `RecipeDetailController`, `authControllerProvider`, `CookingMetadataBar`, `ScalingAndBakersBar`, `ConnectedStepCard`, `IngredientRow`, `TastingNoteCallout`, `BranchPill`, `RecipeAddress`, `ChefChip`, `VisibilityBadge`, `GgDialog`.
- Produces:
  - `RecipeDetailScreen`:
    ```dart
    const RecipeDetailScreen({
      required this.owner,
      required this.slug,
      this.branch,
      super.key,
    });
    ```

- [ ] **Step 1: Write failing tests in `recipe_detail_screen_test.dart`**
  - Renders Carbonara metadata, ingredients, connected steps, and latest commit tasting note.
  - Tapping `2×` doubles displayed ingredient amounts (`Spaghetti 320 g → 640 g`) and displays scaled preview badge; tapping Reset restores `1×`.
  - Tapping `⚖️ Baker's %` shows `100%` on anchor (`Spaghetti`) and `46.9%` on `Guanciale`.
  - Owner sees *Edit Dish*, visibility toggle, and delete action in overflow menu; guest or non-owner does not see owner mutation actions.
  - Delete recipe triggers confirmation dialog; on confirm, calls delete and navigates to `/me/recipes`.
  - Responsive verification: compact (< 600) single-column, expanded (>= 1024) 2-column layout.
- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/features/recipes/presentation/recipe_detail_screen_test.dart`
Expected: FAIL (file not found)

- [ ] **Step 3: Implement `RecipeDetailScreen` in `recipe_detail_screen.dart`**
- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/recipes/presentation/recipe_detail_screen_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/recipe_detail_screen.dart app/test/features/recipes/presentation/recipe_detail_screen_test.dart
git commit -m "feat(recipes): implement responsive RecipeDetailScreen with dual-layer header and owner actions"
```

---

### Task 8: `CommitDetailScreen` & Unit Tests

**Files:**
- Create: `app/lib/features/recipes/presentation/commit_detail_screen.dart`
- Create: `app/test/features/recipes/presentation/commit_detail_screen_test.dart`

**Interfaces:**
- Consumes: `CommitDetailController`, `CommitHash`, `ChefChip`, `TastingNoteCallout`, `CulinaryVisualDiffCard`, `ScalingAndBakersBar`, `IngredientRow`, `ConnectedStepCard`.
- Produces:
  - `CommitDetailScreen`:
    ```dart
    const CommitDetailScreen({
      required this.owner,
      required this.slug,
      required this.hash,
      super.key,
    });
    ```

- [ ] **Step 1: Write failing tests in `commit_detail_screen_test.dart`**
  - Renders `headline` ("What changed?"), `TastingNoteCallout`, and `CulinaryVisualDiffCard` when `parentId` is present.
  - Omits `CulinaryVisualDiffCard` when `parentId == null` (root commit).
  - Renders full recipe snapshot preview below diff card (ingredients + connected step blocks).
- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/features/recipes/presentation/commit_detail_screen_test.dart`
Expected: FAIL (file not found)

- [ ] **Step 3: Implement `CommitDetailScreen` in `commit_detail_screen.dart`**
- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/recipes/presentation/commit_detail_screen_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/commit_detail_screen.dart app/test/features/recipes/presentation/commit_detail_screen_test.dart
git commit -m "feat(recipes): implement CommitDetailScreen with diff card, tasting note, and snapshot view"
```

---

### Task 9: Router Integration & Route Unit Tests

**Files:**
- Modify: `app/lib/core/routing/app_router.dart`
- Modify: `app/test/core/routing/app_router_test.dart`
- Delete: `app/lib/features/recipes/presentation/recipe_detail_placeholder_screen.dart`
- Delete: `app/lib/features/recipes/presentation/commit_detail_placeholder_screen.dart`

**Interfaces:**
- Replaces `RecipeDetailPlaceholderScreen` and `CommitDetailPlaceholderScreen` with `RecipeDetailScreen` and `CommitDetailScreen`.

- [ ] **Step 1: Update `app_router.dart` to route to production `RecipeDetailScreen` and `CommitDetailScreen`**
- [ ] **Step 2: Remove obsolete placeholder screen files**
- [ ] **Step 3: Update `app_router_test.dart` to verify routing to production screens**
- [ ] **Step 4: Run `app_router_test.dart` to verify PASS**

Run: `cd app; flutter test test/core/routing/app_router_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/core/routing/app_router.dart app/test/core/routing/app_router_test.dart app/lib/features/recipes/presentation/
git commit -m "feat(routing): wire production RecipeDetailScreen and CommitDetailScreen in GoRouter"
```

---

### Task 10: Widgetbook Use Cases

**Files:**
- Create: `app/widgetbook/lib/features/recipes/recipe_detail_use_case.dart`
- Create: `app/widgetbook/lib/features/recipes/culinary_visual_diff_card_use_case.dart`

**Interfaces:**
- Consumes: `RecipeDetailScreen`, `CulinaryVisualDiffCard`, `CulinaryVisualDiff`, `IngredientShift`, `TechniqueDelta`.

- [ ] **Step 1: Implement `culinary_visual_diff_card_use_case.dart` with sample shifts (swapped, blended, quantity changed, added, removed)**
- [ ] **Step 2: Implement `recipe_detail_use_case.dart` with mock repository overrides for Carbonara and Cacio e Pepe**
- [ ] **Step 3: Run Widgetbook build or analyze to verify use cases compile**

Run: `cd app/widgetbook; flutter analyze`
Expected: PASS with 0 issues.

- [ ] **Step 4: Commit**

```bash
git add app/widgetbook/lib/features/recipes/
git commit -m "feat(widgetbook): add RecipeDetailScreen and CulinaryVisualDiffCard use cases"
```

---

### Task 11: Golden Tests & Full Verification

**Files:**
- Create: `app/test/goldens/features/recipes/recipe_and_commit_view_golden_test.dart`

**Interfaces:**
- Consumes: `gastroGoldenGroup`, `GoldenScenario`, `RecipeDetailScreen`, `CommitDetailScreen`, `CulinaryVisualDiffCard`.

- [ ] **Step 1: Implement `recipe_and_commit_view_golden_test.dart`**
  - Scenarios:
    - `RecipeDetailScreen` compact (375×667, 1× default) in light & dark.
    - `RecipeDetailScreen` compact (375×667, 2× + Baker's %) in light & dark.
    - `RecipeDetailScreen` expanded (1024×768) 2-column layout in light & dark.
    - `CommitDetailScreen` with `TastingNoteCallout` and `CulinaryVisualDiffCard` in light & dark.
- [ ] **Step 2: Generate golden images**

Run: `cd app; flutter test --update-goldens test/goldens/features/recipes/recipe_and_commit_view_golden_test.dart`
Expected: Golden PNGs generated and tests pass.

- [ ] **Step 3: Run verification suite**

Run:
```powershell
cd app
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden
```
Expected: All commands exit 0 with no errors.

- [ ] **Step 4: Commit**

```bash
git add app/test/goldens/features/recipes/
git commit -m "test(goldens): add recipe detail, commit view, and culinary visual diff golden tests"
```
