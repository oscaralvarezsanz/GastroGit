# Task 04 — Branches / Variants (Variant Switcher, Friendly Variant Creator & Delete)

- **Phase:** Phase 4 — MVP Features in the App
- **Area:** `app/lib/features/recipes/presentation/branches`
- **Decision Record:** [ADR-012](../../decisions/012-branch-model-and-fast-forward-rules.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)
- **Depends On:** [Task 01](01-culinary-domain-services-and-repositories.md), [Task 03](03-recipe-and-commit-view.md)
- **Suggested Branch:** `feat/app-branches-and-variants`

---

## 1. Objective

Implement the complete **Variants (Branches)** user experience across Recipe View, Commit View, and History Graph following the **"Kitchen First, Git Under the Hood"** design ([ADR-019 §1 & §6](../../decisions/019-phase-4-mvp-app-ux.md)):

1. **Variant Switcher Sheet / Dialog (`showVariantSwitcher`):**
   - Lists all variants (branches) of a recipe with their lane-coloured `BranchPill`, *"Original"* badge on the default branch (`main`), head commit short hash, and—for the recipe owner—a delete button on non-default variants and a **"Start a new Variant"** CTA.
   - Selecting a variant navigates to `AppRoutes.recipe(owner, slug)` (when selecting the default branch) or `AppRoutes.recipeBranch(owner, slug, branch.name)`.
2. **Friendly Variant Creator (`showCreateVariantSheet`):**
   - Allows the owner to create a variant from either the current branch head or any historical commit (`sourceCommitId`).
   - **Natural-language first:** The user types what they are experimenting with (e.g. *"More Black Pepper & Crispy Guanciale"*) or taps a one-tap **Culinary Preset Chip** (*🌶 Spicier*, *🌱 Plant-based*, *⚡ Quick weeknight*, *🧀 Extra rich*, *🧂 Gluten-free*).
   - Automatically generates and previews the valid Git branch reference (`exp/more-black-pepper-crispy-guanciale` via `BranchSlugGenerator`), with an optional *"Edit branch ID"* toggle for power users who want to type a custom `BranchName` (validated against ADR-012 rules: `1..50` chars, `^[a-z0-9]+(-[a-z0-9]+)*(/[a-z0-9]+(-[a-z0-9]+)*)*$`, not `"head"`).
3. **Protected Default Variant Deletion:**
   - Deleting a non-default variant opens a confirmation dialog (`showGgDialog(destructive: true)`) and calls `DELETE /api/v1/recipes/{owner}/{slug}/branches?name={branchName}`. If the deleted variant was the currently viewed branch, navigates back to the default branch (`main`).

---

## 2. Constraints

1. **Zero Git Jargon Required:**
   - A cook can create a branch by clicking *"🌶 Spicier"* and tapping *"Create Variant"* without ever knowing what a Git ref or regex is, while a developer sees `⎇ exp/spicier` and can customize it freely.
2. **Default Branch Protection (ADR-012):**
   - The default branch (`branch.isDefault == true`) never shows a delete action in the UI.
3. **Guest Handling (ADR-018 §6):**
   - Guests can freely switch between public recipe variants to browse them; only the recipe owner sees the *Start a Variant* and *Delete Variant* controls (or guests tapping an experiment CTA are prompted via `showRequireAuthSheet`).

---

## 3. Files to Create / Modify

```text
app/lib/features/recipes/
├── domain/
│   └── branch_name_validator.dart                   # pure validator matching ADR-012 rules + auto-slug preview
└── presentation/branches/
    ├── branches_controller.dart                     # @riverpod controller for list, create, delete branch
    ├── variant_switcher_sheet.dart                  # showVariantSwitcher(context, {owner, slug, activeBranch, ...})
    └── create_variant_sheet.dart                    # showCreateVariantSheet(context, {owner, slug, sourceCommitId, ...})

app/widgetbook/lib/features/recipes/
└── variants_sheets_use_case.dart
app/test/features/recipes/
├── domain/branch_name_validator_test.dart
└── presentation/branches/
    ├── variant_switcher_sheet_test.dart
    └── create_variant_sheet_test.dart
app/test/goldens/features/recipes/
└── variants_sheets_golden_test.dart
```

---

## 4. Detailed Specifications

### 4.1 `BranchNameValidator` & `BranchSlugGenerator` (ADR-012, ADR-019 §6)
- `BranchNameValidator.validate(String rawBranchId)`:
  - Trims input; checks length `1..50`; checks case-insensitive `!= 'head'`; checks regex `^[a-z0-9]+(-[a-z0-9]+)*(/[a-z0-9]+(-[a-z0-9]+)*)*$`.
  - Returns typed `BranchValidationError?` (`empty`, `tooLong`, `reservedHead`, `invalidFormat`).
- `BranchSlugGenerator.fromExperimentTitle(String title, {String prefix = 'exp'})`:
  - Converts `"More Black Pepper!"` → `"exp/more-black-pepper"`, truncating cleanly at hyphen boundaries so total length never exceeds `50` characters.

### 4.2 `VariantSwitcherSheet`
- Responsive presentation (`showGgBottomSheet` on `compact`, `showGgDialog` on `medium`/`expanded`).
- Header: *"Recipe Variants"* / *"Variantes de la receta"* with subtitle explaining: *"Switch between the original recipe and experimental tweaks."*
- Each row shows:
  - `BranchPill(branch: branchView, selected: isCurrent)`
  - Subtitle: *"Original recipe"* (if `branch.isDefault`) or *"Experimental variant"*, plus short head commit hash.
  - Trailing: checkmark icon if selected, and—if `isOwner && !branch.isDefault`—a `GgIconButton` (`Icons.delete_outline_rounded`, `semanticLabel: l10n.deleteVariantLabel(branch.name)`).
- Bottom footer (when `isOwner`): primary `GgButton` (*"Start a new Variant"* / *"Crear nueva variante"*) that opens `showCreateVariantSheet`.

### 4.3 `CreateVariantSheet`
- Displays the source point: *"Branching from iteration `a3f8a80` (`main`)"*.
- Input 1: `GgTextField` for *"What are you experimenting with?"* (e.g. `"More black pepper"`).
- Quick preset chips row:
  - *🌶 Spicier* (`exp/spicier`)
  - *🌱 Plant-based* (`exp/plant-based`)
  - *⚡ Quick weeknight* (`exp/quick-weeknight`)
  - *🧀 Extra rich* (`exp/extra-rich`)
  - *🧂 Less salt / mild* (`exp/milder`)
- Live Monospace Preview row: `⎇ exp/more-black-pepper` with an *"Edit ID"* icon button that reveals a `GgTextField(monospace: true)` for custom branch names.
- Error handling:
  - `ConflictFailure` (`409 RESOURCE_CONFLICT`) → shows inline error *"A variant with this name already exists"* on the branch ID field.
- On success (`201 Created`): closes the sheet, shows a confirmation snackbar, and navigates to `AppRoutes.recipeBranch(owner, slug, createdBranch.name)`.

---

## 5. Required Tests

1. **`branch_name_validator_test`:**
   - Accepts `main`, `exp/more-pepper`, `exp/grana-padano-40`, `v1/test-2`.
   - Rejects `HEAD`, `head`, `/main`, `exp//pepper`, `exp/Pepper` (uppercase in raw mode), empty string, and strings `> 50` chars.
   - `BranchSlugGenerator.fromExperimentTitle` converts arbitrary Spanish/English culinary phrases with emojis/accents into valid ADR-012 branch names `<= 50` chars.
2. **`variant_switcher_sheet_test`:**
   - Lists `main`, `exp/more-pepper`, `exp/grana-padano-40`.
   - `main` has no delete button even for the owner; `exp/more-pepper` has a delete button for the owner and no delete button for guests/non-owners.
   - Tapping `exp/more-pepper` navigates to `/oscar/carbonara-clasica/tree/exp%2Fmore-pepper`.
   - Confirming deletion of `exp/more-pepper` calls `BranchesRepository.deleteBranch` and removes it from the list.
3. **`create_variant_sheet_test`:**
   - Typing `"Lactose Free Cream"` updates the live preview to `exp/lactose-free-cream` and submits `CreateBranchRequest(name: 'exp/lactose-free-cream', sourceCommitId: ...)`.
   - Tapping preset chip *🌶 Spicier* populates `exp/spicier`.
   - `409 ConflictFailure` displays inline duplicate branch error.
4. **Goldens (`variants_sheets_golden_test`):**
   - `VariantSwitcherSheet` (owner view) and `CreateVariantSheet` (with presets and auto-slug preview) in light + dark.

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

- [ ] Creating, switching, and deleting variants works end-to-end on `oscar/carbonara-clasica` across mobile and web.
