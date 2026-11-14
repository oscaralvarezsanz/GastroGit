# Bilingual Recipe Variants UX Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make recipe branches immediately understandable as culinary variants across the Flutter frontend while keeping the Git branch name visible as a monospace badge.

**Architecture:** Introduce `BranchLabelFormatter` in `lib/design_system/domain/formatters/` to derive localized culinary variant names from Git branch slugs (`main`, presets, and custom slugs) without backend changes. Upgrade `BranchPill`, `RecipeDetailScreen`, `VariantSwitcherSheet`, `CreateVariantSheet`, `RecipeEditorScreen`, and `RecipeHistoryScreen` to pair the friendly variant title with the monospace Git branch badge (`⎇ <branch>`).

**Tech Stack:** Flutter, Dart, Riverpod, GoRouter, `flutter_localizations` (`arb` / `gen-l10n`), `flutter_test`.

**Spec:** `docs/superpowers/specs/2026-11-13-bilingual-recipe-variants-design.md`

## Global Constraints

- **Architecture Import Rule (`test/architecture/import_rules_test.dart`):** `lib/design_system` must never import `package:gastrogit/core/network/`, `package:gastrogit/core/routing/`, or `package:gastrogit/features/`.
- **Token Color Rule (`test/design_system/tokens/no_color_literals_test.dart`):** No `Color(0x...)` or `Colors.*` (except `Colors.transparent`) outside `lib/design_system/tokens/`.
- **ARB Parity Rule (`test/core/l10n/arb_parity_test.dart`):** Every key added to `app_en.arb` must exist in `app_es.arb` with matching placeholder definitions.
- **Contrast Guideline (`test/design_system/domain/branch_pill_test.dart`):** `BranchPill` in `selected: true` state must pass `textContrastGuideline` across all 6 lane colors.

## Review Focus

1. **Custom branch slugs with only a prefix or symbols (e.g., `exp/` or `---`):** `BranchLabelFormatter.displayName` must fall back to the raw `branchName` instead of returning an empty string or throwing an index error on capitalization.
2. **Non-`main` default branches (e.g., `master` with `isDefault: true`):** `BranchLabelFormatter.displayName` must check `isDefault || branchName == 'main'` so any default branch resolves to `l10n.labelOriginalVariant`.
3. **Interactive vs. static `BranchPill`:** Only `BranchPill` instances with `onTap != null` should display the dropdown chevron (`Icons.keyboard_arrow_down_rounded`), so static pills in commit rows do not look like dropdown menus.
4. **Guest / non-owner viewing `RecipeDetailScreen`:** The new direct `"Start Variant"` / `"Crear variante"` button in the recipe header must only be shown when `isOwner` is true, preserving guest read-only behavior.
5. **Create mode vs. Edit mode in `RecipeEditorScreen`:** The `"Editing variant: ..."` context banner must only render when `!state.isCreateMode`, never on `"New Recipe"`.

---

### Task 1: Localization Keys & `BranchLabelFormatter`

**Files:**
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`
- Create: `app/lib/design_system/domain/formatters/branch_label_formatter.dart`
- Modify: `app/lib/design_system/design_system.dart`
- Create: `app/test/design_system/domain/formatters/branch_label_formatter_test.dart`

**Interfaces:**
- Consumes: `AppLocalizations` from `package:gastrogit/core/l10n/gen/app_localizations.dart`
- Produces:
  - `BranchLabelFormatter.displayName(String branchName, AppLocalizations l10n, {bool isDefault = false}) -> String`
  - New/updated `AppLocalizations` getters:
    - `variantSelectorPrefix(String name)` (`"Variant: {name}"` / `"Variante: {name}"`)
    - `labelBaseRecipeDescription` (`"Main base version of this recipe"` / `"Versión base principal de esta receta"`)
    - `createVariantBranchingExplanation(String variantName, String branch, String hash)`
    - `createVariantGitPreviewLabel` (`"Git branch to create:"` / `"Rama Git que se creará:"`)
    - `recipeEditorEditingVariantBanner(String name)` (`"Editing variant: {name}"` / `"Editando variante: {name}"`)

- [ ] **Step 1: Add localization keys to `app_en.arb` and `app_es.arb` and regenerate l10n**

Add the following keys to `app/lib/core/l10n/arb/app_en.arb` (and update `recipeVariantsSubtitle` to `"Each variant is an independent version of the dish (a Git branch) where you can tweak ingredients or steps without altering the others."`):

```json
  "variantSelectorPrefix": "Variant: {name}",
  "@variantSelectorPrefix": {
    "description": "Prefix label on the active variant selector pill",
    "placeholders": {
      "name": {
        "type": "String"
      }
    }
  },
  "labelBaseRecipeDescription": "Main base version of this recipe",
  "@labelBaseRecipeDescription": {
    "description": "Description for the default branch in the variant switcher"
  },
  "createVariantBranchingExplanation": "Starting from {variantName} ({branch} · #{hash}). You can test changes to ingredients or steps without altering the original recipe.",
  "@createVariantBranchingExplanation": {
    "description": "Human explanation of branching in CreateVariantSheet",
    "placeholders": {
      "variantName": {
        "type": "String"
      },
      "branch": {
        "type": "String"
      },
      "hash": {
        "type": "String"
      }
    }
  },
  "createVariantGitPreviewLabel": "Git branch to create:",
  "@createVariantGitPreviewLabel": {
    "description": "Label before the monospace branch ID preview"
  },
  "recipeEditorEditingVariantBanner": "Editing variant: {name}",
  "@recipeEditorEditingVariantBanner": {
    "description": "Banner text in RecipeEditorScreen showing which variant is being edited",
    "placeholders": {
      "name": {
        "type": "String"
      }
    }
  }
```

Add the matching Spanish entries to `app/lib/core/l10n/arb/app_es.arb` (and update `recipeVariantsSubtitle` to `"Cada variante es una versión independiente del plato (una rama en Git) donde puedes ajustar ingredientes o pasos sin alterar las demás."`):

```json
  "variantSelectorPrefix": "Variante: {name}",
  "@variantSelectorPrefix": {
    "description": "Prefijo en el selector de variante activa",
    "placeholders": {
      "name": {
        "type": "String"
      }
    }
  },
  "labelBaseRecipeDescription": "Versión base principal de esta receta",
  "@labelBaseRecipeDescription": {
    "description": "Descripción para la rama principal en el selector de variantes"
  },
  "createVariantBranchingExplanation": "Partiendo de {variantName} ({branch} · #{hash}). Podrás probar cambios en ingredientes o pasos sin alterar la receta original.",
  "@createVariantBranchingExplanation": {
    "description": "Explicación humana al crear una variante",
    "placeholders": {
      "variantName": {
        "type": "String"
      },
      "branch": {
        "type": "String"
      },
      "hash": {
        "type": "String"
      }
    }
  },
  "createVariantGitPreviewLabel": "Rama Git que se creará:",
  "@createVariantGitPreviewLabel": {
    "description": "Etiqueta previa al ID de rama Git en vista previa"
  },
  "recipeEditorEditingVariantBanner": "Editando variante: {name}",
  "@recipeEditorEditingVariantBanner": {
    "description": "Texto del banner en el editor indicando qué variante se edita",
    "placeholders": {
      "name": {
        "type": "String"
      }
    }
  }
```

Run `flutter gen-l10n` inside `app/`.

- [ ] **Step 2: Write the failing test in `app/test/design_system/domain/formatters/branch_label_formatter_test.dart`**

```dart
import 'package:flutter_Localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations_en.dart';
import 'package:gastrogit/core/l10n/gen/app_localizations_es.dart';
import 'package:gastrogit/design_system/domain/formatters/branch_label_formatter.dart';

void main() {
  group('BranchLabelFormatter', () {
    final l10nEn = AppLocalizationsEn();
    final l10nEs = AppLocalizationsEs();

    test('returns localized Original label for main or isDefault branch', () {
      expect(BranchLabelFormatter.displayName('main', l10nEn), 'Original');
      expect(
        BranchLabelFormatter.displayName('trunk', l10nEs, isDefault: true),
        'Original',
      );
    });

    test('returns localized preset labels for known preset slugs', () {
      expect(
        BranchLabelFormatter.displayName('exp/spicier', l10nEn),
        '🌶 Spicier',
      );
      expect(
        BranchLabelFormatter.displayName('exp/spicier', l10nEs),
        '🌶 Más picante',
      );
      expect(
        BranchLabelFormatter.displayName('exp/plant-based', l10nEs),
        '🌱 Basada en plantas',
      );
    });

    test('humanizes custom branch slugs by stripping technical prefixes', () {
      expect(
        BranchLabelFormatter.displayName('exp/sin-lactosa', l10nEs),
        'Sin lactosa',
      );
      expect(
        BranchLabelFormatter.displayName('feat/more_black-pepper', l10nEn),
        'More black pepper',
      );
    });

    test('falls back to raw branchName when stripped slug is empty', () {
      expect(BranchLabelFormatter.displayName('exp/', l10nEn), 'exp/');
      expect(BranchLabelFormatter.displayName('---', l10nEn), '---');
    });
  });
}
```

- [ ] **Step 3: Run test to verify it fails**

Run: `flutter test test/design_system/domain/formatters/branch_label_formatter_test.dart` (in `app/`)
Expected: FAIL with missing `branch_label_formatter.dart`.

- [ ] **Step 4: Implement `BranchLabelFormatter` in `app/lib/design_system/domain/formatters/branch_label_formatter.dart` and export in `app/lib/design_system/design_system.dart`**

Implement `BranchLabelFormatter.displayName(String branchName, AppLocalizations l10n, {bool isDefault = false})`:
- Return `l10n.labelOriginalVariant` if `isDefault || branchName == 'main'`.
- Match `'exp/spicier'`, `'exp/plant-based'`, `'exp/quick-weeknight'`, `'exp/extra-rich'`, `'exp/milder'` to their `l10n.preset*` strings.
- Strip leading `^(exp|feat|variant|fix|branch)/`, replace `[-_/]+` with spaces, trim, and if non-empty capitalize the first character; otherwise return `branchName`.

- [ ] **Step 5: Run formatter and ARB parity tests**

Run: `flutter test test/design_system/domain/formatters/branch_label_formatter_test.dart test/core/l10n/arb_parity_test.dart` (in `app/`)
Expected: PASS

- [ ] **Step 6: Commit**

```bash
git add app/lib/core/l10n/ app/lib/design_system/domain/formatters/branch_label_formatter.dart app/lib/design_system/design_system.dart app/test/design_system/domain/formatters/branch_label_formatter_test.dart
git commit -m "feat(l10n,design_system): add BranchLabelFormatter and bilingual variant strings"
```

---

### Task 2: Bilingual `BranchPill` & `RecipeDetailScreen` Variant Bar (Block 1)

**Files:**
- Modify: `app/lib/design_system/domain/branch_pill.dart`
- Modify: `app/lib/features/recipes/presentation/recipe_detail_screen.dart:196-263`
- Modify: `app/test/design_system/domain/branch_pill_test.dart`
- Modify: `app/test/features/recipes/presentation/recipe_detail_screen_test.dart`

**Interfaces:**
- Consumes: `BranchLabelFormatter.displayName`, `l10n.variantSelectorPrefix`, `l10n.actionStartVariant`
- Produces:
  - `BranchPill({Key? key, required BranchView branch, bool selected = false, bool showVariantPrefix = false, bool compactGitOnly = false, VoidCallback? onTap})`

- [ ] **Step 1: Write failing widget tests in `app/test/design_system/domain/branch_pill_test.dart` and `app/test/features/recipes/presentation/recipe_detail_screen_test.dart`**

Add to `branch_pill_test.dart`:
```dart
    testWidgets(
      'showVariantPrefix renders human variant label, monospace branch name, and dropdown icon when interactive',
      (tester) async {
        const branch = BranchView(name: 'exp/spicier', laneIndex: 1);

        await tester.pumpGastro(
          BranchPill(
            branch: branch,
            showVariantPrefix: true,
            onTap: () {},
          ),
        );

        expect(find.text('Variant: 🌶 Spicier'), findsOneWidget);
        expect(find.text('exp/spicier'), findsOneWidget);
        expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'static BranchPill without onTap does not render dropdown icon',
      (tester) async {
        const branch = BranchView(name: 'exp/spicier', laneIndex: 1);

        await tester.pumpGastro(const BranchPill(branch: branch));

        expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsNothing);
      },
    );
```

Update `recipe_detail_screen_test.dart`:
- Verify `find.text('Variant: Original')` and `find.text('main')` are rendered inside `BranchPill`, and no duplicate standalone `'Original'` text exists.
- Verify owner sees `find.text('Start Variant')` button on `RecipeDetailScreen` and tapping it opens `CreateVariantSheet`, while guest (`AuthState.guest()`) does not see `find.text('Start Variant')`.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/design_system/domain/branch_pill_test.dart test/features/recipes/presentation/recipe_detail_screen_test.dart` (in `app/`)
Expected: FAIL

- [ ] **Step 3: Implement `showVariantPrefix` and `compactGitOnly` in `BranchPill` and update `RecipeDetailScreen`**

In `app/lib/design_system/domain/branch_pill.dart`:
- Add `this.showVariantPrefix = false` and `this.compactGitOnly = false`.
- When `showVariantPrefix` is `true`, render `Text(l10n.variantSelectorPrefix(BranchLabelFormatter.displayName(branch.name, l10n, isDefault: branch.isDefault)))` before the monospace `branch.name` badge, and omit the inner `l10n.labelDefault` tag so it doesn't clutter the selector.
- When `onTap != null`, append `Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: fgColor)`.

In `app/lib/features/recipes/presentation/recipe_detail_screen.dart`:
- Use `BranchPill(branch: state.activeBranch, showVariantPrefix: true, onTap: ...)`.
- Remove the redundant `if (state.activeBranch.isDefault) Container(... child: Text(l10n.labelOriginalVariant))` block (lines 217-237).
- Add for `isOwner`:
  ```dart
  if (isOwner)
    GgButton(
      label: l10n.actionStartVariant,
      variant: GgButtonVariant.secondary,
      icon: const Icon(Icons.call_split_rounded, size: 16),
      onPressed: () {
        showCreateVariantSheet(
          context,
          owner: owner,
          slug: slug,
          sourceCommitId:
              state.activeBranch.headCommitId ?? state.headCommit.id,
          sourceBranchName: state.activeBranch.name,
        );
      },
    ),
  ```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/design_system/domain/branch_pill_test.dart test/features/recipes/presentation/recipe_detail_screen_test.dart` (in `app/`)
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/design_system/domain/branch_pill.dart app/lib/features/recipes/presentation/recipe_detail_screen.dart app/test/design_system/domain/branch_pill_test.dart app/test/features/recipes/presentation/recipe_detail_screen_test.dart
git commit -m "feat(recipes): display bilingual variant selector and direct create variant CTA on recipe detail"
```

---

### Task 3: Bilingual `VariantSwitcherSheet` & `CreateVariantSheet` (Block 2)

**Files:**
- Modify: `app/lib/features/recipes/presentation/branches/variant_switcher_sheet.dart:180-285`
- Modify: `app/lib/features/recipes/presentation/branches/create_variant_sheet.dart:220-325`
- Modify: `app/test/features/recipes/presentation/branches/variant_switcher_sheet_test.dart`
- Modify: `app/test/features/recipes/presentation/branches/create_variant_sheet_test.dart`

**Interfaces:**
- Consumes: `BranchLabelFormatter.displayName`, `BranchPill(compactGitOnly: true)`, `l10n.labelBaseRecipeDescription`, `l10n.createVariantBranchingExplanation`, `l10n.createVariantGitPreviewLabel`
- Produces: Updated `VariantSwitcherSheet` and `CreateVariantSheet` widget trees.

- [ ] **Step 1: Write failing widget tests in `variant_switcher_sheet_test.dart` and `create_variant_sheet_test.dart`**

In `variant_switcher_sheet_test.dart`:
- Assert that humanized variant titles (`'Original'`, `'More pepper'`, `'Grana padano 40'`) are displayed alongside their Git branch badges (`'main'`, `'exp/more-pepper'`, `'exp/grana-padano-40'`), and `'Main base version of this recipe'` is shown for the default branch.

In `create_variant_sheet_test.dart`:
- Assert that the explanation text contains both the friendly source variant name (`'Original'`) and the branch/commit reference (`'main · #a3f8a80'`), and that `'Git branch to create:'` is rendered in the preview box next to `'exp/more-black-pepper'`.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/features/recipes/presentation/branches/variant_switcher_sheet_test.dart test/features/recipes/presentation/branches/create_variant_sheet_test.dart` (in `app/`)
Expected: FAIL

- [ ] **Step 3: Update `VariantSwitcherSheet` and `CreateVariantSheet`**

In `app/lib/features/recipes/presentation/branches/variant_switcher_sheet.dart`:
- In each branch row, display a `Column` inside `Expanded`:
  - First row: `Wrap` containing the friendly name `Text(BranchLabelFormatter.displayName(branch.name, l10n, isDefault: branch.isDefault), style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w600))` and `BranchPill(branch: branch, compactGitOnly: true, selected: branch.name == activeBranch.name)`.
  - Second row: `Text(branch.isDefault ? l10n.labelBaseRecipeDescription : l10n.labelExperimentalVariant, style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant))`.

In `app/lib/features/recipes/presentation/branches/create_variant_sheet.dart`:
- Compute `final sourceFriendlyName = BranchLabelFormatter.displayName(sourceBranch, l10n, isDefault: sourceBranch == 'main');`
- Replace `l10n.createVariantBranchingFrom(shortHash, sourceBranch)` with `l10n.createVariantBranchingExplanation(sourceFriendlyName, sourceBranch, shortHash)`.
- In the monospace preview row, display `Text(l10n.createVariantGitPreviewLabel, style: context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant))` before the branch icon and `Text(_effectiveBranchId)`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/features/recipes/presentation/branches/variant_switcher_sheet_test.dart test/features/recipes/presentation/branches/create_variant_sheet_test.dart` (in `app/`)
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/branches/variant_switcher_sheet.dart app/lib/features/recipes/presentation/branches/create_variant_sheet.dart app/test/features/recipes/presentation/branches/variant_switcher_sheet_test.dart app/test/features/recipes/presentation/branches/create_variant_sheet_test.dart
git commit -m "feat(recipes): clarify culinary variants and git branch preview in switcher and create sheets"
```

---

### Task 4: Variant Context Banner in `RecipeEditorScreen` & Bilingual Filter in `RecipeHistoryScreen` (Block 3)

**Files:**
- Modify: `app/lib/features/recipes/presentation/editor/recipe_editor_screen.dart:213-245`
- Modify: `app/lib/features/recipes/presentation/history/recipe_history_screen.dart:178-196`
- Modify: `app/test/features/recipes/presentation/editor/recipe_editor_screen_test.dart`
- Modify: `app/test/features/recipes/presentation/history/recipe_history_screen_test.dart`

**Interfaces:**
- Consumes: `BranchLabelFormatter.displayName`, `BranchPill`, `l10n.recipeEditorEditingVariantBanner`
- Produces: Variant context banner in `RecipeEditorScreen` (edit mode only) and bilingual branch filter pill in `RecipeHistoryScreen`.

- [ ] **Step 1: Write failing widget tests in `recipe_editor_screen_test.dart` and `recipe_history_screen_test.dart`**

In `app/test/features/recipes/presentation/editor/recipe_editor_screen_test.dart`:
- Add a test verifying that in edit mode (`isCreate: false`, `branch: 'exp/spicier'`), `find.text('Editing variant: 🌶 Spicier')` and `find.text('exp/spicier')` are displayed, whereas in create mode (`isCreate: true`), no `'Editing variant:'` banner is shown.

In `app/test/features/recipes/presentation/history/recipe_history_screen_test.dart`:
- Verify that when filtered by a branch (e.g. `'main'`), the filter bar `BranchPill` displays `'Variant: Original'` alongside `'main'`.

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/features/recipes/presentation/editor/recipe_editor_screen_test.dart test/features/recipes/presentation/history/recipe_history_screen_test.dart` (in `app/`)
Expected: FAIL

- [ ] **Step 3: Implement the variant banner in `RecipeEditorScreen` and update `RecipeHistoryScreen`**

In `app/lib/features/recipes/presentation/editor/recipe_editor_screen.dart` inside `_buildFormContent`:
- When `!state.isCreateMode`:
  ```dart
  if (!state.isCreateMode) ...[
    Container(
      key: const Key('recipe_editor_variant_banner'),
      padding: const EdgeInsets.symmetric(
        horizontal: GastroSpacing.mdValue,
        vertical: GastroSpacing.smValue,
      ),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(context.tokens.radius.sm),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Wrap(
        spacing: GastroSpacing.smValue,
        runSpacing: GastroSpacing.xsValue,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Text(
            l10n.recipeEditorEditingVariantBanner(
              BranchLabelFormatter.displayName(
                state.targetBranch,
                l10n,
                isDefault: state.targetBranch == 'main',
              ),
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          BranchPill(
            branch: BranchView(
              name: state.targetBranch,
              isDefault: state.targetBranch == 'main',
            ),
            compactGitOnly: true,
          ),
        ],
      ),
    ),
    const SizedBox(height: GastroSpacing.lgValue),
  ],
  ```

In `app/lib/features/recipes/presentation/history/recipe_history_screen.dart`:
- On the filter bar `BranchPill` (line 180), set `showVariantPrefix: true`.

- [ ] **Step 4: Run tests and architecture/token checks**

Run: `flutter test test/features/recipes/presentation/editor/recipe_editor_screen_test.dart test/features/recipes/presentation/history/recipe_history_screen_test.dart test/architecture/import_rules_test.dart test/design_system/tokens/no_color_literals_test.dart` (in `app/`)
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/editor/recipe_editor_screen.dart app/lib/features/recipes/presentation/history/recipe_history_screen.dart app/test/features/recipes/presentation/editor/recipe_editor_screen_test.dart app/test/features/recipes/presentation/history/recipe_history_screen_test.dart
git commit -m "feat(recipes): show active variant context in editor and history filter bar"
```
