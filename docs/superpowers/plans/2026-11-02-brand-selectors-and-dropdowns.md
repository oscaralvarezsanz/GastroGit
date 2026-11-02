# Brand Selectors & Dropdowns Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace raw Flutter dropdowns with brand-styled `GgSegmentedControl` (for 2–4 options) and `GgSelect` (floating popover with search & mobile bottom-sheet fallback for larger lists).

**Architecture:** Introduce `GgSegmentedControl` and `GgSelect` into `app/lib/design_system/components/inputs/`, export them via `design_system.dart`, and refactor `RecipeEditorScreen` (visibility, difficulty) and `IngredientEditorRow` (ingredient unit selector) to consume them. Both components adhere strictly to GastroGit design tokens (`GastroColors`, `GastroRadius`, `GastroSpacing`, `GastroElevation`).

**Tech Stack:** Flutter 3, Dart 3, Flutter Test, Riverpod.

**Spec:** `docs/superpowers/specs/2026-11-02-brand-selectors-and-dropdowns-design.md`

## Global Constraints

- No raw Flutter dropdown menus that overlay and block the trigger input.
- No hardcoded colors (`Colors.white`, `Colors.grey`) or raw pixel paddings; use `context.tokens` and `context.colors`.
- Support both Light and Dark themes seamlessly.
- `selectedValue` in `GgSelect` must safely render unlisted/legacy values as fallback strings rather than throwing assertion errors.

## Review Focus

1. Viewport boundary collision: When `GgSelect` is placed near the bottom or right edge of a screen, it must clamp to the viewport horizontally and flip above when bottom space is < 220dp.
2. Search empty-state: When filtering in `GgSelect` yields 0 matches, a localized empty-state label is displayed without crashing.
3. Rapid selection toggles: Clicking rapidly between segments in `GgSegmentedControl` updates state cleanly without layout jitter.
4. Mobile keyboard insets: In mobile adaptive mode with `showGgBottomSheet`, opening the keyboard when focusing the search input must not obscure items or trigger overflow.
5. Form reset & null values: When `selectedValue` is `null`, `GgSelect` displays `hint` in muted color and triggers `onChanged` upon first selection.

---

### Task 1: Create `GgSegmentedControl<T>` Component & Tests

**Files:**
- Create: `app/lib/design_system/components/inputs/gg_segmented_control.dart`
- Create: `app/test/design_system/components/inputs/gg_segmented_control_test.dart`
- Modify: `app/lib/design_system/design_system.dart`

**Interfaces:**
- Produces:
  ```dart
  class GgSegmentedOption<T> {
    const GgSegmentedOption({
      required this.value,
      required this.label,
      this.icon,
      this.semanticLabel,
    });
    final T value;
    final String label;
    final Widget? icon;
    final String? semanticLabel;
  }

  class GgSegmentedControl<T> extends StatelessWidget {
    const GgSegmentedControl({
      required this.options,
      required this.selectedValue,
      required this.onChanged,
      this.label,
      this.enabled = true,
      super.key,
    });
    final String? label;
    final List<GgSegmentedOption<T>> options;
    final T selectedValue;
    final ValueChanged<T>? onChanged;
    final bool enabled;
  }
  ```

- [ ] **Step 1: Write the failing tests for `GgSegmentedControl`**

Create `app/test/design_system/components/inputs/gg_segmented_control_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/inputs/gg_segmented_control.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';

void main() {
  testWidgets('renders options and static label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: GgSegmentedControl<String>(
            label: 'Difficulty',
            selectedValue: 'easy',
            options: const [
              GgSegmentedOption(value: 'easy', label: 'Easy'),
              GgSegmentedOption(value: 'hard', label: 'Hard'),
            ],
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Difficulty'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
  });

  testWidgets('tapping option calls onChanged with new value', (tester) async {
    String? selected = 'easy';
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => GgSegmentedControl<String>(
              selectedValue: selected!,
              options: const [
                GgSegmentedOption(value: 'easy', label: 'Easy'),
                GgSegmentedOption(value: 'hard', label: 'Hard'),
              ],
              onChanged: (val) => setState(() => selected = val),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Hard'));
    await tester.pumpAndSettle();
    expect(selected, 'hard');
  });

  testWidgets('disabled control does not trigger onChanged', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: GgSegmentedControl<String>(
            enabled: false,
            selectedValue: 'easy',
            options: const [
              GgSegmentedOption(value: 'easy', label: 'Easy'),
              GgSegmentedOption(value: 'hard', label: 'Hard'),
            ],
            onChanged: (_) => tapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Hard'));
    await tester.pumpAndSettle();
    expect(tapped, isFalse);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app && flutter test test/design_system/components/inputs/gg_segmented_control_test.dart`  
Expected: FAIL (target file does not exist).

- [ ] **Step 3: Implement `GgSegmentedControl` and export it**

In `app/lib/design_system/components/inputs/gg_segmented_control.dart`:
- Implement `GgSegmentedOption<T>` and `GgSegmentedControl<T>`.
- Use `context.tokens.radius.sm`, `context.colors.surfaceVariant.withValues(alpha: 0.5)` for container track, and `context.colors.surface` for active segment with `GastroElevation.lightLevel1` / `darkLevel1`.
- Add export to `app/lib/design_system/design_system.dart`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app && flutter test test/design_system/components/inputs/gg_segmented_control_test.dart`  
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/design_system/components/inputs/gg_segmented_control.dart app/lib/design_system/design_system.dart app/test/design_system/components/inputs/gg_segmented_control_test.dart
git commit -m "feat(design-system): add GgSegmentedControl component and tests"
```

---

### Task 2: Create `GgSelect<T>` Component & Tests

**Files:**
- Create: `app/lib/design_system/components/inputs/gg_select.dart`
- Create: `app/test/design_system/components/inputs/gg_select_test.dart`
- Modify: `app/lib/design_system/design_system.dart`

**Interfaces:**
- Produces:
  ```dart
  class GgSelectItem<T> {
    const GgSelectItem({
      required this.value,
      required this.label,
      this.category,
      this.subtitle,
      this.leading,
    });
    final T value;
    final String label;
    final String? category;
    final String? subtitle;
    final Widget? leading;
  }

  class GgSelect<T> extends StatefulWidget {
    const GgSelect({
      required this.items,
      this.selectedValue,
      this.onChanged,
      this.label,
      this.hint,
      this.searchable = false,
      this.enabled = true,
      this.errorText,
      super.key,
    });
    final List<GgSelectItem<T>> items;
    final T? selectedValue;
    final ValueChanged<T>? onChanged;
    final String? label;
    final String? hint;
    final bool searchable;
    final bool enabled;
    final String? errorText;
  }
  ```

- [ ] **Step 1: Write the failing tests for `GgSelect`**

Create `app/test/design_system/components/inputs/gg_select_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/inputs/gg_select.dart';
import 'package:gastrogit/design_system/theme/gastro_theme.dart';

void main() {
  final testItems = [
    const GgSelectItem(value: 'g', label: 'Grams (g)', category: 'Mass'),
    const GgSelectItem(value: 'kg', label: 'Kilograms (kg)', category: 'Mass'),
    const GgSelectItem(value: 'ml', label: 'Milliliters (ml)', category: 'Volume'),
  ];

  testWidgets('renders trigger with selected value and static label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: GgSelect<String>(
            label: 'Unit',
            selectedValue: 'g',
            items: testItems,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Unit'), findsOneWidget);
    expect(find.text('Grams (g)'), findsOneWidget);
  });

  testWidgets('renders hint when selectedValue is null', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: GgSelect<String>(
            hint: 'Choose a unit',
            selectedValue: null,
            items: testItems,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Choose a unit'), findsOneWidget);
  });

  testWidgets('tapping trigger opens popover menu and selecting item updates value', (tester) async {
    String? selected = 'g';
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => GgSelect<String>(
              selectedValue: selected,
              items: testItems,
              onChanged: (val) => setState(() => selected = val),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(GgSelect<String>));
    await tester.pumpAndSettle();

    expect(find.text('Kilograms (kg)'), findsOneWidget);
    await tester.tap(find.text('Kilograms (kg)'));
    await tester.pumpAndSettle();

    expect(selected, 'kg');
  });

  testWidgets('search filters items by label and category', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: GastroTheme.light(),
        home: Scaffold(
          body: GgSelect<String>(
            searchable: true,
            selectedValue: 'g',
            items: testItems,
            onChanged: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.byType(GgSelect<String>));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Milli');
    await tester.pumpAndSettle();

    expect(find.text('Milliliters (ml)'), findsOneWidget);
    expect(find.text('Kilograms (kg)'), findsNothing);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app && flutter test test/design_system/components/inputs/gg_select_test.dart`  
Expected: FAIL (file does not exist).

- [ ] **Step 3: Implement `GgSelect` with floating anchor & mobile adaptive sheet**

In `app/lib/design_system/components/inputs/gg_select.dart`:
- Implement trigger with label, border, focus, animated chevron.
- Implement floating popover using `OverlayPortal` or `CompositedTransformFollower` with `minWidth: 240.0`, `maxWidth: 360.0`, collision flipping above when below space < 220dp.
- Implement adaptive mobile switch when `GastroBreakpoints.isCompact(context)` to `showGgBottomSheet`.
- Implement category grouping headers and search substring filtering over `label`, `subtitle`, and `category`.
- Add export to `app/lib/design_system/design_system.dart`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app && flutter test test/design_system/components/inputs/gg_select_test.dart`  
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/design_system/components/inputs/gg_select.dart app/lib/design_system/design_system.dart app/test/design_system/components/inputs/gg_select_test.dart
git commit -m "feat(design-system): add GgSelect component with popover and search"
```

---

### Task 3: Refactor `RecipeEditorScreen` (Visibility & Difficulty)

**Files:**
- Modify: `app/lib/features/recipes/presentation/editor/recipe_editor_screen.dart:258-281,351-373`
- Test: `app/test/features/recipes/presentation/editor/recipe_editor_screen_test.dart`

**Interfaces:**
- Consumes: `GgSegmentedControl<T>` and `GgSegmentedOption<T>` from `design_system.dart`.

- [ ] **Step 1: Check existing recipe editor screen tests**

Run: `cd app && flutter test test/features/recipes/presentation/editor/recipe_editor_screen_test.dart`  
Confirm existing baseline passes or note current coverage.

- [ ] **Step 2: Update `recipe_editor_screen.dart`**

Replace `DropdownButtonFormField<bool>` for Visibility with:
```dart
GgSegmentedControl<bool>(
  label: l10n.recipeEditorVisibilityLabel,
  selectedValue: state.isPublic,
  options: [
    GgSegmentedOption(
      value: true,
      label: l10n.recipeEditorVisibilityPublic,
      icon: const Icon(Icons.public_rounded, size: 16),
    ),
    GgSegmentedOption(
      value: false,
      label: l10n.recipeEditorVisibilityPrivate,
      icon: const Icon(Icons.lock_outline_rounded, size: 16),
    ),
  ],
  onChanged: controller.updateVisibility,
),
```

Replace `DropdownButtonFormField<String>` for Difficulty with:
```dart
GgSegmentedControl<String>(
  label: l10n.recipeEditorDifficultyLabel,
  selectedValue: state.draftSnapshot.metadata.difficulty,
  options: const [
    GgSegmentedOption(value: 'easy', label: 'Easy'),
    GgSegmentedOption(value: 'medium', label: 'Medium'),
    GgSegmentedOption(value: 'hard', label: 'Hard'),
  ],
  onChanged: (val) {
    controller.updateMetadata(
      state.draftSnapshot.metadata.copyWith(difficulty: val),
    );
  },
),
```

- [ ] **Step 3: Run editor tests to verify pass**

Run: `cd app && flutter test test/features/recipes/presentation/editor/recipe_editor_screen_test.dart`  
Expected: PASS.

- [ ] **Step 4: Commit**

```bash
git add app/lib/features/recipes/presentation/editor/recipe_editor_screen.dart app/test/features/recipes/presentation/editor/recipe_editor_screen_test.dart
git commit -m "refactor(recipes): use GgSegmentedControl for visibility and difficulty"
```

---

### Task 4: Refactor `IngredientEditorRow` Unit Selector

**Files:**
- Modify: `app/lib/features/recipes/presentation/editor/widgets/ingredient_editor_row.dart:230-260`
- Test: `app/test/features/recipes/presentation/editor/widgets/ingredient_editor_row_test.dart`

**Interfaces:**
- Consumes: `GgSelect<T>` and `GgSelectItem<T>` from `design_system.dart`.

- [ ] **Step 1: Check existing ingredient row tests**

Run: `cd app && flutter test test/features/recipes/presentation/editor/widgets/ingredient_editor_row_test.dart`

- [ ] **Step 2: Update `ingredient_editor_row.dart`**

Replace `Container` with `DropdownButton` with `GgSelect<String>`:
- Build `List<GgSelectItem<String>>` from `kGroupedUnits.entries`.
- Set `searchable: true`.
- Pass `selectedValue: widget.ingredient.quantity.unitCode`.
- Pass `onChanged: _onUnitChanged`.

- [ ] **Step 3: Run ingredient editor row tests to verify pass**

Run: `cd app && flutter test test/features/recipes/presentation/editor/widgets/ingredient_editor_row_test.dart`  
Expected: PASS.

- [ ] **Step 4: Commit**

```bash
git add app/lib/features/recipes/presentation/editor/widgets/ingredient_editor_row.dart app/test/features/recipes/presentation/editor/widgets/ingredient_editor_row_test.dart
git commit -m "refactor(recipes): use GgSelect with search for ingredient unit selector"
```

---

### Task 5: Static Analysis, Formatting & Complete Verification

**Files:**
- Verify all modified files across `app/lib` and `app/test`.

- [ ] **Step 1: Run format check**

Run: `cd app && dart format --output=none --set-exit-if-changed lib test`  
Expected: Clean formatting.

- [ ] **Step 2: Run Flutter analyze**

Run: `cd app && flutter analyze`  
Expected: `No issues found!`.

- [ ] **Step 3: Run all design system and editor unit tests**

Run: `cd app && flutter test test/design_system/ test/features/recipes/presentation/editor/`  
Expected: All tests PASS.

- [ ] **Step 4: Commit clean exit state**

```bash
git add .
git commit -m "chore(design-system): verify format and static analysis for brand selectors"
```
