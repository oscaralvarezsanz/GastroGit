# AppBar-less Floating Navigation & Title-First Hierarchy Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Remove `AppBar` across all GastroGit screens in favor of floating circular action pills (`Option F`) and place the human-friendly title above the monospace `owner/slug` (`RecipeAddress`) everywhere.

**Architecture:** We introduce a reusable design-system component `GgFloatingTopBar` (and `GgFloatingPill`) that renders floating circular surface pills inside `SafeArea` while guaranteeing `48x48` minimum touch targets. Root tab screens (`ExploreScreen`, `MyRecipesScreen`, `ProfileScreen`) drop their `AppBar` so content starts immediately at the top (with a floating settings button on `ProfileScreen` and a floating `+ New Recipe` button on `MyRecipesScreen`). Pushed sub-screens replace their `AppBar` with `GgFloatingTopBar`, and `RecipeDetailScreen`, `RecipeCard`, and `CommitDetailScreen` reorder their headers so the user-friendly title sits above `RecipeAddress`.

**Tech Stack:** Flutter 3.x, Riverpod 2.x, GoRouter, Material 3 (`GastroTheme`).

**Spec:** `docs/superpowers/specs/2026-11-14-appbar-less-floating-navigation-design.md`

## Global Constraints

- Minimum interactive tap target size is `48x48` logical pixels across all floating buttons (`a11y_guidelines_suite_test.dart`).
- Zero `RenderFlex` overflows at 200% text scaling (`375x667`).
- Preserve `BackButton` widget type inside `GgFloatingTopBar` when `onBack` / back navigation is shown so existing back-button semantics and widget finders (`find.byType(BackButton)`) remain valid.
- Dark and light color palettes (`GastroColors`) are not modified.

## Review Focus

- Floating top bar buttons on narrow screens (`375px` width at `200%` text scale) must not cause horizontal `RenderFlex` overflow.
- Tapping the floating `BackButton` on `RecipeDetailScreen`, `RecipeHistoryScreen`, and `CommitDetailScreen` must fall back to `AppRoutes.explore` / `AppRoutes.recipe` / `AppRoutes.history` when `context.canPop()` is false.
- `MyRecipesScreen` floating `+ New Recipe` action must appear when authenticated with recipes, and not duplicate or break when in guest or empty state.
- `ProfileScreen` floating Settings button must remain accessible in both guest and authenticated states with tooltip `l10n.settingsTitle`.
- `RecipeCard`, `RecipeDetailScreen`, and `CommitDetailScreen` must render the human-friendly title at a smaller `dy` coordinate (higher on screen) than `RecipeAddress`.

---

### Task 1: Reusable `GgFloatingTopBar` Design System Component

**Files:**
- Create: `app/lib/design_system/components/navigation/gg_floating_top_bar.dart`
- Test: `app/test/design_system/components/navigation/gg_floating_top_bar_test.dart`

**Interfaces:**
- Produces:
  - `class GgFloatingPill extends StatelessWidget` (`const GgFloatingPill({required Widget child, super.key})`)
  - `class GgFloatingIconButton extends StatelessWidget` (`const GgFloatingIconButton({required Widget icon, required VoidCallback? onPressed, String? tooltip, super.key})`)
  - `class GgFloatingTopBar extends StatelessWidget` (`const GgFloatingTopBar({VoidCallback? onBack, bool showBack = true, Widget? title, Widget? trailing, super.key})`)

- [ ] **Step 1: Write the failing test**

Create `app/test/design_system/components/navigation/gg_floating_top_bar_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gastrogit/design_system/components/navigation/gg_floating_top_bar.dart';
import '../../../helpers/pump_gastro.dart';

void main() {
  group('GgFloatingTopBar', () {
    testWidgets('renders BackButton inside circular pill with >= 48x48 target', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpGastro(
        Scaffold(
          body: GgFloatingTopBar(onBack: () => tapped = true),
        ),
      );

      final backFinder = find.byType(BackButton);
      expect(backFinder, findsOneWidget);
      expect(tester.getSize(backFinder).width, greaterThanOrEqualTo(48));
      expect(tester.getSize(backFinder).height, greaterThanOrEqualTo(48));

      await tester.tap(backFinder);
      expect(tapped, isTrue);
    });

    testWidgets('hides BackButton when showBack is false and renders trailing', (
      tester,
    ) async {
      await tester.pumpGastro(
        Scaffold(
          body: GgFloatingTopBar(
            showBack: false,
            trailing: GgFloatingIconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: 'Settings',
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byType(BackButton), findsNothing);
      expect(find.byTooltip('Settings'), findsOneWidget);
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run via `dart-mcp-server` `run_tests`: `test/design_system/components/navigation/gg_floating_top_bar_test.dart`
Expected: FAIL with missing `gg_floating_top_bar.dart`.

- [ ] **Step 3: Implement `GgFloatingPill`, `GgFloatingIconButton`, and `GgFloatingTopBar` in `app/lib/design_system/components/navigation/gg_floating_top_bar.dart`**

Wrap pill children in a `DecoratedBox` with `color: Theme.of(context).colorScheme.surfaceContainer.withValues(alpha: 0.92)`, `border: Border.all(color: Theme.of(context).colorScheme.outlineVariant)`, and `shape: BoxShape.circle` (or `BorderRadius.circular(999)`). Ensure `BackButton(onPressed: onBack)` and `IconButton` keep `const BoxConstraints(minWidth: 48, minHeight: 48)`.

- [ ] **Step 4: Run test to verify it passes**

Run via `dart-mcp-server` `run_tests`: `test/design_system/components/navigation/gg_floating_top_bar_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/design_system/components/navigation/gg_floating_top_bar.dart app/test/design_system/components/navigation/gg_floating_top_bar_test.dart
git commit -m "feat(design-system): add GgFloatingTopBar and circular pill buttons"
```

---

### Task 2: Title-First Hierarchy (`RecipeCard`, `RecipeDetailScreen`, `CommitDetailScreen`) & Floating Bar on Recipe Screens

**Files:**
- Modify: `app/lib/features/recipes/presentation/widgets/recipe_card.dart:58-90`
- Modify: `app/lib/features/recipes/presentation/recipe_detail_screen.dart:55-185`
- Modify: `app/lib/features/recipes/presentation/history/recipe_history_screen.dart:115-175`
- Modify: `app/lib/features/recipes/presentation/commit_detail_screen.dart:55-245`
- Test: `app/test/features/recipes/presentation/widgets/recipe_card_test.dart`
- Test: `app/test/features/recipes/presentation/recipe_detail_screen_test.dart`
- Test: `app/test/features/recipes/presentation/history/recipe_history_screen_test.dart`
- Test: `app/test/features/recipes/presentation/commit_detail_screen_test.dart`

**Interfaces:**
- Consumes: `GgFloatingTopBar`, `GgFloatingPill` from Task 1.
- Produces:
  - `RecipeCard`, `RecipeDetailScreen`, and `CommitDetailScreen` with the human-friendly title rendered above `RecipeAddress`.
  - `RecipeDetailScreen`, `RecipeHistoryScreen`, and `CommitDetailScreen` with `appBar: null` and `GgFloatingTopBar` at the top of `SafeArea`.

- [ ] **Step 1: Write the failing tests for Title-First hierarchy and AppBar-less recipe screens**

In `app/test/features/recipes/presentation/recipe_detail_screen_test.dart`, update the header assertion and add a vertical order check:
```dart
expect(find.byType(AppBar), findsNothing);
expect(find.text('Carbonara Clásica'), findsOneWidget);
expect(find.byType(RecipeAddress), findsOneWidget);
final titleDy = tester.getTopLeft(find.text('Carbonara Clásica')).dy;
final addressDy = tester.getTopLeft(find.byType(RecipeAddress)).dy;
expect(titleDy, lessThan(addressDy));
```

In `app/test/features/recipes/presentation/widgets/recipe_card_test.dart`, assert that `find.text(recipe.name)` has a smaller `dy` than `find.byType(RecipeAddress)`.

In `app/test/features/recipes/presentation/history/recipe_history_screen_test.dart` and `app/test/features/recipes/presentation/commit_detail_screen_test.dart`, assert `expect(find.byType(AppBar), findsNothing)` and `expect(find.byType(BackButton), findsOneWidget)`. In `commit_detail_screen_test.dart`, assert that the commit headline `dy` is less than `find.byType(RecipeAddress)` `dy`.

- [ ] **Step 2: Run tests to verify they fail**

Run via `dart-mcp-server` `run_tests`: `test/features/recipes/presentation/widgets/recipe_card_test.dart`, `test/features/recipes/presentation/recipe_detail_screen_test.dart`, `test/features/recipes/presentation/history/recipe_history_screen_test.dart`, `test/features/recipes/presentation/commit_detail_screen_test.dart`
Expected: FAIL (`AppBar` still exists and `RecipeAddress` is above the title).

- [ ] **Step 3: Update `RecipeCard`, `RecipeDetailScreen`, `RecipeHistoryScreen`, and `CommitDetailScreen`**

1. In `recipe_card.dart`: place `Row(children: [Expanded(child: Text(recipe.name, style: theme.textTheme.headlineSmall, maxLines: 2, overflow: TextOverflow.ellipsis)), if (showVisibility) ...[const SizedBox(width: GastroSpacing.smValue), VisibilityBadge(isPublic: recipe.isPublic)]])` first, followed by `const SizedBox(height: GastroSpacing.xsValue)` and `RecipeAddress(...)`.
2. In `recipe_detail_screen.dart`: remove `appBar:`. Wrap the body in a `Column` with `GgFloatingTopBar(onBack: ..., trailing: isOwner && stateAsync.valueOrNull != null ? GgFloatingPill(child: PopupMenuButton<String>(...)) : null)` and `Expanded(child: stateAsync.when(...))`. In `headerWidget`, place `Text(state.recipe.summary.name, ...)` above `RecipeAddress(...)`.
3. In `recipe_history_screen.dart`: remove `appBar:`. Place `GgFloatingTopBar(onBack: ...)` at the top of `body` above `Expanded(child: stateAsync.when(...))`.
4. In `commit_detail_screen.dart`: remove `appBar:`. Place `GgFloatingTopBar(onBack: ...)` at the top of `body` above `Expanded(child: stateAsync.when(...))`. In `_buildHeader`, place `Text(commit.headline.isNotEmpty ? commit.headline : commit.rawMessage, ...)` above `InkWell(onTap: ..., child: RecipeAddress(ownerHandle: owner, slug: slug))`.

- [ ] **Step 4: Run tests to verify they pass**

Run via `dart-mcp-server` `run_tests`: `test/features/recipes/presentation/widgets/recipe_card_test.dart`, `test/features/recipes/presentation/recipe_detail_screen_test.dart`, `test/features/recipes/presentation/history/recipe_history_screen_test.dart`, `test/features/recipes/presentation/commit_detail_screen_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/widgets/recipe_card.dart app/lib/features/recipes/presentation/recipe_detail_screen.dart app/lib/features/recipes/presentation/history/recipe_history_screen.dart app/lib/features/recipes/presentation/commit_detail_screen.dart app/test/features/recipes/presentation/
git commit -m "feat(recipes): use floating top bar and place friendly title above slug"
```

---

### Task 3: AppBar-less Root Tabs & Remaining Sub-Screens

**Files:**
- Modify: `app/lib/features/explore/presentation/explore_screen.dart:48-65`
- Modify: `app/lib/features/recipes/presentation/my_recipes_screen.dart:31-64`
- Modify: `app/lib/features/profile/presentation/profile_screen.dart:32-70`
- Modify: `app/lib/features/profile/presentation/public_chef_profile_screen.dart:42-50`
- Modify: `app/lib/features/recipes/presentation/editor/recipe_editor_screen.dart:129-140`
- Modify: `app/lib/features/settings/presentation/settings_screen.dart:75-85`
- Modify: `app/lib/features/settings/presentation/delete_account_screen.dart:83-105`
- Modify: `app/lib/features/auth/presentation/sign_in_screen.dart:165-172`
- Modify: `app/lib/features/auth/presentation/sign_up_screen.dart:191-198`
- Test: `app/test/features/explore/presentation/explore_screen_test.dart`
- Test: `app/test/features/recipes/presentation/my_recipes_screen_test.dart`
- Test: `app/test/features/profile/presentation/profile_screen_test.dart`

**Interfaces:**
- Consumes: `GgFloatingTopBar`, `GgFloatingIconButton` from Task 1.
- Produces: Zero `AppBar` widgets across all feature screens.

- [ ] **Step 1: Write failing tests for AppBar removal on root tabs**

In `explore_screen_test.dart`, `my_recipes_screen_test.dart`, and `profile_screen_test.dart`, add assertions verifying `expect(find.byType(AppBar), findsNothing)` and verifying that `MyRecipesScreen` renders the floating `New recipe` button when populated and `ProfileScreen` renders the floating `Settings` icon button.

- [ ] **Step 2: Run tests to verify they fail**

Run via `dart-mcp-server` `run_tests`: `test/features/explore/presentation/explore_screen_test.dart`, `test/features/recipes/presentation/my_recipes_screen_test.dart`, `test/features/profile/presentation/profile_screen_test.dart`
Expected: FAIL (`find.byType(AppBar)` finds 1 widget).

- [ ] **Step 3: Remove `AppBar` from root tabs and remaining sub-screens**

1. `ExploreScreen`: remove `appBar:`. Wrap `body` column in `SafeArea(bottom: false)`.
2. `MyRecipesScreen`: remove `appBar:` in both guest and authenticated states. Wrap `body` in `SafeArea(bottom: false)`. Add `floatingActionButton: state.items.isNotEmpty ? GgButton(label: l10n.actionNewRecipe, icon: const Icon(Icons.add_rounded), onPressed: () => context.push(AppRoutes.newRecipe)) : null` when authenticated.
3. `ProfileScreen`: remove `appBar:` in both guest and authenticated states. Place `GgFloatingTopBar(showBack: false, trailing: GgFloatingIconButton(icon: const Icon(Icons.settings_outlined), tooltip: l10n.settingsTitle, onPressed: () => context.push(AppRoutes.settings)))` at the top of `body`.
4. `PublicChefProfileScreen`, `RecipeEditorScreen`, `SettingsScreen`, `DeleteAccountScreen`, `SignInScreen`, `SignUpScreen`: remove `appBar:` and place `GgFloatingTopBar(title: Text(...))` at the top of `SafeArea` so back navigation and screen context labels (`New Recipe`, `Settings`, etc.) remain accessible without a Material `AppBar`.

- [ ] **Step 4: Run full verification suite**

Run via `dart-mcp-server` `analyze_files` on `app` and `run_tests` on:
- `test/features/explore/presentation/explore_screen_test.dart`
- `test/features/recipes/presentation/my_recipes_screen_test.dart`
- `test/features/profile/presentation/profile_screen_test.dart`
- `test/features/profile/presentation/public_chef_profile_screen_test.dart`
- `test/features/recipes/presentation/editor/recipe_editor_screen_test.dart`
- `test/core/routing/app_router_test.dart`
- `test/accessibility/a11y_guidelines_suite_test.dart`
- `test/integration_smoke/phase4_mvp_journey_test.dart`
Expected: PASS with zero analyzer issues.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/ app/test/features/
git commit -m "feat(ui): replace remaining AppBars with floating controls across app"
```
