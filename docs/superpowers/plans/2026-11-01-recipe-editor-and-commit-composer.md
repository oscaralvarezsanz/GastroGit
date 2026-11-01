# Recipe Editor, Commit Composer & Culinary Visual Diff Card Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the unified Recipe Editor & Commit Composer for creating new recipes (`/recipes/new`) and recording new iterations/commits (`/:owner/:slug/edit?branch=<branch>`), featuring the Connected Step Block Editor (`@ingredient` mentions, `[timer]`, `temp` quick chips, and Unused-Ingredient Coverage Bar), Live Culinary Visual Diff Card, Two-Prompt Tasting Note Commit Composer, and zero-jargon HTTP 409 `NON_FAST_FORWARD` conflict recovery sheet.

**Architecture:**
- **State & Models (`presentation/editor/models`):**
  - `RecipeEditorArgs`: Family parameter `(owner, slug, branch)` differentiating create mode (`owner == null`) from edit mode.
  - `RecipeEditorState`: Freezed state holding draft metadata, ingredients, steps, tasting note prompts, base snapshot (for diffing), expected head commit ID, submission states, and error/conflict states.
  - `RecipeEditorValidation`: Pure validation logic enforcing snapshot invariants (ADR-006..ADR-009) live as user edits.
- **Widgets (`presentation/editor/widgets`):**
  - `IngredientEditorRow`: Amount, grouped unit picker (Mass, Volume, Count, Unmeasured `to_taste`), ingredient name with duplicate-slug warnings, preparation note, and mutual exclusion for Anchor vs Optional/to_taste.
  - `ConnectedStepEditorCard`: Step number, move up/down/delete handles, multiline instruction, quick-insert bar (`+ @ingredient`, `+ ⏱ Timer`, `+ 🌡 Temp`), and auto-sync for duration/temperature tokens.
  - `IngredientCoverageBar`: Compact callout using `ConnectedStepParser.findUnusedIngredients` to indicate full coverage or list missing ingredients.
  - `TastingNoteCommitCard`: Two prompts (*What changed?* + *Why? / Tasting Note*), 500-char counter, and primary CTA (*Create Recipe* or *Record Iteration*).
  - `NonFastForwardRecoverySheet`: Modal sheet/dialog on 409 conflict offering *Save as a new Variant* or *Review against latest version*.
- **Controller (`presentation/editor/recipe_editor_controller.dart`):**
  - Riverpod Notifier managing draft mutations, reordering with preserved `StepId`s, live validation, diff calculation via `CulinarySnapshotComparator`, atomic creation (`POST /api/v1/recipes`) or iteration commit (`POST /api/v1/recipes/{owner}/{slug}/commits`), and 409 conflict handling.
- **Screen & Routing (`presentation/editor/recipe_editor_screen.dart`, `app_routes.dart`, `app_router.dart`):**
  - Responsive screen (scrollable single-column on mobile, `TwoPaneLayout` on expanded desktop with editor on left and diff/staging on right).
  - Route definitions for `/recipes/new` and `/:owner/:slug/edit` with guest auth redirect to sign-in preserving return location.

**Tech Stack:** Flutter 3.29+, Dart 3.9+, Riverpod 2.6 (`@riverpod` family notifier), GoRouter 14.8, Freezed 2.5, Alchemist (goldens), Widgetbook 3.

**Spec:** `docs/tasks/phase-4/05-recipe-editor-and-commit-composer.md` (and references `ADR-006`, `ADR-007`, `ADR-008`, `ADR-009`, `ADR-011`, `ADR-012`, `ADR-016`, `ADR-017`, `ADR-018`, `ADR-019`).

## Global Constraints

- **Snapshot Invariants (ADR-006..ADR-009):**
  - At least 1 ingredient and at least 1 step.
  - No duplicate ingredient slugs (`IngredientSlugGenerator.fromName(name)`).
  - At most 1 `anchor: true` ingredient; anchor cannot be `optional: true` and cannot use `to_taste` (`unitCode == 'to_taste'`).
  - Quantities: strictly positive `> 0`, max 3 decimal places; `to_taste` disables/clears numeric amount.
  - Steps: contiguous `1..N` numbering, preserved `StepId`s when editing/reordering existing steps, generated unique `StepId` (`step-<timestamp>-<index>`) for new steps, no `|` character in instructions or notes.
  - Metadata: `servings` in `1..100`, `prepTimeMinutes + cookTimeMinutes > 0`.
- **No-Op Commit Prevention (ADR-011):**
  - In edit mode, when `CulinarySnapshotComparator.compare(baseSnapshot, draftSnapshot).hasChanges == false`, the *Record Iteration* button remains disabled with helper text: *"Make at least one change to the ingredients, steps, or metadata to record a new iteration."*
- **Zero Data Loss on 409 NON_FAST_FORWARD (ADR-012, ADR-019 §6):**
  - When `commitsRepo.createCommit` returns `Err(NonFastForwardFailure)`, draft edits and tasting note text are completely preserved in state and `NonFastForwardRecoverySheet` is displayed.
- **Guest Protection (ADR-018 §6):**
  - Unauthenticated access to `/recipes/new` or `/:owner/:slug/edit` redirects to sign-in with `?from=`.
- **Responsive Layout (ADR-017 §7, ADR-018 §7):**
  - On `WindowSize.compact` and `WindowSize.medium`, editor and staging cards stack vertically in a single scroll view.
  - On `WindowSize.expanded` (desktop >= 1024dp), editor uses a two-pane layout: editor form on left, live `CulinaryVisualDiffCard` + `TastingNoteCommitCard` in a sticky right pane.

## Review Focus

1. **Step ID preservation on reorder:** Swapping or moving steps must preserve each step's unique `id` while renumbering `stepNumber` contiguously `1..N`, ensuring `CulinarySnapshotComparator` flags `↕ Reordered` rather than step deletion/insertion.
2. **Anchor exclusivity & toggle side-effects:** Selecting an anchor on ingredient row `A` clears anchor on any other row; marking an ingredient as `optional` or setting its unit to `to_taste` automatically clears and disables the `anchor` toggle.
3. **Automatic token sync vs manual edit in Connected Steps:** Typing `[15 min]` or `200°C` into instruction text immediately populates `durationSeconds = 900` or `temperature = 200°C`, while tapping the duration/temperature chip allows clearing or editing without corrupting text tokens.
4. **409 Conflict Recovery variant derivation:** Choosing *Save as a new Variant* in `NonFastForwardRecoverySheet` generates a valid branch slug via `BranchSlugGenerator.fromExperimentTitle(whatChanged)` (e.g. `exp/dialed-back-black-pepper`), calls `BranchesRepository.createBranch` with `sourceCommitId = expectedHeadCommitId`, then calls `CommitsRepository.createCommit(branchName: variantSlug, expectedHeadCommitId: expectedHeadCommitId)`, and navigates to the new branch.
5. **No-op detection across metadata and ingredients:** Any modification (ingredient quantity, unit, preparation, optional/anchor flag, step instruction, step order, servings, prep time, cook time, difficulty) sets `hasChanges = true`, but resetting values back to base state turns `hasChanges` back to `false` and disables the commit button.

---

### Task 1: ARB Localizations for Recipe Editor, Commit Composer & Conflict Recovery

**Files:**
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`

**Interfaces:**
- Produces: Localized strings for editor titles, ingredient rows, step cards, quick chips, coverage bar, commit composer, validation messages, and conflict recovery sheet.

- [ ] **Step 1: Add localization keys to `app_en.arb` and `app_es.arb`**

Keys to add:
- `recipeEditorNewTitle`: "New Recipe" / "Nueva receta"
- `recipeEditorEditTitle`: "Edit Recipe" / "Editar receta"
- `recipeEditorNameLabel`: "Recipe Name" / "Nombre de la receta"
- `recipeEditorNameHint`: "e.g. Traditional Carbonara" / "ej. Carbonara tradicional"
- `recipeEditorDescLabel`: "Description (optional)" / "Descripción (opcional)"
- `recipeEditorDescHint`: "A brief culinary story or context..." / "Una breve historia o contexto culinario..."
- `recipeEditorVisibilityLabel`: "Visibility" / "Visibilidad"
- `recipeEditorVisibilityPublic`: "Public — Visible to everyone" / "Pública — Visible para todos"
- `recipeEditorVisibilityPrivate`: "Private — Only you can see this" / "Privada — Solo tú puedes verla"
- `recipeEditorServingsLabel`: "Servings" / "Porciones"
- `recipeEditorPrepMinutesLabel`: "Prep (min)" / "Prep (min)"
- `recipeEditorCookMinutesLabel`: "Cook (min)" / "Cocción (min)"
- `recipeEditorDifficultyLabel`: "Difficulty" / "Dificultad"
- `recipeEditorIngredientsSection`: "Ingredients" / "Ingredientes"
- `recipeEditorAddIngredient`: "Add ingredient" / "Añadir ingrediente"
- `recipeEditorStepsSection`: "Cooking Steps" / "Pasos de cocina"
- `recipeEditorAddStep`: "Add step" / "Añadir paso"
- `recipeEditorIngredientNameHint`: "Ingredient name" / "Nombre del ingrediente"
- `recipeEditorAmountHint`: "Amount" / "Cantidad"
- `recipeEditorPrepNoteHint`: "Preparation (e.g. diced)" / "Preparación (ej. picado)"
- `recipeEditorUnitMass`: "Mass" / "Masa"
- `recipeEditorUnitVolume`: "Volume" / "Volumen"
- `recipeEditorUnitCount`: "Count" / "Unidades"
- `recipeEditorUnitUnmeasured`: "Unmeasured" / "Sin medir"
- `recipeEditorAnchorChip`: "⚖️ Anchor" / "⚖️ Ancla"
- `recipeEditorOptionalChip`: "Optional" / "Opcional"
- `recipeEditorStepNumber`: "Step {number}" / "Paso {number}"
- `recipeEditorStepInstructionHint`: "Describe what to do... Use @ingredient to mention items" / "Describe qué hacer... Usa @ingrediente para mencionarlos"
- `recipeEditorMoveUp`: "Move step up" / "Mover hacia arriba"
- `recipeEditorMoveDown`: "Move step down" / "Mover hacia abajo"
- `recipeEditorDeleteStep`: "Delete step" / "Eliminar paso"
- `recipeEditorDeleteIngredient`: "Delete ingredient" / "Eliminar ingrediente"
- `recipeEditorQuickInsertTimer`: "+ ⏱ Timer" / "+ ⏱ Temporizador"
- `recipeEditorQuickInsertTemp`: "+ 🌡 Temp" / "+ 🌡 Temp"
- `recipeEditorCoverageAllUsed`: "All ingredients mentioned in cooking steps" / "Todos los ingredientes mencionados en los pasos"
- `recipeEditorCoverageMissing`: "⚠️ Not yet mentioned in any step: {ingredients}" / "⚠️ Aún no mencionados en ningún paso: {ingredients}"
- `recipeEditorStagingSection`: "Review & Commit" / "Revisar y registrar"
- `recipeEditorWhatChangedLabel`: "What changed?" / "¿Qué cambió?"
- `recipeEditorWhatChangedHint`: "e.g. Dialed back the black pepper, added extra pasta water" / "ej. Menos pimienta negra, más agua de cocción"
- `recipeEditorTastingNoteLabel`: "Why? / Tasting Note (optional)" / "¿Por qué? / Nota de cata (opcional)"
- `recipeEditorTastingNoteHint`: "e.g. Pepper overpowered the egg emulsion last time. Result was much creamier." / "ej. La pimienta dominó la emulsión la última vez. El resultado fue mucho más cremoso."
- `recipeEditorCharsRemaining`: "{count} characters left" / "{count} caracteres restantes"
- `recipeEditorRecordIteration`: "Record Iteration" / "Registrar iteración"
- `recipeEditorCreateRecipe`: "Create Recipe" / "Crear receta"
- `recipeEditorNoChangesHelper`: "Make at least one change to the ingredients, steps, or metadata to record a new iteration." / "Haz al menos un cambio en los ingredientes, pasos o metadatos para registrar una nueva iteración."
- `recipeEditorConflictTitle`: "Iteration Conflict" / "Conflicto de iteración"
- `recipeEditorConflictSubtitle`: "Someone pushed changes to this branch while you were editing. Your draft is completely safe." / "Alguien publicó cambios en esta rama mientras editabas. Tu borrador está completamente a salvo."
- `recipeEditorConflictSaveVariant`: "Save as a new Variant (Recommended)" / "Guardar como nueva variante (Recomendado)"
- `recipeEditorConflictSaveVariantDesc`: "Creates branch '{branch}' with your changes without overwriting the latest commits." / "Crea la rama '{branch}' con tus cambios sin sobrescribir los últimos commits."
- `recipeEditorConflictReviewLatest`: "Review against latest version" / "Revisar contra la última versión"
- `recipeEditorConflictReviewLatestDesc`: "Update base comparison to latest head and review changes before committing." / "Actualizar comparación a la última versión y revisar cambios antes de registrar."
- `recipeEditorValidationNoIngredients`: "At least one ingredient is required" / "Se requiere al menos un ingrediente"
- `recipeEditorValidationNoSteps`: "At least one step is required" / "Se requiere al menos un paso"
- `recipeEditorValidationDuplicateIngredient`: "Duplicate ingredient name: {name}" / "Nombre de ingrediente duplicado: {name}"
- `recipeEditorValidationInvalidQuantity`: "Quantity must be greater than zero" / "La cantidad debe ser mayor que cero"
- `recipeEditorValidationInvalidTime`: "Total time (prep + cook) must be greater than zero" / "El tiempo total (prep + cocción) debe ser mayor que cero"
- `recipeEditorValidationInvalidServings`: "Servings must be between 1 and 100" / "Las porciones deben estar entre 1 y 100"
- `recipeEditorValidationPipeForbidden`: "Character '|' is not allowed in instructions or notes" / "El carácter '|' no está permitido en instrucciones ni notas"

- [ ] **Step 2: Run Flutter localization generator**

Run: `cd app; flutter gen-l10n`
Expected: Generation completes with 0 errors.

- [ ] **Step 3: Commit**

```bash
git add app/lib/core/l10n/arb/app_en.arb app/lib/core/l10n/arb/app_es.arb app/lib/core/l10n/gen/
git commit -m "feat(l10n): add localization keys for recipe editor and commit composer"
```

---

### Task 2: Multiline Support for `GgTextField`

**Files:**
- Modify: `app/lib/design_system/components/inputs/gg_text_field.dart:1-197`
- Modify: `app/test/goldens/design_system/components/inputs_golden_test.dart` or unit test

**Interfaces:**
- Produces:
  - `GgTextField` with optional `maxLines: int?` (defaults to 1), `minLines: int?`, and `expands: bool` (default false).

- [ ] **Step 1: Write test for multiline `GgTextField`**

In `app/test/features/recipes/presentation/editor/gg_text_field_multiline_test.dart`:
```dart
testWidgets('GgTextField forwards maxLines and minLines to TextField', (tester) async {
  await tester.pumpWidget(
    const MaterialApp(
      home: Scaffold(
        body: GgTextField(
          label: 'Instructions',
          maxLines: 4,
          minLines: 2,
        ),
      ),
    ),
  );
  final textField = tester.widget<TextField>(find.byType(TextField));
  expect(textField.maxLines, 4);
  expect(textField.minLines, 2);
});
```

- [ ] **Step 2: Verify test fails before adding `maxLines` to `GgTextField`**

Run: `cd app; flutter test test/features/recipes/presentation/editor/gg_text_field_multiline_test.dart`
Expected: Compilation failure or argument error.

- [ ] **Step 3: Update `GgTextField` in `app/lib/design_system/components/inputs/gg_text_field.dart`**

Add `maxLines: 1`, `minLines`, and pass them to the underlying `TextField`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/recipes/presentation/editor/gg_text_field_multiline_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/design_system/components/inputs/gg_text_field.dart app/test/features/recipes/presentation/editor/gg_text_field_multiline_test.dart
git commit -m "feat(design-system): add multiline support to GgTextField"
```

---

### Task 3: State & Models: `RecipeEditorArgs`, `RecipeEditorState` & Validation Logic

**Files:**
- Create: `app/lib/features/recipes/presentation/editor/models/recipe_editor_args.dart`
- Create: `app/lib/features/recipes/presentation/editor/models/recipe_editor_state.dart`
- Create: `app/lib/features/recipes/presentation/editor/models/recipe_editor_validation.dart`
- Test: `app/test/features/recipes/presentation/editor/recipe_editor_validation_test.dart`

**Interfaces:**
- Consumes: `IngredientView`, `QuantityView`, `StepView`, `TemperatureView`, `CookingMetadataView`, `RecipeSnapshotView`, `CulinarySnapshotComparator`, `IngredientSlugGenerator`.
- Produces:
  - `RecipeEditorArgs`: `@freezed` class with `owner: String?`, `slug: String?`, `branch: String?`. `isCreate => owner == null`.
  - `RecipeEditorState`: `@freezed` class containing all editor form state, draft snapshot, base snapshot, validation summary, diff, and submission status.
  - `RecipeEditorValidation`: Pure domain helper with `validateSnapshot(RecipeSnapshotView, {bool isCreate, String? name}) -> List<String>`.

- [ ] **Step 1: Write failing validation test `recipe_editor_validation_test.dart`**

Test cases:
- Snapshot with 0 ingredients returns error "At least one ingredient is required".
- Snapshot with 0 steps returns error "At least one step is required".
- Duplicate ingredient names (resolving to same slug) return error "Duplicate ingredient name: ...".
- More than 1 anchor ingredient returns error.
- Anchor ingredient marked `optional` or unit `to_taste` returns error.
- Ingredient quantity <= 0 returns error.
- Step instructions containing `|` return error.
- Servings not in 1..100 returns error.
- Prep time + cook time <= 0 returns error.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/features/recipes/presentation/editor/recipe_editor_validation_test.dart`
Expected: FAIL (file not found).

- [ ] **Step 3: Implement `RecipeEditorArgs`, `RecipeEditorState`, and `RecipeEditorValidation`**

Implement `recipe_editor_args.dart`, `recipe_editor_state.dart`, and `recipe_editor_validation.dart` with pure invariants checking.
Run code generator: `cd app; dart run build_runner build --delete-conflicting-outputs`.

- [ ] **Step 4: Run validation tests to verify they pass**

Run: `cd app; flutter test test/features/recipes/presentation/editor/recipe_editor_validation_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/editor/models/ app/test/features/recipes/presentation/editor/recipe_editor_validation_test.dart
git commit -m "feat(recipes): implement recipe editor state models and pure validation invariants"
```

---

### Task 4: Unit-Aware `IngredientEditorRow` Widget

**Files:**
- Create: `app/lib/features/recipes/presentation/editor/widgets/ingredient_editor_row.dart`
- Test: `app/test/features/recipes/presentation/editor/ingredient_editor_row_test.dart`

**Interfaces:**
- Consumes: `IngredientView`, `QuantityView`, `GgTextField`, `GgChip`, `GgIconButton`, `QuantityFormatter`.
- Produces:
  - `IngredientEditorRow`: Widget with callbacks:
    - `onChanged(IngredientView updated)`
    - `onDelete()`
    - `isDuplicateSlug: bool`
    - `hasOtherAnchor: bool`

- [ ] **Step 1: Write failing test in `ingredient_editor_row_test.dart`**

Test cases:
- Renders Amount, Unit selector, Ingredient Name, Preparation note, Anchor toggle, Optional toggle, and Delete button.
- Selecting `to_taste` hides or disables the numeric Amount field and sets `quantity.amount = null`.
- Toggling Anchor sets `anchor = true` and `optional = false`.
- If unit is `to_taste` or `optional == true`, Anchor button is disabled.
- Entering duplicate ingredient name triggers `duplicateSlug` warning text.
- Tapping delete icon triggers `onDelete`.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/features/recipes/presentation/editor/ingredient_editor_row_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `IngredientEditorRow`**

Implement grouped unit selector (Mass: `g`, `kg`, `mg`; Volume: `ml`, `l`, `cl`, `dl`, `tsp`, `tbsp`, `cup`; Count: `unit`, `pc`, `clove`, `slice`, `pinch`; Unmeasured: `to_taste`), tabular decimal text input, preparation note, and toggle chips.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/recipes/presentation/editor/ingredient_editor_row_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/editor/widgets/ingredient_editor_row.dart app/test/features/recipes/presentation/editor/ingredient_editor_row_test.dart
git commit -m "feat(recipes): implement unit-aware IngredientEditorRow widget"
```

---

### Task 5: `ConnectedStepEditorCard` & `IngredientCoverageBar` Widgets

**Files:**
- Create: `app/lib/features/recipes/presentation/editor/widgets/ingredient_coverage_bar.dart`
- Create: `app/lib/features/recipes/presentation/editor/widgets/connected_step_editor_card.dart`
- Test: `app/test/features/recipes/presentation/editor/connected_step_editor_card_test.dart`

**Interfaces:**
- Consumes: `StepView`, `IngredientView`, `ConnectedStepParser`, `GgTextField`, `GgChip`, `GgIconButton`.
- Produces:
  - `IngredientCoverageBar`: Shows green checkmark if `unusedIngredients.isEmpty`, else warning message listing unused ingredient names.
  - `ConnectedStepEditorCard`: Step instruction text area with move up/down/delete handles, quick-insert chips for available ingredients (`+ @slug`), timer (`+ ⏱ Timer`), temperature (`+ 🌡 Temp`), and structured chip displays.

- [ ] **Step 1: Write failing test `connected_step_editor_card_test.dart`**

Test cases:
- Tapping quick-insert chip `+ @guanciale` inserts `@guanciale` into step instruction at cursor / end of text.
- Typing `"Bake at 200°C for [35 min]"` automatically detects and synchronizes `temperature = 200°C` and `durationSeconds = 2100`.
- Tapping delete invokes `onDelete`.
- `IngredientCoverageBar` displays warning badge listing "Pecorino Romano, Black pepper" when those ingredients are unmentioned.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/features/recipes/presentation/editor/connected_step_editor_card_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `IngredientCoverageBar` and `ConnectedStepEditorCard`**

Implement quick insert bar, regex/parser token syncing via `ConnectedStepParser`, move handles, and coverage bar.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/recipes/presentation/editor/connected_step_editor_card_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/editor/widgets/connected_step_editor_card.dart app/lib/features/recipes/presentation/editor/widgets/ingredient_coverage_bar.dart app/test/features/recipes/presentation/editor/connected_step_editor_card_test.dart
git commit -m "feat(recipes): implement ConnectedStepEditorCard and IngredientCoverageBar"
```

---

### Task 6: `TastingNoteCommitCard` Widget

**Files:**
- Create: `app/lib/features/recipes/presentation/editor/widgets/tasting_note_commit_card.dart`
- Test: `app/test/features/recipes/presentation/editor/tasting_note_commit_card_test.dart`

**Interfaces:**
- Consumes: `TastingNoteMessageCodec`, `GgTextField`, `GgButton`.
- Produces:
  - `TastingNoteCommitCard`: Two prompts (*What changed?* + *Why? / Tasting Note*), 500-char counter, submit button with disabled state and helper message.

- [ ] **Step 1: Write failing test `tasting_note_commit_card_test.dart`**

Test cases:
- Renders prompt 1 (*What changed?*) and prompt 2 (*Why? / Tasting Note*).
- Character counter shows remaining capacity out of 500 characters.
- In edit mode, when `hasChanges == false`, button is disabled with message *"Make at least one change to the ingredients, steps, or metadata to record a new iteration."*.
- When `hasChanges == true` and `whatChanged` is non-empty, CTA is enabled and tapping triggers `onSubmit`.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/features/recipes/presentation/editor/tasting_note_commit_card_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `TastingNoteCommitCard`**

Implement `tasting_note_commit_card.dart` with character counting, text inputs, error display, and submit button.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/recipes/presentation/editor/tasting_note_commit_card_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/editor/widgets/tasting_note_commit_card.dart app/test/features/recipes/presentation/editor/tasting_note_commit_card_test.dart
git commit -m "feat(recipes): implement TastingNoteCommitCard with 500-char counter"
```

---

### Task 7: `NonFastForwardRecoverySheet` Widget

**Files:**
- Create: `app/lib/features/recipes/presentation/editor/widgets/non_fast_forward_recovery_sheet.dart`
- Test: `app/test/features/recipes/presentation/editor/non_fast_forward_recovery_sheet_test.dart`

**Interfaces:**
- Consumes: `BranchSlugGenerator`, `GgCard`, `GgButton`, `GgTextField`.
- Produces:
  - `NonFastForwardRecoverySheet`: Sheet/dialog offering:
    - *Save as a new Variant (Recommended)* with derived branch slug input.
    - *Review against latest version*.

- [ ] **Step 1: Write failing test `non_fast_forward_recovery_sheet_test.dart`**

Test cases:
- Pre-fills suggested branch name from `whatChanged` via `BranchSlugGenerator.fromExperimentTitle`.
- Tapping *Save as a new Variant* invokes `onSaveAsVariant(branchName)`.
- Tapping *Review against latest version* invokes `onReviewLatest()`.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/features/recipes/presentation/editor/non_fast_forward_recovery_sheet_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `NonFastForwardRecoverySheet`**

Implement sheet responsive layout (`showGgBottomSheet` on mobile, `showGgDialog` on desktop).

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/recipes/presentation/editor/non_fast_forward_recovery_sheet_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/editor/widgets/non_fast_forward_recovery_sheet.dart app/test/features/recipes/presentation/editor/non_fast_forward_recovery_sheet_test.dart
git commit -m "feat(recipes): implement NonFastForwardRecoverySheet for 409 conflict recovery"
```

---

### Task 8: `RecipeEditorController` (@riverpod Notifier)

**Files:**
- Create: `app/lib/features/recipes/presentation/editor/recipe_editor_controller.dart`
- Test: `app/test/features/recipes/presentation/editor/recipe_editor_controller_test.dart`

**Interfaces:**
- Consumes: `RecipesRepository`, `CommitsRepository`, `BranchesRepository`, `RecipeSnapshotViewMapper`, `CulinarySnapshotComparator`, `RecipeEditorValidation`.
- Produces:
  - `recipeEditorControllerProvider(RecipeEditorArgs args)`:
    - `updateMetadata(...)`
    - `addIngredient()`, `updateIngredient(int index, IngredientView)`, `removeIngredient(int index)`
    - `addStep()`, `updateStep(int index, StepView)`, `removeStep(int index)`, `reorderSteps(int oldIndex, int newIndex)`
    - `setWhatChanged(String)`, `setTastingNote(String)`
    - `submitRecipe()` -> returns created `RecipeDetail` in create mode
    - `submitCommit()` -> creates commit with `expectedHeadCommitId`
    - `saveAsNewVariant(String variantName)` -> creates branch + commits, handles conflict
    - `refreshLatestBaseCommit()` -> pulls latest head commit, updates `expectedHeadCommitId` and `baseSnapshot`

- [ ] **Step 1: Write failing controller test `recipe_editor_controller_test.dart`**

Test cases:
- Toggling anchor on ingredient B automatically clears anchor on ingredient A.
- Reordering step 2 and step 1 preserves their respective `StepId`s while updating `stepNumber` contiguously.
- Detects unused ingredients via `ConnectedStepParser.findUnusedIngredients`.
- Submitting in edit mode with no changes fails validation.
- When `createCommit` returns `NonFastForwardFailure`, controller sets `conflictFailure` state without losing draft snapshot or tasting note.
- `saveAsNewVariant` calls `createBranch` then `createCommit` on the new branch with `expectedHeadCommitId`.
- `refreshLatestBaseCommit` updates `baseSnapshot` and `expectedHeadCommitId` to the latest commit.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/features/recipes/presentation/editor/recipe_editor_controller_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `RecipeEditorController` and run code generator**

Run: `cd app; dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 4: Run controller test to verify it passes**

Run: `cd app; flutter test test/features/recipes/presentation/editor/recipe_editor_controller_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/editor/recipe_editor_controller* app/test/features/recipes/presentation/editor/recipe_editor_controller_test.dart
git commit -m "feat(recipes): implement RecipeEditorController with CAS submit and conflict recovery"
```

---

### Task 9: `RecipeEditorScreen`

**Files:**
- Create: `app/lib/features/recipes/presentation/editor/recipe_editor_screen.dart`
- Test: `app/test/features/recipes/presentation/editor/recipe_editor_screen_test.dart`

**Interfaces:**
- Consumes: `RecipeEditorController`, `IngredientEditorRow`, `ConnectedStepEditorCard`, `IngredientCoverageBar`, `CulinaryVisualDiffCard`, `TastingNoteCommitCard`, `NonFastForwardRecoverySheet`, `TwoPaneLayout`.
- Produces:
  - `RecipeEditorScreen`: Full editor screen supporting both create mode (`args.isCreate == true`) and edit mode.

- [ ] **Step 1: Write failing screen test `recipe_editor_screen_test.dart`**

Test cases:
- Create mode: renders recipe name, description, visibility, initial snapshot inputs, and CTA "Create Recipe". Submitting valid input navigates to `/:owner/:slug`.
- Edit mode: renders existing ingredients, steps, metadata, live `CulinaryVisualDiffCard`, and "Record Iteration" CTA.
- Editing ingredient quantity (e.g. Guanciale 100g -> 150g) updates visual diff card (+50%) and enables "Record Iteration".
- 409 conflict automatically displays `NonFastForwardRecoverySheet`.

- [ ] **Step 2: Run test to verify failure**

Run: `cd app; flutter test test/features/recipes/presentation/editor/recipe_editor_screen_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `RecipeEditorScreen`**

Implement responsive layout (stacked on mobile, `TwoPaneLayout` with sticky right pane on desktop), draft validation feedback, conflict modal triggering, and navigation on success.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app; flutter test test/features/recipes/presentation/editor/recipe_editor_screen_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/editor/recipe_editor_screen.dart app/test/features/recipes/presentation/editor/recipe_editor_screen_test.dart
git commit -m "feat(recipes): implement RecipeEditorScreen with live culinary diff and commit composer"
```

---

### Task 10: Routing & Deep Linking Integration

**Files:**
- Modify: `app/lib/core/routing/app_routes.dart`
- Modify: `app/lib/core/routing/app_router.dart`
- Modify: `app/lib/features/recipes/presentation/recipe_detail_screen.dart:227-230`
- Test: `app/test/core/routing/app_router_test.dart` (or new test)

**Interfaces:**
- Consumes: `AppRoutes.newRecipe`, `AppRoutes.editRecipePattern`, `RecipeEditorScreen`.
- Produces:
  - `AppRoutes.editRecipePattern = '/:owner/:slug/edit'`
  - `AppRoutes.editRecipe(String owner, String slug, {String? branch})`
  - Routes registered in `GoRouter` with unauthenticated guest redirect to sign-in (`AppRoutes.signInWithFrom(...)`).

- [ ] **Step 1: Write router test for `/recipes/new` and `/:owner/:slug/edit`**

Test cases:
- Navigating to `/recipes/new` when unauthenticated redirects to `/sign-in?from=%2Frecipes%2Fnew`.
- Navigating to `/recipes/new` when authenticated renders `RecipeEditorScreen(args: RecipeEditorArgs())`.
- Navigating to `/:owner/:slug/edit?branch=exp/pepper` renders `RecipeEditorScreen(args: RecipeEditorArgs(owner: ..., slug: ..., branch: ...))`.
- Update `RecipeDetailScreen.dart` edit button action to use `AppRoutes.editRecipe(owner, slug, branch: ...)`.

- [ ] **Step 2: Verify test fails before wiring routes**

Run: `cd app; flutter test test/core/routing/`
Expected: FAIL.

- [ ] **Step 3: Wire routes in `app_routes.dart` and `app_router.dart`**

Add routes and guest redirects.

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd app; flutter test test/core/routing/`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/core/routing/ app/lib/features/recipes/presentation/recipe_detail_screen.dart
git commit -m "feat(routing): wire recipe creation and iteration editor routes with guest auth guards"
```

---

### Task 11: Widgetbook Use Case & Golden Tests

**Files:**
- Create: `app/widgetbook/lib/features/recipes/recipe_editor_use_case.dart`
- Create: `app/test/goldens/features/recipes/recipe_editor_golden_test.dart`

**Interfaces:**
- Produces:
  - Widgetbook use case displaying `RecipeEditorScreen` in create mode and edit mode.
  - Alchemist golden tests capturing `RecipeEditorScreen` (with `IngredientCoverageBar`, `CulinaryVisualDiffCard`, `TastingNoteCommitCard`) and `NonFastForwardRecoverySheet` in light and dark themes.

- [ ] **Step 1: Implement `recipe_editor_use_case.dart` in Widgetbook**

Create Widgetbook use cases for create mode, edit mode with diff, and conflict recovery sheet.

- [ ] **Step 2: Implement Alchemist golden test `recipe_editor_golden_test.dart`**

Set up golden test scenarios for `RecipeEditorScreen` (create mode and edit mode) and `NonFastForwardRecoverySheet` across light and dark themes.

- [ ] **Step 3: Run golden test to generate/verify snapshots**

Run: `cd app; flutter test test/goldens/features/recipes/recipe_editor_golden_test.dart --update-goldens`
Expected: Golden images generated and matching.

- [ ] **Step 4: Commit**

```bash
git add app/widgetbook/lib/features/recipes/recipe_editor_use_case.dart app/test/goldens/features/recipes/
git commit -m "test(goldens): add golden tests and widgetbook use cases for recipe editor and composer"
```

---

### Task 12: Full Verification Checklist

**Files:**
- All modified and created files.

- [ ] **Step 1: Generate localizations**
Run: `cd app; flutter gen-l10n`

- [ ] **Step 2: Run code generation**
Run: `cd app; dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 3: Format code**
Run: `cd app; dart format --output=none --set-exit-if-changed lib test`

- [ ] **Step 4: Run static analysis**
Run: `cd app; flutter analyze`
Expected: 0 warnings, 0 errors.

- [ ] **Step 5: Run all unit and widget tests**
Run: `cd app; flutter test --exclude-tags golden`
Expected: All tests pass.

- [ ] **Step 6: Run golden tests**
Run: `cd app; flutter test --tags golden`
Expected: All golden tests pass.

- [ ] **Step 7: Final integration commit**
```bash
git commit --allow-empty -m "chore: complete task 05 recipe editor and commit composer verification"
```
