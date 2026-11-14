# Design Spec: Bilingual Recipe Variants UX (Human Variant Name + Git Branch Badge)

**Date:** 2026-11-13  
**Status:** Approved & Validated  
**Topic:** Make recipe branches intuitive as culinary variants for average users while preserving Git branch names in the UI  

---

## 1. Intent & Context

In GastroGit, recipe branches represent culinary variants (e.g., a spicier version, a plant-based adaptation, or a lactose-free experiment). Currently, the frontend exposes raw Git branch slugs (`main`, `exp/spicier`, `exp/more-pepper`) as the primary label in `BranchPill`, `RecipeDetailScreen`, and `VariantSwitcherSheet`.

This creates four usability friction points for non-technical home cooks:
1. **Unrecognizable Selector:** On `RecipeDetailScreen`, `BranchPill` renders `⎇ main [default]` next to a separate `Original` chip without a dropdown indicator (`▾`) or "Variant:" label, giving no visual cue that tapping it switches between recipe variants.
2. **Raw Technical Slugs Only:** Even though `CreateVariantSheet` asks *"What are you experimenting with?"* (or offers presets like *"🌶 Spicier"*), the rest of the UI only displays the raw Git slug (`exp/spicier`).
3. **Hidden Variant Creation:** Creating a new variant from `RecipeDetailScreen` is hidden inside the `VariantSwitcherSheet` modal; users must first guess that the `main` pill is clickable.
4. **Missing Variant Context in Editor:** When editing a recipe in `RecipeEditorScreen`, the screen only says *"Edit Recipe"* without showing which variant/branch is being modified.

At the same time, GastroGit's identity relies on keeping the essence of Git visible — specifically showing the actual Git branch name (`main`, `exp/spicier`) alongside the culinary concept.

---

## 2. Goals, Non-Goals & Anti-Goals

### Goals
- **Frontend-Only Human Label Derivation (`BranchLabelFormatter`):** Derive a localized, human-friendly variant title from any branch name without backend schema changes:
  - Default branch (`isDefault == true` or `name == 'main'`) → localized *"Original recipe"* / *"Receta original"*.
  - Culinary presets (`exp/spicier`, `exp/plant-based`, `exp/quick-weeknight`, `exp/extra-rich`, `exp/milder`) → localized preset label (*"🌶 Spicier"* / *"🌶 Más picante"*, etc.).
  - Custom branch slugs (`exp/sin-lactosa`, `feat/horno-lena`) → strip common technical prefixes (`exp/`, `feat/`, `variant/`, `fix/`, `branch/`), replace hyphens/underscores/slashes with spaces, and capitalize the first letter (*"Sin lactosa"*).
- **Bilingual `BranchPill` & Recipe Detail Header (`Block 1`):**
  - Upgrade `BranchPill` to support a bilingual selector mode (`showVariantPrefix: true`) that renders `"Variant: <Friendly Name>"` + the monospace Git badge (`⎇ <branch.name>`) + a trailing dropdown chevron (`▾`) when interactive (`onTap != null`).
  - Support a compact Git-only badge mode (`compactGitOnly: true`) for inline badges where the human title is rendered separately (e.g., inside `VariantSwitcherSheet` rows and the `RecipeEditorScreen` banner).
  - Remove the redundant standalone `Original` chip on `RecipeDetailScreen` and add a direct `"Start Variant"` / `"Crear variante"` secondary button in the header for the recipe owner.
- **Clarity in `VariantSwitcherSheet` & `CreateVariantSheet` (`Block 2`):**
  - Update `VariantSwitcherSheet` subtitle to explain in plain words what a variant is, and structure each row with the friendly title prominent, the monospace `BranchPill(compactGitOnly: true)` beside it, and a descriptive subtitle (*"Main base version of this recipe"* vs *"Experimental variant"*).
  - Update `CreateVariantSheet` to explain that branching creates an independent copy from the source variant (`<Friendly Name> (⎇ <branch> · #<shortHash>)`) without altering the original recipe, and label the monospace preview box clearly (*"Git branch to create:"* / *"Rama Git que se creará:"*).
- **Variant Context in `RecipeEditorScreen` & `RecipeHistoryScreen` (`Block 3`):**
  - Display a top banner in `RecipeEditorScreen` (when editing an existing recipe) showing *"Editing variant: <Friendly Name>"* alongside its `BranchPill(compactGitOnly: true)`.
  - Use the bilingual selector mode (`showVariantPrefix: true`) in `RecipeHistoryScreen`'s filter bar when filtering by a specific branch.

### Non-Goals
- Modifying backend database tables, OpenAPI contracts (`api/openapi.yaml`), or Spring Boot endpoints.
- Changing branch slug validation rules in `BranchNameValidator`.

### Anti-Goals
- Never hide the Git branch name completely; every variant view must retain its monospace `⎇ <branch.name>` badge.
- Never introduce hardcoded colors (`Color(0x...)` or `Colors.*`) outside `lib/design_system/tokens/` or violate architecture import rules (`lib/design_system` must never import `lib/features/*`).

---

## 3. Component & Data Flow Design

### 3.1. `BranchLabelFormatter`
Located at `app/lib/design_system/domain/formatters/branch_label_formatter.dart` (in `design_system` so both `BranchPill` and `features/recipes` can import it).

```dart
abstract final class BranchLabelFormatter {
  static String displayName(
    String branchName,
    AppLocalizations l10n, {
    bool isDefault = false,
  });
}
```

### 3.2. `BranchPill` Modes
Located at `app/lib/design_system/domain/branch_pill.dart`:
- `compactGitOnly: true`: Renders `[ ⎇ branch.name ]` in monospace with lane border and colors (used in timeline commit rows, switcher row badges, and editor banner).
- Default (`compactGitOnly: false`): Renders the friendly variant name (`BranchLabelFormatter.displayName(...)`, prefixed with `l10n.variantSelectorPrefix(...)` when `showVariantPrefix: true`), followed by an embedded monospace Git badge (`⎇ branch.name`), and a dropdown chevron icon (`Icons.keyboard_arrow_down_rounded`) when `onTap != null`.
