# Design Spec: Brand Selectors & Dropdowns (GgSegmentedControl & GgSelect)

**Date:** 2026-11-02  
**Status:** Approved & Validated  
**Topic:** Replace raw Flutter Dropdowns with Brand-styled Selectors & Popover Menus  

---

## 1. Intent & Context

In GastroGit, several forms (such as `recipe_editor_screen.dart` and `ingredient_editor_row.dart`) currently use standard Flutter widgets (`DropdownButtonFormField` and `DropdownButton`). 

These standard controls introduce several severe UX and visual defects:
1. **Disruptive Overlay:** Default Flutter dropdowns spawn a menu directly on top of the triggering field, completely obscuring the original button and adjacent context.
2. **Generic Material Styling:** The default menus use Material 2/3 gray borders, sharp rectangular popups, and fixed 48dp heights that clash with GastroGit's warm culinary design system (Paper, Plate, Tomato, Basil, Crust tokens defined in ADR-017).
3. **Suboptimal Interaction for Short Choices:** For binary or ternary choices (such as *Public / Private* visibility or *Easy / Medium / Hard* difficulty), forcing the user to tap to open a modal menu, pick an item, and dismiss the popup introduces unnecessary friction.

---

## 2. Goals & Non-Goals

### Goals
- **GgSegmentedControl<T>:** Build a brand-styled segmented pill selector in `app/lib/design_system/components/inputs/gg_segmented_control.dart` for sets of 2 to 4 options (e.g. Visibility, Difficulty).
  - Provides instant 1-tap selection without opening any popups.
  - Styled with token radius (`radius.sm` / `radius.md`), `surfaceVariant` track background, `surface` active pill with subtle elevation, and Tomato typography/accent.
  - Full keyboard, focus, and accessibility semantics support.
- **GgSelect<T>:** Build a brand-styled dropdown selector in `app/lib/design_system/components/inputs/gg_select.dart` for larger or dynamic lists (e.g. ingredient units, categories).
  - Renders a trigger matching `GgTextField` (static top label, 6dp radius, `outlineVariant` border, focus/hover states, chevron icon smoothly rotating 180°).
  - Anchors the popup menu **below** (or above if cramped) the trigger without obscuring the field.
  - Supports search filtering for long lists (such as the 20+ ingredient units).
  - Adaptive behavior: Floating popover on desktop/tablet, and seamless `GgBottomSheet` modal on narrow mobile viewports.
- **Form Refactoring:**
  - Replace Visibility and Difficulty dropdowns in `recipe_editor_screen.dart` with `GgSegmentedControl`.
  - Replace the Unit selector in `ingredient_editor_row.dart` with `GgSelect`.
- **Quality & Coverage:**
  - Full export in `app/lib/design_system/design_system.dart`.
  - Unit/widget tests covering selection, keyboard accessibility, disabled state, and responsive/adaptive modes.

### Non-Goals
- Altering recipe domain models, serialization, or backend API contracts.
- Rewriting unrelated text fields or complex graph screens.

### Anti-Goals
- Never render popup menus that overlay and block the trigger input.
- Never use hardcoded colors (`Colors.white`, `Colors.grey`) or raw pixel offsets; always use `context.tokens` and `context.colors`.

---

## 3. Detailed Component Architecture

### 3.1. `GgSegmentedControl<T>`
Located at `app/lib/design_system/components/inputs/gg_segmented_control.dart`.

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
  // ...
}
```

- **Visual structure:**
  - Optional static label above (`context.text.labelLarge`).
  - Container track with background `cs.surfaceVariant.withValues(alpha: 0.5)` or `#F4ECE1`, border radius `radius.sm`.
  - Each item animated with `AnimatedContainer` or `GastroMotion.fastDuration`:
    - Active: `cs.surface` plate background, `cs.primary` text (Tomato), subtle shadow `GastroElevation.lightLevel1`.
    - Inactive: transparent background, `cs.onSurfaceVariant` text.

### 3.2. `GgSelect<T>`
Located at `app/lib/design_system/components/inputs/gg_select.dart`.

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

---

## 4. Builder Decisions (Architectural Calls Settled in Review)

1. **Floating Popover Sizing, Alignment & Collision Handling:**
   - *Call:* Sized to `max(triggerWidth, 240.0)` with a max-width of `360.0`. When the trigger is narrow (such as inside `IngredientEditorRow` which is ~100–140dp), the popover expands naturally to 240dp without overflowing screen boundaries: it aligns to `bottomLeft` by default, but clamps horizontally so its right edge does not clip off-screen.
   - *Collision:* Computes available vertical space using `RenderBox.localToGlobal`. If space below is less than 220dp and space above is larger, it flips to open cleanly **above** the trigger with a 4dp margin.
2. **Adaptive Mode Switching Condition:**
   - *Call:* Uses `GastroBreakpoints.isCompact(context)` (width < 600dp) OR mobile touch platform (`defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.android` in portrait). When active, delegates to `showGgBottomSheet` with safe area and `isScrollControlled: true` to guarantee proper keyboard insets when typing in the search bar.
3. **Category Grouping & Multi-field Search Filtering:**
   - *Call:* `GgSelect` groups items preserving the first-seen order of `category`. When `searchable: true`, typing filters against `label`, `subtitle`, and `category` name (case-insensitive substring). Category headers remain visible above any matching child items. If no items match, a friendly empty-state label is displayed.
4. **`selectedValue` Nullability & Fallback Handling:**
   - *Call:* `selectedValue` is `T?`. If `null`, it renders `hint` with muted styling. If `selectedValue` is non-null but not present in `items` (e.g. legacy/custom git units), instead of crashing, `GgSelect` renders `selectedValue.toString()` safely so existing recipes remain editable without data corruption.

---

## 5. Integration Plan

1. **`RecipeEditorScreen`:**
   - Replace `DropdownButtonFormField<bool>` for Visibility with `GgSegmentedControl<bool>`:
     - Options: `[GgSegmentedOption(value: true, label: l10n.recipeEditorVisibilityPublic, icon: Icons.public_rounded), GgSegmentedOption(value: false, label: l10n.recipeEditorVisibilityPrivate, icon: Icons.lock_outline_rounded)]`.
   - Replace `DropdownButtonFormField<String>` for Difficulty with `GgSegmentedControl<String>`:
     - Options: `[GgSegmentedOption(value: 'easy', label: 'Easy'), GgSegmentedOption(value: 'medium', label: 'Medium'), GgSegmentedOption(value: 'hard', label: 'Hard')]`.
2. **`IngredientEditorRow`:**
   - Replace `DropdownButtonHideUnderline` and `DropdownButton<String>` with `GgSelect<String>`:
     - Items mapped from `kGroupedUnits`, with category headings (Masa, Volumen, etc.) and `searchable: true`.
     - Compact height (48dp) fitting nicely in the row layout.

---

## 6. Verification & Testing

1. **Unit & Widget Tests:**
   - `test/design_system/components/inputs/gg_segmented_control_test.dart`
     - Verify initial selection rendering.
     - Verify clicking changes selection and fires `onChanged`.
     - Verify disabled state prevents interaction.
   - `test/design_system/components/inputs/gg_select_test.dart`
     - Verify closed trigger renders correct selected item label.
     - Verify clicking trigger opens floating menu below (or bottom sheet on mobile).
     - Verify search filtering narrows list items.
     - Verify item selection updates value, closes overlay, and fires callback.
   - `test/features/recipes/presentation/editor/recipe_editor_screen_test.dart`
     - Verify visibility and difficulty change in editor state.
   - `test/features/recipes/presentation/editor/widgets/ingredient_editor_row_test.dart`
     - Verify unit selection updates ingredient row state.
2. **Static Analysis & Format:**
   - Run `flutter analyze` ensuring 0 warnings/errors.
   - Run `dart format` across modified files.
