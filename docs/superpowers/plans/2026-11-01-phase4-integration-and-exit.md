# Phase 4 Integration Journeys, Accessibility & Multi-Platform Exit Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Complete Phase 4 MVP exit verification by deleting obsolete Phase 3 placeholder screens, expanding accessibility, 200% dynamic text scaling, keyboard navigation, and reduce-motion test suites to all Phase 4 screens and components, creating the full end-to-end MVP user journey test, and validating all exit criteria across the stack ([ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)).

**Architecture:**
- **Zero Dead Code:** Remove unused Phase 3 placeholder screen files (`explore_shell_placeholder_screen.dart`, `my_recipes_placeholder_screen.dart`, `recipe_detail_placeholder_screen.dart`, `commit_detail_placeholder_screen.dart`).
- **Comprehensive A11y & Contrast:** Full test harness in `app/test/accessibility/a11y_guidelines_suite_test.dart` and `text_scaling_200_test.dart` testing every Phase 4 screen (`ExploreScreen`, `MyRecipesScreen`, `RecipeDetailScreen`, `CommitDetailScreen`, `RecipeEditorScreen`, `RecipeHistoryScreen`, `VariantSwitcherSheet`, `CreateVariantSheet`, `ProfileScreen`, `PublicChefProfileScreen`) and culinary widgets (`ConnectedStepCard`, `CulinaryVisualDiffCard`) in both light/dark themes and `en`/`es` locales with 2.0x text scale on compact viewport (`375x667`).
- **Keyboard & Motion Compliance:** `keyboard_navigation_test.dart` asserting logical tab and enter/escape traversal in `RecipeEditorScreen` and `VariantSwitcherSheet`; `reduce_motion_suite_test.dart` validating zero animations under `disableAnimations: true`.
- **E2E MVP Journey:** `phase4_mvp_journey_test.dart` verifying the complete narrative: Guest Explore -> Search -> Recipe View (connected steps & 2x/Baker's scaling) -> Sign in -> Variant Creation (`exp/spicier`) -> Recipe Editor (diff & tasting note commit) -> History Graph & Commit Detail -> Chef Profile.
- **Verification Gates:** Verification of ADR-019 documentation, architecture import rules, code formatting, flutter analyze, and full test suite execution.

**Tech Stack:** Flutter 3.29+, Dart 3.9+, Riverpod 2.6, GoRouter 14.8, Mocktail, Flutter Test (a11y guidelines, GoldenToolkit / Alchemist).

**Spec:** `docs/tasks/phase-4/08-integration-and-phase4-exit.md` (and references `ADR-017`, `ADR-018`, `ADR-019`).

## Global Constraints

- **Zero Placeholder Screens Remaining:** `explore_shell_placeholder_screen.dart`, `my_recipes_placeholder_screen.dart`, `recipe_detail_placeholder_screen.dart`, and `commit_detail_placeholder_screen.dart` must be deleted.
- **200 % Text Scaling & Guidelines Mandatory:** Every Phase 4 screen must pump at `TextScaler.linear(2.0)` on a `375×667` viewport in both `en` and `es` with zero `RenderFlex` overflow errors.
- **Tap Target & Contrast Guidelines:** Every Phase 4 screen must pass `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, and `textContrastGuideline` in both light and dark modes.
- **Architecture Import Rules Enforced:** `test/architecture/import_rules_test.dart` must pass across all files.

## Review Focus

1. **A11y test mock completeness:** Ensure repository overrides and mock providers supply valid test entities so real Phase 4 screens pump without null reference or async errors.
2. **TextScaler linear(2.0) overflow prevention:** Confirm all Phase 4 screens use flexible layouts, single child scroll views, or wrapping to avoid RenderFlex overflows when text doubles in size on `375x667`.
3. **E2E Journey State Consistency:** In `phase4_mvp_journey_test.dart`, make sure transitioning between guest explore, auth sign-in, variant creation, editor commit, history graph, and profile correctly updates Riverpod container states and GoRouter locations.
4. **Keyboard traversal completeness:** Tab order in `RecipeEditorScreen` and `VariantSwitcherSheet` must follow natural reading order (form fields -> buttons -> dismiss).
5. **Zero residual references:** Searching for deleted placeholder classes across the entire `app/` codebase must return 0 results.

---

### Task 1: Clean Up Obsolete Phase 3 Placeholder Screens

**Files:**
- Delete: `app/lib/features/explore/presentation/explore_shell_placeholder_screen.dart`
- Delete: `app/lib/features/recipes/presentation/my_recipes_placeholder_screen.dart`
- Delete: `app/lib/features/recipes/presentation/recipe_detail_placeholder_screen.dart`
- Delete: `app/lib/features/recipes/presentation/commit_detail_placeholder_screen.dart`
- Modify: `app/test/accessibility/a11y_guidelines_suite_test.dart`
- Modify: `app/test/accessibility/text_scaling_200_test.dart`

**Interfaces:**
- Removes obsolete placeholder classes and cleans up lingering placeholder tests in accessibility test files so they reference the real Phase 4 screens.

- [ ] **Step 1: Delete the 4 obsolete placeholder files**
- [ ] **Step 2: Remove placeholder imports and placeholder test blocks from `a11y_guidelines_suite_test.dart` and `text_scaling_200_test.dart`**
- [ ] **Step 3: Verify zero occurrences of `PlaceholderScreen` across the codebase**
- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "chore(app): remove obsolete Phase 3 placeholder screens"
```

---

### Task 2: Extend A11y Guidelines Suite for All Phase 4 Screens & Sheets

**Files:**
- Modify: `app/test/accessibility/a11y_guidelines_suite_test.dart`

**Interfaces:**
- Produces:
  - Widget tests for `ExploreScreen`, `MyRecipesScreen`, `RecipeDetailScreen`, `CommitDetailScreen`, `ConnectedStepCard`, `CulinaryVisualDiffCard`, `RecipeEditorScreen`, `RecipeHistoryScreen`, `VariantSwitcherSheet`, `CreateVariantSheet`, `ProfileScreen`, and `PublicChefProfileScreen`.
  - Guidelines verified: `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, and `textContrastGuideline` in both Light and Dark themes.

- [ ] **Step 1: Add mock repositories/providers for Phase 4 screens in `a11y_guidelines_suite_test.dart`**
- [ ] **Step 2: Add test cases for all Phase 4 screens, sheets, and culinary components across both Light and Dark themes**
- [ ] **Step 3: Run the a11y guidelines test suite and verify all pass**
- [ ] **Step 4: Commit**

```bash
git add app/test/accessibility/a11y_guidelines_suite_test.dart
git commit -m "test(a11y): extend a11y guidelines suite to all Phase 4 screens and sheets"
```

---

### Task 3: Extend 200% Text Scaling Test Suite for All Phase 4 Screens

**Files:**
- Modify: `app/test/accessibility/text_scaling_200_test.dart`

**Interfaces:**
- Produces:
  - Dynamic type 2.0x scale tests on viewport 375x667 for: `ExploreScreen`, `MyRecipesScreen`, `RecipeDetailScreen`, `CommitDetailScreen`, `RecipeEditorScreen`, `RecipeHistoryScreen`, `VariantSwitcherSheet`, `CreateVariantSheet`, `ProfileScreen`, `PublicChefProfileScreen`, `ConnectedStepCard`, `CulinaryVisualDiffCard`.
  - Tested in both `en` and `es` locales with zero `RenderFlex` overflow errors.

- [ ] **Step 1: Wire required mocks and add Phase 4 screen tests at `TextScaler.linear(2.0)` on `375x667` in both `en` and `es`**
- [ ] **Step 2: Add component tests for `ConnectedStepCard` and `CulinaryVisualDiffCard` at `TextScaler.linear(2.0)`**
- [ ] **Step 3: Run `text_scaling_200_test.dart` and verify zero overflow errors**
- [ ] **Step 4: Commit**

```bash
git add app/test/accessibility/text_scaling_200_test.dart
git commit -m "test(a11y): extend 200% dynamic text scaling tests to all Phase 4 screens and widgets"
```

---

### Task 4: Extend Keyboard Navigation & Reduce Motion Suites

**Files:**
- Modify: `app/test/accessibility/keyboard_navigation_test.dart`
- Modify: `app/test/accessibility/reduce_motion_suite_test.dart`

**Interfaces:**
- Produces:
  - Keyboard navigation tests for `RecipeEditorScreen` (tab navigation through title, description, ingredients, steps, submit button) and `VariantSwitcherSheet` (tab navigation through branch items and create button).
  - Reduce motion checks verifying instant transitions and zero active animation loops when `disableAnimations: true` across Phase 4 components.

- [ ] **Step 1: Add keyboard navigation tests for `RecipeEditorScreen` and `VariantSwitcherSheet`**
- [ ] **Step 2: Add reduce motion verification tests for Phase 4 widgets**
- [ ] **Step 3: Run keyboard navigation and reduce motion tests and verify pass**
- [ ] **Step 4: Commit**

```bash
git add app/test/accessibility/keyboard_navigation_test.dart app/test/accessibility/reduce_motion_suite_test.dart
git commit -m "test(a11y): add keyboard navigation and reduce motion tests for Phase 4 screens"
```

---

### Task 5: Implement End-to-End MVP User Journey Test

**Files:**
- Create: `app/test/integration_smoke/phase4_mvp_journey_test.dart`

**Interfaces:**
- Produces:
  - Comprehensive end-to-end integration test exercising the complete MVP narrative:
    1. Guest Explore & Search: launches on `/explore`, sees `Carbonara Clásica` and `Cacio e Pepe`, searches `"carbonara"`.
    2. Recipe View, Connected Steps & Display Scaling: opens `/oscar/carbonara-clasica`, checks connected step `@Guanciale · 150 g` and `⏱ 8 min`, toggles `2x` scaling and Baker's %.
    3. Sign In & Variant Creation: signs in as `@oscar`, opens `VariantSwitcherSheet`, selects preset `exp/spicier` to create a variant.
    4. Recipe Editor, Visual Diff & Commit: modifies ingredients/temperatures, inspects `CulinaryVisualDiffCard`, enters commit tasting note and commits iteration.
    5. Multi-Lane History Graph & Commit Inspection: opens `/oscar/carbonara-clasica/history`, views timeline graph and branch pill, inspects commit detail.
    6. Profile & Visibility: navigates to `/profile`, verifies chef profile and recipes.

- [ ] **Step 1: Create `phase4_mvp_journey_test.dart` with mock/fake repositories seeded with Carbonara data**
- [ ] **Step 2: Implement the 6 journey stages using full AppRouter integration**
- [ ] **Step 3: Run `phase4_mvp_journey_test.dart` and verify the entire journey succeeds**
- [ ] **Step 4: Commit**

```bash
git add app/test/integration_smoke/phase4_mvp_journey_test.dart
git commit -m "test(integration): implement full end-to-end Phase 4 MVP journey test"
```

---

### Task 6: Multi-Platform Exit Verification & ADR-019 Gate

**Files:**
- Modify: `docs/tasks/phase-4/08-integration-and-phase4-exit.md` (check off completed items)
- Verification of: architecture import rules, formatting, analysis, test suites, and web build.

- [ ] **Step 1: Verify ADR-019 link and status in `docs/decisions/README.md`**
- [ ] **Step 2: Run `test/architecture/import_rules_test.dart`**
- [ ] **Step 3: Run `dart format --output=none --set-exit-if-changed lib test`**
- [ ] **Step 4: Run `flutter analyze`**
- [ ] **Step 5: Run full test suite `flutter test --exclude-tags golden`**
- [ ] **Step 6: Run `flutter build web --release --dart-define-from-file=env/prod.json`**
- [ ] **Step 7: Update `08-integration-and-phase4-exit.md` checklist and commit**

```bash
git add docs/tasks/phase-4/08-integration-and-phase4-exit.md
git commit -m "docs(exit): complete Phase 4 integration and exit verification checklist"
```
