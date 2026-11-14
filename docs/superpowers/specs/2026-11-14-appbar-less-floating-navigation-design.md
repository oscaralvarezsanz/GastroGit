# AppBar-less Floating Navigation & Title-First Hierarchy Design

**Date:** 2026-11-14
**Status:** Approved

## 1. Intent & Why

Traditional horizontal `AppBar` headers across GastroGit either repeated technical Git paths (`owner/slug`), duplicated the large editorial Fraunces dish title right below them, or wasted vertical space on root navigation tabs where the bottom/rail navigation already indicates the active section.

This design adopts **Option F (AppBar-less layout with floating circular action pills)** across the entire app and establishes a **Title-First hierarchy** where the human-friendly title always sits above the monospace `owner/slug` (`RecipeAddress`).

## 2. Goals, Non-Goals, and Anti-Goals

### Goals
1. **Remove `AppBar` across all screens** (`ExploreScreen`, `MyRecipesScreen`, `ProfileScreen`, `RecipeDetailScreen`, `RecipeHistoryScreen`, `CommitDetailScreen`, `RecipeEditorScreen`, `PublicChefProfileScreen`, `SettingsScreen`, `DeleteAccountScreen`, `SignInScreen`, `SignUpScreen`).
2. **Introduce a reusable floating top bar overlay (`GgFloatingHeader`)** for screens that need a back button and/or top-right action buttons (`⋮` menu, Settings icon). Buttons render as circular surface pills (`surfaceVariant` / `surface` at 90% opacity with `outlineVariant` border) inside `SafeArea`, preserving a minimum `48x48` interactive hit target for WCAG 2.1 AA compliance.
3. **Root tabs go straight to content:**
   - `ExploreScreen`: starts directly with the search bar inside `SafeArea`.
   - `MyRecipesScreen`: starts directly with the recipe list/filter chips inside `SafeArea`, moving the `+ New Recipe` action to a floating action button (`FloatingActionButton.extended` or bottom-right pill) when authenticated and non-empty.
   - `ProfileScreen`: starts directly with the chef profile card/guest view inside `SafeArea`, with a floating circular Settings icon pill in the top-right corner.
4. **Human-friendly title above `RecipeAddress` (`owner/slug`):**
   - `RecipeDetailScreen`: render `state.recipe.summary.name` (Fraunces 28pt bold) above `RecipeAddress(ownerHandle: owner, slug: slug)`.
   - `RecipeCard`: render `recipe.name` (with optional `VisibilityBadge` in the top row) above `RecipeAddress(ownerHandle: recipe.ownerHandle, slug: recipe.slug)`.
   - `CommitDetailScreen`: render the commit headline (`commit.headline`) above the clickable `RecipeAddress(ownerHandle: owner, slug: slug)`.

### Non-Goals
- Changing dark mode or light mode color palettes (`GastroColors` remains untouched).
- Changing bottom navigation / navigation rail behavior (`AppShell`).

### Anti-Goals
- Do not shrink floating icon button tap targets below `48x48` logical pixels (would break `a11y_guidelines_suite_test.dart`).
- Do not let floating pills overlap and obscure the first line of content when scrolled to the very top: screens with a floating back/action button must include sufficient top padding (`56px` / `GastroSpacing.xxlValue + GastroSpacing.smValue`) in their scrollable content when not inline.

## 3. Component & Screen Architecture

### 3.1 `GgFloatingTopBar` (`app/lib/design_system/components/navigation/gg_floating_top_bar.dart`)
A lightweight component that can be placed either at the top of a `Stack` over the screen `body` (floating over scroll content) or at the top of a `Column` inside `SafeArea`:
- `GgFloatingIconButton`:
  - Visual circle: `40x40` container with `colorScheme.surfaceContainer` (`0.9` alpha), `1px` `colorScheme.outlineVariant` border, `Radius.circular(999)`.
  - Hit target: `48x48` `Semantics` + `InkWell` / `IconButton` wrapper to satisfy WCAG AA target size (`>= 48x48`).
- `GgFloatingTopBar`:
  - Renders a `SafeArea(bottom: false)` row with `MainAxisAlignment.spaceBetween` and horizontal padding `GastroSpacing.mdValue` (`12px`) and top padding `GastroSpacing.xsValue` (`4px`).
  - Optional `leading` (defaults to a back pill when `onBack != null`) and optional `trailing` widget (e.g., `PopupMenuButton` or settings `GgFloatingIconButton`).

### 3.2 Root Tab Screens
- **`ExploreScreen`**:
  - Remove `appBar`. Wrap `body` in `SafeArea(bottom: false)`. The pinned search bar sits at the top.
- **`MyRecipesScreen`**:
  - Remove `appBar` in both guest and authenticated states. Wrap `body` in `SafeArea(bottom: false)`.
  - When authenticated and `state.items.isNotEmpty`, provide `floatingActionButton: GgButton(label: l10n.actionNewRecipe, icon: const Icon(Icons.add_rounded), onPressed: () => context.push(AppRoutes.newRecipe))` on `Scaffold`.
- **`ProfileScreen`**:
  - Remove `appBar` in both guest and authenticated states.
  - Wrap `body` in a `Stack` with `SafeArea`, placing a top-right `GgFloatingIconButton(icon: Icons.settings_outlined, tooltip: l10n.settingsTitle, onPressed: () => context.push(AppRoutes.settings))`.

### 3.3 Sub-Screens (Pushed Routes)
- **`RecipeDetailScreen`**:
  - Remove `appBar`.
  - Overlay `GgFloatingTopBar` at the top of `body` with the back button (`context.canPop() ? context.pop() : context.go(AppRoutes.explore)`) and, when `isOwner && stateAsync.valueOrNull != null`, the circular `PopupMenuButton<String>` (`visibility`, `delete`).
  - Add top padding to the scroll view so the initial header clears the floating buttons.
  - In `headerWidget`, place `Text(state.recipe.summary.name, ...)` **above** `RecipeAddress(ownerHandle: owner, slug: slug, ...)`.
- **`RecipeHistoryScreen`**:
  - Remove `appBar`.
  - Place `GgFloatingTopBar` with the back button (`context.canPop() ? context.pop() : context.go(AppRoutes.recipe(widget.owner, widget.slug))`) and a trailing recipe-shortcut pill or header above the branch filter row.
- **`CommitDetailScreen`**:
  - Remove `appBar`.
  - Overlay `GgFloatingTopBar` with the back button (`context.canPop() ? context.pop() : context.go(AppRoutes.history(owner, slug))`).
  - In `_buildHeader`, place the commit headline `Text(...)` **above** the clickable `RecipeAddress(ownerHandle: owner, slug: slug)`.
- **`RecipeEditorScreen`, `PublicChefProfileScreen`, `SettingsScreen`, `DeleteAccountScreen`, `SignInScreen`, `SignUpScreen`**:
  - Remove `appBar`.
  - Include `GgFloatingTopBar(onBack: ...)` (or default `Navigator.maybePop(context)` / fallback route) at the top of `SafeArea` and render any screen title (`l10n.recipeEditorNewTitle`, `l10n.settingsTitle`, `l10n.settingsDeleteAccountTitle`, etc.) as an in-body headline where needed by user flows and existing tests.
