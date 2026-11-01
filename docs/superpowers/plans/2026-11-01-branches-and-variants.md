# Variants / Branches (Switcher, Creator & Delete) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the complete Variants (Branches) user experience across Recipe View, Commit View, and History Graph following the "Kitchen First, Git Under the Hood" design ([ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)): responsive Variant Switcher sheet/dialog, natural-language friendly Variant Creator with culinary presets and live slug preview, protected default branch deletion, and integration with Recipe View and Commit View.

**Architecture:**
- **Domain Layer:**
  - `BranchNameValidator`: Pure validator enforcing ADR-012 branch name invariants (`1..50` chars, case-insensitive `!= 'head'`, `^[a-z0-9]+(-[a-z0-9]+)*(/[a-z0-9]+(-[a-z0-9]+)*)*$`), returning typed `BranchValidationError?`.
  - `BranchSlugGenerator`: Extend with configurable prefix (`exp`) and Spanish/English culinary title normalisation to valid branch slugs with clean hyphen truncation `<= 50` chars.
- **State Layer:**
  - `BranchesController`: Family `@riverpod` controller (`owner`, `slug`) managing branch listing, branch creation (`createBranch`), and branch deletion (`deleteBranch`) with cache invalidation of dependent recipe states.
- **Presentation Layer:**
  - `VariantSwitcherSheet`: Displays recipe branches with lane-colored `BranchPill`, original recipe badge, short commit hash, checkmark for active variant, deletion action with confirmation dialog for non-default branches (owner-only), and a "Start a new Variant" CTA.
  - `CreateVariantSheet`: Natural-language input ("What are you experimenting with?"), one-tap culinary preset chips (*🌶 Spicier*, *🌱 Plant-based*, *⚡ Quick weeknight*, *🧀 Extra rich*, *🧂 Less salt / mild*), live monospace preview (`⎇ exp/<slug>`), power-user custom ID editor with inline validation, and `ConflictFailure` handling.
- **Screen Integration:**
  - `RecipeDetailScreen`: Wire `BranchPill.onTap` to open `showVariantSwitcher`.
  - `CommitDetailScreen`: Add "Start a Variant" CTA to header/actions allowing the owner to branch directly from historical iterations.

**Tech Stack:** Flutter 3.29+, Dart 3.9+, Riverpod 2.6 (`AsyncNotifier`), GoRouter 14.8, Freezed 2.5, Alchemist (goldens), Widgetbook 3.

**Spec:** `docs/tasks/phase-4/04-branches-and-variants.md` (and references `ADR-012`, `ADR-017`, `ADR-018`, `ADR-019`).

## Global Constraints

- **Kitchen-First, Git Under the Hood (ADR-019 §1 & §6):** Natural language experiment prompt and one-tap culinary preset chips generate valid Git branch refs automatically without requiring Git knowledge, while power users can inspect and edit the branch ID directly.
- **Default Branch Protection (ADR-012, ADR-019 §6):** The default branch (`isDefault == true`) never displays a delete action in the UI.
- **Destructive Deletion Confirmation:** Deleting any non-default variant requires explicit confirmation through `showGgDialog(destructive: true)`. If the currently viewed branch is deleted, the app automatically navigates back to the recipe's default branch (`main`).
- **Guest Handling (ADR-018 §6):** Unauthenticated guests and non-owners can switch variants to read them; only recipe owners see creation and deletion controls. Guests tapping a branch creation CTA are prompted with `showRequireAuthSheet`.
- **Responsive Presentation (ADR-017 §7):** On compact viewports (`< 600`), sheets open via `showGgBottomSheet`; on medium/expanded viewports (`>= 600`), dialogs open via `showGgDialog`.

## Review Focus

1. **Preset and natural language slug synchronization:** Selecting a culinary preset chip or typing in the experiment text field immediately derives a valid `exp/<slug>` preview via `BranchSlugGenerator`, and switching to manual ID editing preserves user modifications unless a new preset is chosen.
2. **Strict ADR-012 Branch Name validation:** Custom branch IDs reject empty strings, strings exceeding 50 characters, `head`/`HEAD` in any casing, consecutive slashes/hyphens, leading/trailing hyphens or slashes, uppercase characters, and special characters with typed validation error messages.
3. **HTTP 409 ConflictFailure handling:** When branch creation returns `ConflictFailure` (`409 RESOURCE_CONFLICT`), the UI displays an inline field error ("A variant with this name already exists") without dismissing the creation sheet or losing user input.
4. **Current branch deletion navigation redirect:** When an owner deletes the branch that is currently being viewed, after successful API deletion the app navigates back to `AppRoutes.recipe(owner, slug)` (the default branch) and shows a success snackbar.
5. **Guest and non-owner permission isolation:** When viewing a recipe as a guest or non-owner, delete icon buttons on branches and the "Start a new Variant" footer CTA in `VariantSwitcherSheet` are hidden, and tapping "Start a Variant" from `CommitDetailScreen` prompts authentication via `showRequireAuthSheet`.

---

### Task 1: ARB Localizations for Variants & Branching

**Files:**
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`

**Interfaces:**
- Produces:
  - English and Spanish ARB translation keys for variant switcher, variant creator, delete confirmation, culinary presets, and validation errors.

- [ ] **Step 1: Add new variant and branch localization keys to `app_en.arb` and `app_es.arb`**

Keys to add:
- `recipeVariantsTitle`: "Recipe Variants" / "Variantes de la receta"
- `recipeVariantsSubtitle`: "Switch between the original recipe and experimental tweaks." / "Cambia entre la receta original y variantes experimentales."
- `labelExperimentalVariant`: "Experimental variant" / "Variante experimental"
- `actionStartNewVariant`: "Start a new Variant" / "Crear nueva variante"
- `deleteVariantLabel`: "Delete variant {name}" / "Eliminar variante {name}" (with placeholder `name`)
- `deleteVariantDialogTitle`: "Delete variant?" / "¿Eliminar variante?"
- `deleteVariantDialogMessage`: "Are you sure you want to delete variant \"{name}\"? This action cannot be undone." / "¿Seguro que deseas eliminar la variante \"{name}\"? Esta acción no se puede deshacer."
- `deleteVariantConfirmButton`: "Delete variant" / "Eliminar variante"
- `createVariantTitle`: "Start a new Variant" / "Crear nueva variante"
- `createVariantBranchingFrom`: "Branching from iteration {hash} ({branch})" / "Derivando de la iteración {hash} ({branch})" (with placeholders `hash`, `branch`)
- `createVariantExperimentPrompt`: "What are you experimenting with?" / "¿Con qué estás experimentando?"
- `createVariantExperimentHint`: "e.g. More black pepper" / "ej. Más pimienta negra"
- `createVariantBranchIdLabel`: "Branch ID" / "ID de la rama"
- `createVariantEditId`: "Edit branch ID" / "Editar ID de rama"
- `createVariantSubmitButton`: "Create Variant" / "Crear variante"
- `createVariantSuccessMessage`: "Variant \"{name}\" created" / "Variante \"{name}\" creada"
- `createVariantConflictError`: "A variant with this name already exists" / "Ya existe una variante con este nombre"
- `deleteVariantSuccessMessage`: "Variant \"{name}\" deleted" / "Variante \"{name}\" eliminada"
- `presetSpicier`: "🌶 Spicier" / "🌶 Más picante"
- `presetPlantBased`: "🌱 Plant-based" / "🌱 Basada en plantas"
- `presetQuickWeeknight`: "⚡ Quick weeknight" / "⚡ Rápida entre semana"
- `presetExtraRich`: "🧀 Extra rich" / "🧀 Extra cremosa"
- `presetMilder`: "🧂 Less salt / mild" / "🧂 Menos sal / suave"
- `validationBranchEmpty`: "Branch name cannot be empty" / "El nombre de la rama no puede estar vacío"
- `validationBranchTooLong`: "Branch name must not exceed 50 characters" / "El nombre de la rama no puede superar 50 caracteres"
- `validationBranchReservedHead`: "Branch name cannot be 'HEAD'" / "El nombre de la rama no puede ser 'HEAD'"
- `validationBranchInvalidFormat`: "Invalid branch format. Use lowercase alphanumeric and hyphens." / "Formato de rama inválido. Usa letras minúsculas, números y guiones."

- [ ] **Step 2: Run Flutter localization generator**

Run: `flutter gen-l10n` in `app`
Expected: Localization files generated in `app/lib/core/l10n/gen/` with 0 errors.

- [ ] **Step 3: Commit**

```bash
git add app/lib/core/l10n/arb/app_en.arb app/lib/core/l10n/arb/app_es.arb app/lib/core/l10n/gen/
git commit -m "feat(l10n): add localized strings for recipe variants and branch operations"
```

---

### Task 2: Pure Domain Branch Name Validator and Slug Generator Enhancement

**Files:**
- Create: `app/lib/features/recipes/domain/branch_name_validator.dart`
- Modify: `app/lib/features/recipes/domain/services/slug_generators.dart`
- Create: `app/test/features/recipes/domain/branch_name_validator_test.dart`
- Modify: `app/test/features/recipes/domain/services/slug_generators_test.dart`

**Interfaces:**
- Produces:
  ```dart
  enum BranchValidationError {
    empty,
    tooLong,
    reservedHead,
    invalidFormat,
  }

  abstract final class BranchNameValidator {
    static const int minLength = 1;
    static const int maxLength = 50;

    static BranchValidationError? validate(String rawBranchId);
    static bool isValid(String rawBranchId);
    static String? getErrorMessage(BranchValidationError? error, AppLocalizations l10n);
  }
  ```
  And in `BranchSlugGenerator`:
  ```dart
  static String fromExperimentTitle(String title, {String prefix = 'exp'});
  ```

- [ ] **Step 1: Write failing unit tests for `BranchNameValidator` and `BranchSlugGenerator`**

Create `app/test/features/recipes/domain/branch_name_validator_test.dart`:
- Validates valid branch names: `main`, `exp/more-pepper`, `exp/grana-padano-40`, `v1/test-2`.
- Validates errors:
  - Empty or whitespace → `BranchValidationError.empty`
  - Over 50 characters → `BranchValidationError.tooLong`
  - `head`, `HEAD`, `Head` → `BranchValidationError.reservedHead`
  - `/main`, `exp//pepper`, `exp/Pepper` (uppercase), `exp/more_pepper` (underscore), `exp/pepper/` → `BranchValidationError.invalidFormat`
- Validates `getErrorMessage` returns correct localized strings.
Add tests in `slug_generators_test.dart`:
- `BranchSlugGenerator.fromExperimentTitle` with Spanish/English culinary phrases, accents, emojis, punctuation, prefix option, and truncation `<= 50` chars at hyphen boundaries.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/recipes/domain/branch_name_validator_test.dart`
Expected: FAIL (file or class not found)

- [ ] **Step 3: Implement `BranchNameValidator` and enhance `BranchSlugGenerator`**

Create `app/lib/features/recipes/domain/branch_name_validator.dart` and update `app/lib/features/recipes/domain/services/slug_generators.dart`:
- `BranchNameValidator`: Trims input, checks empty, checks length > 50, checks `toLowerCase() == 'head'`, checks regex `^[a-z0-9]+(-[a-z0-9]+)*(/[a-z0-9]+(-[a-z0-9]+)*)*$`.
- `BranchSlugGenerator.fromExperimentTitle(String title, {String prefix = 'exp'})`: Strip prefix if present, normalize diacritics, lowercase, replace non-alphanumeric with hyphens, trim hyphens, truncate cleanly at hyphen boundary so `"$prefix/$slugPart".length <= 50`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/features/recipes/domain/branch_name_validator_test.dart test/features/recipes/domain/services/slug_generators_test.dart`
Expected: All tests PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/domain/branch_name_validator.dart app/lib/features/recipes/domain/services/slug_generators.dart app/test/features/recipes/domain/branch_name_validator_test.dart app/test/features/recipes/domain/services/slug_generators_test.dart
git commit -m "feat(recipes): implement BranchNameValidator and enhance BranchSlugGenerator"
```

---

### Task 3: BranchesController (List, Create & Delete)

**Files:**
- Create: `app/lib/features/recipes/presentation/branches/branches_controller.dart`
- Create: `app/test/features/recipes/presentation/branches/branches_controller_test.dart`

**Interfaces:**
- Consumes:
  - `BranchesRepository`: `listBranches`, `createBranch`, `deleteBranch`
  - `CreateBranchRequest`: from `gastrogit_api`
  - `BranchView`: from `design_system/domain/models/branch_view.dart`
- Produces:
  ```dart
  @riverpod
  class BranchesController extends _$BranchesController {
    @override
    FutureOr<List<BranchView>> build(String owner, String slug);

    Future<Result<BranchView, AppFailure>> createBranch({
      required String branchName,
      required String sourceCommitId,
    });

    Future<Result<void, AppFailure>> deleteBranch({
      required String branchName,
    });
  }
  ```

- [ ] **Step 1: Write failing unit test for `BranchesController`**

Create `app/test/features/recipes/presentation/branches/branches_controller_test.dart`:
- Test initial build loads branches from repository.
- Test `createBranch` delegates to `BranchesRepository.createBranch` and updates list.
- Test `createBranch` handles `ConflictFailure` returning failure result without breaking state.
- Test `deleteBranch` delegates to `BranchesRepository.deleteBranch` and removes branch from list.
- Test `deleteBranch` prevents deleting the default branch.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/recipes/presentation/branches/branches_controller_test.dart`
Expected: FAIL (file or class not found)

- [ ] **Step 3: Implement `BranchesController` and generate Riverpod code**

Create `app/lib/features/recipes/presentation/branches/branches_controller.dart`:
- Implement `build(owner, slug)`: loads branches via `branchesRepository.listBranches`.
- Implement `createBranch`: guards default branch, calls `branchesRepository.createBranch`, invalidates `recipeDetailControllerProvider(owner, slug)` on success, updates state list.
- Implement `deleteBranch`: guards default branch (throws/returns invalid state if attempted), calls `branchesRepository.deleteBranch`, invalidates `recipeDetailControllerProvider(owner, slug)` on success, updates state list.
- Run `dart run build_runner build --delete-conflicting-outputs`.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/recipes/presentation/branches/branches_controller_test.dart`
Expected: All tests PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/branches/branches_controller.dart app/lib/features/recipes/presentation/branches/branches_controller.g.dart app/test/features/recipes/presentation/branches/branches_controller_test.dart
git commit -m "feat(recipes): implement BranchesController for branch operations"
```

---

### Task 4: Friendly Variant Creator Sheet (`CreateVariantSheet`)

**Files:**
- Create: `app/lib/features/recipes/presentation/branches/create_variant_sheet.dart`
- Create: `app/test/features/recipes/presentation/branches/create_variant_sheet_test.dart`

**Interfaces:**
- Consumes:
  - `BranchesController`: for branch creation
  - `BranchNameValidator`: for custom branch ID validation
  - `BranchSlugGenerator`: for auto-slug derivation
  - `showGgBottomSheet` / `showGgDialog`: for responsive presentation
- Produces:
  ```dart
  Future<BranchView?> showCreateVariantSheet(
    BuildContext context, {
    required String owner,
    required String slug,
    required String sourceCommitId,
    String? sourceBranchName,
  });
  ```

- [ ] **Step 1: Write failing widget test for `CreateVariantSheet`**

Create `app/test/features/recipes/presentation/branches/create_variant_sheet_test.dart`:
- Tests source point display: "Branching from iteration `a3f8a80` (`main`)".
- Tests typing "More Black Pepper" updates live monospace preview to `⎇ exp/more-black-pepper`.
- Tests tapping preset chip *🌶 Spicier* updates input and preview to `exp/spicier`.
- Tests tapping "Edit ID" reveals custom monospace input; invalid ID displays validation error.
- Tests tapping "Create Variant" calls `BranchesController.createBranch` with correct arguments.
- Tests `ConflictFailure` displays inline error: "A variant with this name already exists".
- Tests successful creation closes sheet, displays snackbar, and navigates to `AppRoutes.recipeBranch(owner, slug, branchName)`.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/recipes/presentation/branches/create_variant_sheet_test.dart`
Expected: FAIL (file or class not found)

- [ ] **Step 3: Implement `CreateVariantSheet` and `showCreateVariantSheet`**

Create `app/lib/features/recipes/presentation/branches/create_variant_sheet.dart`:
- Responsive wrapper: uses `showGgBottomSheet` on compact (`WindowSize.compact`), `showGgDialog` on medium/expanded.
- Header: "Start a new Variant", subtitle "Branching from iteration `#shortHash` (`sourceBranchName`)".
- Input 1: `GgTextField` ("What are you experimenting with?", hint: "e.g. More black pepper").
- Preset chips row with 5 presets:
  - *🌶 Spicier* (`exp/spicier`)
  - *🌱 Plant-based* (`exp/plant-based`)
  - *⚡ Quick weeknight* (`exp/quick-weeknight`)
  - *🧀 Extra rich* (`exp/extra-rich`)
  - *🧂 Less salt / mild* (`exp/milder`)
- Monospace preview row: `⎇ <branchSlug>` with `GgIconButton` ("Edit branch ID").
- Custom branch ID input (when toggled): `GgTextField(monospace: true)` with live validation from `BranchNameValidator`.
- Submit button: `GgButton` ("Create Variant"), disabled if invalid format or loading.
- On error: handles `ConflictFailure` inline, other failures with snackbar.
- On success: closes sheet, shows success snackbar, navigates to `AppRoutes.recipeBranch(owner, slug, createdBranch.name)`.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/recipes/presentation/branches/create_variant_sheet_test.dart`
Expected: All tests PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/branches/create_variant_sheet.dart app/test/features/recipes/presentation/branches/create_variant_sheet_test.dart
git commit -m "feat(recipes): implement CreateVariantSheet with culinary presets and live slug preview"
```

---

### Task 5: Variant Switcher Sheet (`VariantSwitcherSheet`)

**Files:**
- Create: `app/lib/features/recipes/presentation/branches/variant_switcher_sheet.dart`
- Create: `app/test/features/recipes/presentation/branches/variant_switcher_sheet_test.dart`

**Interfaces:**
- Consumes:
  - `BranchesController`: to list and delete branches
  - `BranchPill`: from design system
  - `showCreateVariantSheet`: for starting a new variant
  - `showGgBottomSheet` / `showGgDialog`: for responsive presentation
- Produces:
  ```dart
  Future<void> showVariantSwitcher(
    BuildContext context, {
    required String owner,
    required String slug,
    required BranchView activeBranch,
    required bool isOwner,
    required String currentCommitHash,
  });
  ```

- [ ] **Step 1: Write failing widget test for `VariantSwitcherSheet`**

Create `app/test/features/recipes/presentation/branches/variant_switcher_sheet_test.dart`:
- Renders branches list (`main`, `exp/more-pepper`, `exp/grana-padano-40`).
- Displays checkmark on the active branch.
- Displays "Original" subtitle on the default branch; default branch has NO delete button even for owner.
- Displays delete button on non-default branches only when `isOwner == true`.
- Tapping non-active branch navigates to `AppRoutes.recipeBranch` (or `AppRoutes.recipe` if default) and pops sheet.
- Tapping delete button shows destructive confirmation dialog (`showGgDialog(destructive: true)`).
- Confirming deletion invokes `BranchesController.deleteBranch`.
- If deleted branch is the active branch, navigates back to default branch `AppRoutes.recipe(owner, slug)`.
- Owner footer has "Start a new Variant" button which closes sheet and opens `showCreateVariantSheet`.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/recipes/presentation/branches/variant_switcher_sheet_test.dart`
Expected: FAIL (file or class not found)

- [ ] **Step 3: Implement `VariantSwitcherSheet` and `showVariantSwitcher`**

Create `app/lib/features/recipes/presentation/branches/variant_switcher_sheet.dart`:
- Responsive wrapper: `showGgBottomSheet` on compact, `showGgDialog` on medium/expanded.
- Header: "Recipe Variants", subtitle "Switch between the original recipe and experimental tweaks."
- List of branches:
  - `BranchPill(branch: branch, selected: branch.name == activeBranch.name)`
  - Subtitle: "Original recipe" (if default) or "Experimental variant", plus commit hash.
  - Selected indicator (checkmark).
  - Delete button: `GgIconButton(Icons.delete_outline_rounded)` if `isOwner && !branch.isDefault`.
- Delete confirmation dialog: `showGgDialog(destructive: true, title: l10n.deleteVariantDialogTitle, content: ...)`
  - If deleted branch is currently active, navigates to `AppRoutes.recipe(owner, slug)`.
- Footer (if `isOwner`): `GgButton(label: l10n.actionStartNewVariant, icon: Icon(Icons.add_rounded))` calling `showCreateVariantSheet`.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/recipes/presentation/branches/variant_switcher_sheet_test.dart`
Expected: All tests PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/branches/variant_switcher_sheet.dart app/test/features/recipes/presentation/branches/variant_switcher_sheet_test.dart
git commit -m "feat(recipes): implement VariantSwitcherSheet with protected default variant deletion"
```

---

### Task 6: Screen Integration (RecipeDetailScreen & CommitDetailScreen)

**Files:**
- Modify: `app/lib/features/recipes/presentation/recipe_detail_screen.dart`
- Modify: `app/lib/features/recipes/presentation/commit_detail_screen.dart`
- Modify: `app/test/features/recipes/presentation/recipe_detail_screen_test.dart`
- Modify: `app/test/features/recipes/presentation/commit_detail_screen_test.dart`

**Interfaces:**
- Consumes:
  - `showVariantSwitcher`: from `variant_switcher_sheet.dart`
  - `showCreateVariantSheet`: from `create_variant_sheet.dart`
  - `showRequireAuthSheet`: from `auth`

- [ ] **Step 1: Write failing test verifying BranchPill opens switcher in RecipeDetailScreen and Start Variant CTA in CommitDetailScreen**

Add tests to:
- `recipe_detail_screen_test.dart`: Tapping `BranchPill` opens `showVariantSwitcher`.
- `commit_detail_screen_test.dart`: "Start a Variant" button is present; tapping it as owner opens `showCreateVariantSheet`; tapping it as guest invokes `showRequireAuthSheet`.

- [ ] **Step 2: Run tests to verify failure**

Run: `flutter test test/features/recipes/presentation/recipe_detail_screen_test.dart test/features/recipes/presentation/commit_detail_screen_test.dart`
Expected: FAIL

- [ ] **Step 3: Update `RecipeDetailScreen` and `CommitDetailScreen`**

- In `recipe_detail_screen.dart`:
  - Provide `onTap` callback to `BranchPill(branch: state.activeBranch)` invoking `showVariantSwitcher(context, owner: owner, slug: slug, activeBranch: state.activeBranch, isOwner: isOwner, currentCommitHash: state.headCommit.hash)`.
- In `commit_detail_screen.dart`:
  - Add "Start a Variant" button (`GgButton` or `GgIconButton` with `Icons.call_split_rounded`) in the header actions.
  - If authenticated owner: calls `showCreateVariantSheet(context, owner: owner, slug: slug, sourceCommitId: commit.hash)`.
  - If guest or unauthenticated: calls `showRequireAuthSheet(context, returnUri: ...)`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/features/recipes/presentation/recipe_detail_screen_test.dart test/features/recipes/presentation/commit_detail_screen_test.dart`
Expected: All tests PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/recipe_detail_screen.dart app/lib/features/recipes/presentation/commit_detail_screen.dart app/test/features/recipes/presentation/recipe_detail_screen_test.dart app/test/features/recipes/presentation/commit_detail_screen_test.dart
git commit -m "feat(recipes): wire variant switcher to RecipeDetailScreen and variant creator to CommitDetailScreen"
```

---

### Task 7: Widgetbook Use Cases and Golden Tests

**Files:**
- Create: `app/widgetbook/lib/features/recipes/variants_sheets_use_case.dart`
- Create: `app/test/goldens/features/recipes/variants_sheets_golden_test.dart`

**Interfaces:**
- Produces:
  - Widgetbook use case for `VariantSwitcherSheet` and `CreateVariantSheet`.
  - Golden test file verifying light and dark appearance for both sheets.

- [ ] **Step 1: Write Widgetbook use case**

Create `app/widgetbook/lib/features/recipes/variants_sheets_use_case.dart`:
- Provides use cases for `VariantSwitcherSheet` (owner and guest scenarios).
- Provides use cases for `CreateVariantSheet` (with culinary preset chips and live slug preview).
- Run `dart run build_runner build --delete-conflicting-outputs` to update `main.directories.g.dart`.

- [ ] **Step 2: Write Golden test**

Create `app/test/goldens/features/recipes/variants_sheets_golden_test.dart`:
- Uses `gastroGoldenGroup('Variants Sheets', ...)` with Alchemist.
- Scenarios:
  - `VariantSwitcherSheet - Owner`
  - `VariantSwitcherSheet - Guest`
  - `CreateVariantSheet - Default`
  - `CreateVariantSheet - Preset Selected`
- Light and Dark modes.

- [ ] **Step 3: Generate goldens and verify**

Run: `flutter test --tags golden app/test/goldens/features/recipes/variants_sheets_golden_test.dart --update-goldens`
Expected: Goldens generated successfully.

- [ ] **Step 4: Run golden test to verify PASS**

Run: `flutter test --tags golden app/test/goldens/features/recipes/variants_sheets_golden_test.dart`
Expected: All golden scenarios PASS.

- [ ] **Step 5: Commit**

```bash
git add app/widgetbook/lib/features/recipes/variants_sheets_use_case.dart app/widgetbook/lib/main.directories.g.dart app/test/goldens/features/recipes/variants_sheets_golden_test.dart app/test/goldens/features/recipes/goldens/
git commit -m "test(goldens): add widgetbook use case and golden tests for variant switcher and creator sheets"
```

---

### Task 8: Full Verification and Formatting

**Files:**
- All touched files in `app/lib`, `app/test`, `app/widgetbook`

- [ ] **Step 1: Run Flutter l10n**

Run: `cd app; flutter gen-l10n`
Expected: Exit code 0.

- [ ] **Step 2: Run Build Runner**

Run: `cd app; dart run build_runner build --delete-conflicting-outputs`
Expected: Exit code 0.

- [ ] **Step 3: Run Dart Formatter**

Run: `cd app; dart format --output=none --set-exit-if-changed lib test widgetbook`
Expected: Exit code 0 (all files properly formatted).

- [ ] **Step 4: Run Flutter Analyzer**

Run: `cd app; flutter analyze`
Expected: `No issues found!`

- [ ] **Step 5: Run Unit and Widget Tests**

Run: `cd app; flutter test --exclude-tags golden`
Expected: All tests pass.

- [ ] **Step 6: Run Golden Tests**

Run: `cd app; flutter test --tags golden`
Expected: All golden tests pass.
