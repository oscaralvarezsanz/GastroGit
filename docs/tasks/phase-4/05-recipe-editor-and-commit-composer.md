# Task 05 — Recipe Editor, Commit Composer & Culinary Visual Diff Card

- **Phase:** Phase 4 — MVP Features in the App
- **Area:** `app/lib/features/recipes/presentation/editor`
- **Decision Record:** [ADR-006](../../decisions/006-quantities-and-units.md)–[ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)
- **Depends On:** [Task 01](01-culinary-domain-services-and-repositories.md), [Task 03](03-recipe-and-commit-view.md), [Task 04](04-branches-and-variants.md)
- **Suggested Branch:** `feat/app-recipe-editor-and-composer`

---

## 1. Objective

Implement the unified **Recipe Editor & Commit Composer** supporting both:
- **Creating a brand-new Recipe** (`/recipes/new`, calling `POST /api/v1/recipes` atomically with metadata, initial snapshot, and initial tasting-note commit message per [ADR-016 §2](../../decisions/016-rest-api-contract-and-error-handling.md)), and
- **Editing an existing Recipe / Recording a new Iteration (Commit)** (`/:owner/:slug/edit?branch=<branch>`, calling `POST /api/v1/recipes/{owner}/{slug}/commits` with `expectedHeadCommitId`),

featuring the three core culinary innovations approved in [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md):
1. **Connected Step Block Editor (`@ingredient` mentions, `[timer]` / `temp` quick chips, & Unused-Ingredient Coverage Bar).**
2. **Live Culinary Visual Diff Card** (Ingredient Shift Chips + Technique Delta Highlights) comparing the working snapshot against the base branch head snapshot.
3. **Two-Prompt "Tasting Note" Commit Composer** (*What changed?* + *Why? / Tasting Note*) and **zero-jargon `NON_FAST_FORWARD` (`409`) Conflict Recovery**.

---

## 2. Constraints

1. **Snapshot Invariants Enforced Live in the Editor (ADR-006..ADR-009):**
   - At least 1 ingredient and at least 1 step.
   - No duplicate ingredient slugs (`IngredientSlugGenerator.fromName(name)`).
   - At most 1 `anchor: true` ingredient; an `anchor` ingredient cannot be `optional: true` and cannot use `to_taste` (`UnmeasuredQuantity`).
   - Quantities: strictly positive `> 0`, at most 3 decimal places; `to_taste` disables/clears the numeric amount input.
   - Steps: contiguous `1..N` numbering, preserved `StepId`s when editing/reordering existing steps, generated `StepId` (`step-<n>` or UUID slug) for newly added steps, no `|` character in names/notes/instructions.
   - Metadata: `servings` in `1..100`, `prepTimeMinutes + cookTimeMinutes > 0`.
2. **No-Op Commit Prevention (ADR-011):**
   - In edit mode, if `CulinarySnapshotComparator.compare(baseSnapshot, draftSnapshot).hasChanges == false`, the *Record Iteration* button stays disabled with helper message *"Make at least one change to the ingredients, steps, or metadata to record a new iteration."*
3. **Zero Data Loss on `409 NON_FAST_FORWARD` (ADR-012, ADR-019 §6):**
   - When `POST .../commits` returns `NonFastForwardFailure`, the chef's draft snapshot and tasting note remain intact and the **Conflict Recovery Dialog/Sheet** lets them either:
     1. **Save as a new Variant (Branch)** from the original `expectedHeadCommitId` (`POST .../branches` + `POST .../commits` in one automatic step), or
     2. **Review against latest version** (fetches the new head commit of the branch, updates `baseSnapshot` and `expectedHeadCommitId`, and re-renders the `CulinaryVisualDiffCard`).

---

## 3. Files to Create / Modify

```text
app/lib/features/recipes/presentation/editor/
├── models/
│   └── recipe_editor_state.dart                     # @freezed state for create vs edit mode, draft snapshot, validation, diff
├── recipe_editor_controller.dart                    # @riverpod Notifier managing ingredients, steps, metadata, submit & conflict recovery
├── recipe_editor_screen.dart                        # full editor + staging composer screen (/recipes/new & /:owner/:slug/edit)
└── widgets/
    ├── ingredient_editor_row.dart                   # unit-aware amount + grouped unit selector + name + prep + optional/anchor toggles
    ├── connected_step_editor_card.dart              # step instruction with @ingredient autocomplete chips, [timer] & temp sync, reorder handles
    ├── ingredient_coverage_bar.dart                 # shows✓ used ingredients and ⚠️ unused ingredients across steps
    ├── tasting_note_commit_card.dart                # two-prompt "What changed?" + "Why? / Tasting Note" card with 500-char counter
    └── non_fast_forward_recovery_sheet.dart         # zero-jargon 409 conflict resolution sheet/dialog

app/lib/core/routing/
├── app_routes.dart                                  # add AppRoutes.newRecipe ('/recipes/new') and AppRoutes.editRecipe ('/:owner/:slug/edit')
└── app_router.dart                                  # wire routes + auth redirect for guests
app/widgetbook/lib/features/recipes/
└── recipe_editor_use_case.dart
app/test/features/recipes/presentation/editor/
├── recipe_editor_controller_test.dart
├── ingredient_editor_row_test.dart
├── connected_step_editor_card_test.dart
├── recipe_editor_screen_test.dart
└── non_fast_forward_recovery_sheet_test.dart
app/test/goldens/features/recipes/
└── recipe_editor_golden_test.dart
```

---

## 4. Detailed Specifications

### 4.1 Unit-Aware `IngredientEditorRow`
- Inputs:
  - **Amount (`GgTextField`):** tabular numbers, decimal keyboard; hidden/disabled when unit is `to_taste`.
  - **Unit Selector (`DropdownButton` / bottom sheet picker):** grouped by dimension with localised labels:
    - *Mass:* `g`, `kg`, `mg`
    - *Volume:* `ml`, `l`, `cl`, `dl`, `tsp`, `tbsp`, `cup`
    - *Count:* `unit` (`×`), `pc`, `clove`, `slice`, `pinch`
    - *Unmeasured:* `to_taste` (*"to taste"* / *"al gusto"*)
  - **Ingredient Name (`GgTextField`):** shows live duplicate-slug warning if another row already resolves to the same `IngredientSlug`.
  - **Preparation note (`GgTextField`):** optional (e.g. *"cut into strips"*, *"finely grated"*).
  - **Flags:**
    - `⚖️ Anchor` toggle chip (Saffron): selecting it on row `i` automatically unsets `anchor` on any other row (enforcing the single-anchor rule without friction) and disables if `unit == 'to_taste'` or `optional == true`.
    - `Optional` toggle chip.

### 4.2 `ConnectedStepEditorCard` & `IngredientCoverageBar` (ADR-019 §4)
- **`IngredientCoverageBar`** (displayed above the Steps section):
  - Uses `ConnectedStepParser.findUnusedIngredients(ingredients, steps)`.
  - Shows a green summary when all ingredients are referenced in steps, or a warm Saffron hint listing unreferenced ingredients (e.g. *"⚠️ Not yet mentioned in any step: Pecorino Romano, Black pepper"*).
- **`ConnectedStepEditorCard`:**
  - Displays the step number (`1..N`), move-up / move-down / drag reorder controls, and delete button.
  - Below the instruction text field, shows a horizontal **Quick Insert Bar**:
    - Tapping an ingredient chip (e.g. `+ @guanciale (150 g)`) or typing `@` inserts `@<slug>` at the cursor position.
    - Tapping `+ ⏱ Timer` or typing `[10 min]` syncs `durationSeconds` (`600 s`) and shows the structured duration chip (which can also be edited or cleared directly).
    - Tapping `+ 🌡 Temp` or typing `180°C` syncs `temperature` (`180 °C`) and shows the structured temperature chip (`°C` / `°F`).

### 4.3 Staging Area: `CulinaryVisualDiffCard` + `TastingNoteCommitCard`
- In **Edit Mode** (`/:owner/:slug/edit`):
  - Renders `CulinaryVisualDiffCard` (from Task 03) live at the bottom of the editor (or in the right-hand sticky pane on `expanded` desktop screens), showing the exact **Ingredient Shift Chips** and **Technique Delta Highlights** vs. the base commit.
  - Below the visual diff card, renders **`TastingNoteCommitCard`**:
    - Prompt 1 (required): **What changed?** (`GgTextField`, hint: *"e.g. Dialed back the black pepper, added extra pasta water"*).
    - Prompt 2 (optional): **Why? / Tasting Note** (`GgTextField`, 2–3 lines, hint: *"e.g. Pepper overpowered the egg emulsion last time. Result was much creamier."*).
    - Character counter showing remaining characters out of `500` via `TastingNoteMessageCodec.remainingCharacters(...)`.
    - Primary CTA: **Record Iteration** (`GgButton`).
- In **Create Mode** (`/recipes/new`):
  - Top card includes **Recipe Name**, optional **Description**, and **Visibility** selector (*Public* / *Private*).
  - Commit message defaults to `"Initial recipe"` (editable via the same Tasting Note card).
  - Primary CTA: **Create Recipe** (`GgButton`).

### 4.4 `NonFastForwardRecoverySheet` (`409 NON_FAST_FORWARD`)
- Triggered automatically when `CommitsRepository.createCommit` returns `Err(NonFastForwardFailure)`.
- Presents two clear cards:
  1. **Save as a new Variant (Recommended):**
     - Pre-fills a branch name derived from the chef's *What changed?* headline (`BranchSlugGenerator.fromExperimentTitle(whatChanged)`), e.g. `exp/dialed-back-black-pepper`.
     - On tap: calls `BranchesRepository.createBranch(name: variantName, sourceCommitId: originalExpectedHeadId)` followed by `CommitsRepository.createCommit(branchName: variantName, expectedHeadCommitId: originalExpectedHeadId, ...)`, then navigates to the new variant!
  2. **Review against latest version:**
     - On tap: fetches the latest head commit of the current branch, updates `baseCommit` and `expectedHeadCommitId` in `RecipeEditorController`, closes the sheet, and scrolls to the refreshed `CulinaryVisualDiffCard` so the chef can review and click *Record Iteration*.

---

## 5. Required Tests

1. **`recipe_editor_controller_test`:**
   - Enforces single anchor ingredient (toggling anchor on ingredient B clears anchor on ingredient A).
   - Blocks `to_taste` ingredient from becoming anchor.
   - Reordering step 2 and step 1 preserves their respective `StepId`s while renumbering `stepNumber` to `1..N` (so `CulinarySnapshotComparator` detects `↕ Reordered` rather than deleting/recreating steps!).
   - Detects unused ingredients via `ConnectedStepParser.findUnusedIngredients`.
2. **`connected_step_editor_card_test`:**
   - Tapping quick-insert chip `+ @guanciale` inserts `@guanciale` into the step instruction.
   - Typing `"Bake at 200°C for [35 min]"` auto-populates `temperature = 200 °C` and `durationSeconds = 2100`.
3. **`recipe_editor_screen_test`:**
   - Create mode (`/recipes/new`): submitting valid name, ingredients, and steps calls `RecipesRepository.createRecipe` and navigates to `/:owner/:slug`.
   - Edit mode (`/:owner/:slug/edit`): changing Guanciale from `100 g` to `150 g` updates the live `CulinaryVisualDiffCard` with `+ Guanciale · 100 g → 150 g (+50%)`, enables the *Record Iteration* button, encodes `"What changed — Why: Tasting note"`, and calls `CommitsRepository.createCommit`.
4. **`non_fast_forward_recovery_sheet_test`:**
   - Simulating `NonFastForwardFailure` opens the recovery sheet without clearing the user's draft edits.
   - Choosing *Save as a new Variant* calls `createBranch` + `createCommit` with `originalExpectedHeadId` and navigates to the new branch.
   - Choosing *Review against latest version* updates `expectedHeadCommitId` to the latest head commit and refreshes the diff card.
5. **Goldens (`recipe_editor_golden_test`):**
   - `RecipeEditorScreen` (with `IngredientCoverageBar`, `CulinaryVisualDiffCard`, and `TastingNoteCommitCard`) and `NonFastForwardRecoverySheet` in light + dark.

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

- [ ] Creating a new recipe and committing a new iteration (including `409 NON_FAST_FORWARD` conflict recovery) work end-to-end against the backend.
