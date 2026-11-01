# Multi-Lane History Graph & Timeline Screen Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the interactive Recipe Timeline & Multi-Lane Commit Graph replacing `RecipeHistoryPlaceholderScreen` (`/:owner/:slug/history`) with a pure-Dart deterministic layout engine, high-performance row-scoped `CustomPainter`, rich culinary timeline rows, and responsive master-detail `TwoPaneLayout` inspection ([ADR-013](../../decisions/013-commit-graph-history-and-lca.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)).

**Architecture:**
- **Domain Graph Engine:** Pure Dart deterministic `CommitGraphLayoutEngine` operating in $O(N \times L)$ time: maps a topological list of `CommitSummaryItem`s and `BranchView`s into `GraphRowLayout`s, allocating lanes (anchoring the default branch on lane 0 Tomato), recording pass-through vertical rails, and building smooth S-curve connector segments (`GraphEdgeSegment`) for first parent and merge parent links across branches.
- **State Management:** `RecipeHistoryController` (`@riverpod` AsyncNotifier family for `(owner, slug)`) managing branch filter (`?branch=`), main-line only toggle (`firstParentOnly`), cursor pagination, and selected commit hash for expanded viewport inspection.
- **Rendering & Presentation:**
  - `CommitGraphRailPainter`: Row-scoped `CustomPainter` wrapped in `RepaintBoundary` rendering vertical lines, cubic Bézier fork/merge curves, and commit node glyphs using `context.tokens.lanes` (cycling 6 WCAG AA verified brand lane colors).
  - `TimelineCommitRow`: Combines the rail painter with culinary headline ("What changed?"), inline italic tasting note preview ("Why: ..."), author, relative timestamp, `CommitHash`, named `BranchPill`s, and a "Branch from here" CTA.
  - `RecipeHistoryScreen`: Responsive screen providing top filter chips (Active Variant switcher + *Main line only* toggle), single-column `ListView.builder` on compact/medium viewports navigating to `CommitDetailScreen`, and `TwoPaneLayout` on expanded viewports (`>= 1024`) displaying the selected commit's `CommitDetailView` and live `CulinaryVisualDiffCard` in the right-hand pane.

**Tech Stack:** Flutter 3.29+, Dart 3.9+, Riverpod 2.6 (`AsyncNotifier`), GoRouter 14.8, Freezed 2.5, Alchemist (goldens), Widgetbook 3.

**Spec:** `docs/tasks/phase-4/06-history-graph-and-timeline.md` (and references `ADR-013`, `ADR-016`, `ADR-017`, `ADR-019`).

## Global Constraints

- **Performance Target (`PROJECT_PLAN.md` §6 R2):** Never paint all commits on a single giant `Canvas`. Compute row geometry (`GraphRowLayout`) in $O(N)$ and paint each row's slice with a row-scoped `CustomPainter` inside `ListView.builder` wrapped in `RepaintBoundary` so a history of 1,000 commits scrolls smoothly at 60 fps without frame drops.
- **Accessibility & Contrast (ADR-017 §3):** Lane lines use `context.tokens.lanes` (`>= 3:1` against Paper and Cast Iron). Colour is never the sole indicator: every branch head displays its `BranchPill`, and each row has an accessible semantics label announcing headline, tasting note, short hash, author, branch names, and merge status.
- **Responsive Layout (ADR-017 §7, ADR-018 §7):** On compact/medium viewports (`< 1024`), tapping a commit navigates to `CommitDetailScreen` (`/:owner/:slug/commits/:hash`). On expanded viewports (`>= 1024`), uses `TwoPaneLayout` with a 420 px timeline on the left and full commit details + `CulinaryVisualDiffCard` on the right.
- **Filter Controls:** Top filter bar includes Variant filter pill (All variants / specific branch opening `VariantSwitcherSheet`) and *Main line only* (`firstParentOnly`) toggle chip for linear history viewing.

## Review Focus

1. **Deterministic lane assignment & default branch anchoring:** Lane 0 is reserved for the default branch (`main`) so the Original Recipe always flows along the primary Tomato rail without lane jumping.
2. **Smooth multi-parent Bézier curves:** Merge commits (`mergeParentId != null`) and branch forks generate smooth cubic Bézier S-curves (`Path.cubicTo`) that connect cleanly between lane columns without discontinuous line breaks.
3. **High-performance virtualization & memory bounds:** 1,000 commits rendered in `ListView.builder` rebuild and repaint only the currently visible row window; scrolling flings do not trigger layout recalculations or canvas overflow exceptions.
4. **Main-line only (`firstParentOnly`) filtering:** Toggling *Main line only* filters out side-branch commits and merge parents, collapsing history into a clean linear sequence anchored on lane 0.
5. **Two-pane master-detail selection synchronization:** In expanded viewport mode (`>= 1024`), selecting a commit row highlights the active row in the left rail and immediately updates the right-hand inspection pane with the corresponding `CulinaryVisualDiffCard` and commit metadata.

---

### Task 1: ARB Localizations for History & Timeline

**Files:**
- Modify: `app/lib/core/l10n/arb/app_en.arb`
- Modify: `app/lib/core/l10n/arb/app_es.arb`

**Interfaces:**
- Produces:
  - English and Spanish ARB translation keys for recipe timeline, variant filter, main line only filter, branch from here action, tasting note preview, and empty timeline states.

- [ ] **Step 1: Add history and timeline translation keys to `app_en.arb` and `app_es.arb`**

Keys to add:
- `historyTitle`: "Recipe Timeline" / "Evolución de la receta"
- `filterAllVariants`: "All variants" / "Todas las variantes"
- `filterMainLineOnly`: "Main line only" / "Solo línea principal"
- `actionBranchFromHere`: "Branch from here" / "Crear variante desde aquí"
- `historyEmptyTitle`: "No iterations yet" / "Aún no hay iteraciones"
- `historyEmptyMessage`: "Commits to this recipe will appear along the timeline." / "Los commits de esta receta aparecerán a lo largo de la línea temporal."
- `tastingNotePrefix`: "Why: {note}" / "Por qué: {note}" (placeholder `note`)
- `timelineCommitSemantics`: "Iteration {headline}, by {author}, {time}" / "Iteración {headline}, por {author}, {time}" (placeholders `headline`, `author`, `time`)
- `timelineMergeCommitSemantics`: "Merge iteration {headline}, by {author}, {time}" / "Iteración de fusión {headline}, por {author}, {time}" (placeholders `headline`, `author`, `time`)
- `timelineSelectCommitPrompt`: "Select an iteration to inspect its culinary changes and snapshot." / "Selecciona una iteración para inspeccionar sus cambios culinarios y snapshot."

- [ ] **Step 2: Generate Flutter localizations**

Run: `cd app && flutter gen-l10n`
Expected: Success, generates updated `AppLocalizations`.

- [ ] **Step 3: Commit**

```bash
git add app/lib/core/l10n/arb/app_en.arb app/lib/core/l10n/arb/app_es.arb
git commit -m "feat(l10n): add localization keys for history graph and timeline"
```

---

### Task 2: Graph Layout Domain Models & DTO Mapping

**Files:**
- Create: `app/lib/features/recipes/domain/graph/commit_graph_layout_models.dart`
- Modify: `app/lib/features/recipes/domain/models/commit_history_page.dart`
- Modify: `app/lib/features/recipes/data/mappers/recipe_dto_mapper.dart`
- Test: `app/test/features/recipes/domain/graph/commit_graph_layout_models_test.dart`

**Interfaces:**
- Produces:
  - `enum GraphNodeType { normal, head, merge, root }`
  - `class GraphEdgeSegment`:
    - `final int fromLane`
    - `final int toLane`
    - `final int colorIndex`
    - `final bool startsAtNode`
    - `final bool endsAtNode`
  - `class GraphRowLayout`:
    - `final String commitId`
    - `final int nodeLane`
    - `final int nodeColorIndex`
    - `final GraphNodeType nodeType`
    - `final List<GraphEdgeSegment> passThroughEdges`
    - `final List<GraphEdgeSegment> incomingEdges`
    - `final List<GraphEdgeSegment> outgoingEdges`
    - `final int maxActiveLanes`
  - `class CommitSummaryItem`:
    - `final String id`
    - `final String hash`
    - `final String message`
    - `final String headline`
    - `final String? tastingNote`
    - `final String? authorId`
    - `final String? authorHandle`
    - `final String? parentId`
    - `final String? mergeParentId`
    - `final DateTime createdAt`
    - `final bool isMerge`
- Consumes:
  - `CommitSummaryResponse` and `CommitHistoryResponse` in `recipe_dto_mapper.dart`.

- [ ] **Step 1: Write unit tests for layout models and DTO mapping**

Test `CommitSummaryItem` parsing of tasting notes and mapping in `app/test/features/recipes/domain/graph/commit_graph_layout_models_test.dart`.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app && flutter test test/features/recipes/domain/graph/commit_graph_layout_models_test.dart`
Expected: Compilation failure (models do not exist).

- [ ] **Step 3: Implement `commit_graph_layout_models.dart` and update `recipe_dto_mapper.dart`**

1. Create `app/lib/features/recipes/domain/graph/commit_graph_layout_models.dart` with `@freezed` models.
2. Update `CommitHistoryPage` to hold `List<CommitSummaryItem> commits`.
3. Update `recipe_dto_mapper.dart` so `CommitHistoryResponseMapper` maps `CommitSummaryResponse` to `CommitSummaryItem` using `TastingNoteMessageCodec.parse(message)`.
4. Run `dart run build_runner build --delete-conflicting-outputs`.

- [ ] **Step 4: Run unit tests to verify they pass**

Run: `cd app && flutter test test/features/recipes/domain/graph/commit_graph_layout_models_test.dart test/features/recipes/data/commits_repository_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/domain/graph/commit_graph_layout_models.dart app/lib/features/recipes/domain/models/commit_history_page.dart app/lib/features/recipes/data/mappers/recipe_dto_mapper.dart app/test/features/recipes/domain/graph/commit_graph_layout_models_test.dart
git commit -m "feat(recipes): define graph layout models and CommitSummaryItem mapping"
```

---

### Task 3: Pure-Dart Deterministic Graph Layout Engine (`CommitGraphLayoutEngine`)

**Files:**
- Create: `app/lib/features/recipes/domain/graph/commit_graph_layout_engine.dart`
- Create: `app/test/features/recipes/domain/graph/commit_graph_layout_engine_test.dart`

**Interfaces:**
- Produces:
  - `class CommitGraphLayoutEngine`:
    - `static List<GraphRowLayout> computeLayout({required List<CommitSummaryItem> commits, List<BranchView> branches = const [], String? defaultBranchName = 'main'})`
- Consumes:
  - `CommitSummaryItem`, `BranchView`, `GraphRowLayout`, `GraphEdgeSegment`, `GraphNodeType`.

- [ ] **Step 1: Write comprehensive unit tests for `CommitGraphLayoutEngine`**

In `app/test/features/recipes/domain/graph/commit_graph_layout_engine_test.dart`:
1. **Linear History:** Single branch (`c1` root -> `c2` -> `c3` head on `main`):
   - All rows stay on lane 0 (`Tomato`).
   - `c3` has `nodeType: head`.
   - `c1` has `nodeType: root`.
   - Vertical pass-through edges between adjacent nodes.
2. **Carbonara 4-Commit DAG:**
   - `c1` root on `main`, `c2` on `main` (parent `c1`), `c3` on `exp/more-pepper` (parent `c1`), `c4` on `exp/grana-padano-40` (parent `c2`).
   - Default branch `main` commits (`c2`, `c1`) stay on lane 0.
   - `c3` and `c4` are assigned distinct lanes (`1` and `2`) with outgoing curves joining `c1` and `c2`.
3. **Diamond Merge DAG:**
   - `c1` root -> `c2` and `c3` -> `c4` merge commit (`parentId = c2, mergeParentId = c3`).
   - `c4` is marked `isMerge: true` and produces outgoing edges to `c2` (lane 0) and curve to `c3` (lane 1).
4. **Empty and Single Commit Edge Cases:**
   - Empty commits list returns empty list.
   - Single commit returns single row with `isRoot: true, isHead: true`.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app && flutter test test/features/recipes/domain/graph/commit_graph_layout_engine_test.dart`
Expected: Compilation failure (`CommitGraphLayoutEngine` does not exist).

- [ ] **Step 3: Implement `CommitGraphLayoutEngine` in `commit_graph_layout_engine.dart`**

Implement the $O(N \times L)$ deterministic algorithm:
1. Maintain `List<String?> activeLanes` tracking which commit ID each lane is seeking downward toward the root.
2. Maintain branch lane mappings so branches preserve their designated `laneIndex` (anchoring `defaultBranchName` to lane 0).
3. For each commit $c$ at row index $i$:
   - Check if $c.\text{id}$ is in `activeLanes`:
     - If found at lane $k$, set `nodeLane = k`. If $c.\text{id}$ also appears at other lanes $k' > k$ (child branches merging into $c$), record incoming join curves from $k' \to k$ and free lane $k'$.
     - If not found (new branch head), allocate first available lane (or branch's `laneIndex`) as `nodeLane = k`.
   - Determine `nodeType`: `head` if row is a branch head or first commit, `merge` if `c.isMerge`, `root` if `c.parentId == null`, else `normal`.
   - Record pass-through vertical segments for other active lanes `!= k`.
   - Advance `activeLanes`:
     - If `c.parentId != null`: if already tracked at lane $p$, record outgoing curve $k \to p$ and free lane $k$; otherwise `activeLanes[k] = c.parentId`. If `c.parentId == null`, `activeLanes[k] = null`.
     - If `c.mergeParentId != null`: if already tracked at lane $m$, record outgoing curve $k \to m$; otherwise allocate lane $m$, set `activeLanes[m] = c.mergeParentId`, and record outgoing curve $k \to m$.
4. Return `List<GraphRowLayout>`.

- [ ] **Step 4: Run engine tests to verify they pass**

Run: `cd app && flutter test test/features/recipes/domain/graph/commit_graph_layout_engine_test.dart`
Expected: ALL PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/domain/graph/commit_graph_layout_engine.dart app/test/features/recipes/domain/graph/commit_graph_layout_engine_test.dart
git commit -m "feat(recipes): implement deterministic O(N) CommitGraphLayoutEngine"
```

---

### Task 4: Row-Scoped `CommitGraphRailPainter` (`CustomPainter`)

**Files:**
- Create: `app/lib/features/recipes/presentation/history/widgets/commit_graph_rail_painter.dart`
- Create: `app/test/features/recipes/presentation/history/widgets/commit_graph_rail_painter_test.dart`

**Interfaces:**
- Produces:
  - `class CommitGraphRailPainter extends CustomPainter`:
    - `final GraphRowLayout rowLayout`
    - `final List<Color> lanes`
    - `final double laneWidth = 18.0`
    - `final double strokeWidth = 2.5`
- Consumes:
  - `GraphRowLayout`, `GraphEdgeSegment`, `GraphNodeType`.

- [ ] **Step 1: Write widget test for `CommitGraphRailPainter`**

In `app/test/features/recipes/presentation/history/widgets/commit_graph_rail_painter_test.dart`:
1. Renders straight lines for pass-through lanes.
2. Renders head commit with outer ring (`r = 7.0`) and inner dot (`r = 3.5`).
3. Renders merge commit with double ring.
4. Renders cubic Bézier curve (`Path.cubicTo`) for curves between lanes.
5. Verifies `shouldRepaint` returns false when `rowLayout` and `lanes` are identical.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app && flutter test test/features/recipes/presentation/history/widgets/commit_graph_rail_painter_test.dart`
Expected: FAIL (painter does not exist).

- [ ] **Step 3: Implement `CommitGraphRailPainter` in `commit_graph_rail_painter.dart`**

1. Define `CommitGraphRailPainter` extending `CustomPainter`.
2. Compute `xForLane(int lane) = 12.0 + lane * laneWidth`.
3. Paint edges:
   - For vertical edges (`fromLane == toLane`): draw straight line from start Y to end Y with `StrokeCap.round`.
   - For curve edges (`fromLane != toLane`): construct `Path()`, `moveTo(x1, y1)`, `cubicTo(x1, (y1 + y2) / 2, x2, (y1 + y2) / 2, x2, y2)`, and paint with `Paint()..style = PaintingStyle.stroke..strokeWidth = strokeWidth..color = lanes[colorIndex % lanes.length]..strokeCap = StrokeCap.round`.
4. Paint node at `(xForLane(nodeLane), size.height / 2)`:
   - Head: outer stroke ring (`r = 7.0`) + filled inner dot (`r = 3.5`).
   - Merge: outer ring (`r = 6.0`) + inner ring (`r = 3.5`).
   - Normal / Root: solid filled circle (`r = 6.0`) or solid circle with inner white dot.
5. Implement `shouldRepaint` checking equality of `rowLayout` and `lanes`.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app && flutter test test/features/recipes/presentation/history/widgets/commit_graph_rail_painter_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/history/widgets/commit_graph_rail_painter.dart app/test/features/recipes/presentation/history/widgets/commit_graph_rail_painter_test.dart
git commit -m "feat(recipes): implement row-scoped CommitGraphRailPainter CustomPainter"
```

---

### Task 5: `TimelineCommitRow` Widget

**Files:**
- Create: `app/lib/features/recipes/presentation/history/widgets/timeline_commit_row.dart`
- Create: `app/test/features/recipes/presentation/history/widgets/timeline_commit_row_test.dart`

**Interfaces:**
- Produces:
  - `class TimelineCommitRow extends StatelessWidget`:
    - `final CommitSummaryItem commit`
    - `final GraphRowLayout rowLayout`
    - `final List<BranchView> branchPills`
    - `final bool isSelected`
    - `final bool isOwner`
    - `final VoidCallback? onTap`
    - `final VoidCallback? onBranchFromHere`
- Consumes:
  - `CommitGraphRailPainter`, `BranchPill`, `CommitHash`, `BrandAssets.iconBranch`, `context.tokens.lanes`.

- [ ] **Step 1: Write widget test for `TimelineCommitRow`**

In `app/test/features/recipes/presentation/history/widgets/timeline_commit_row_test.dart`:
1. Renders rail painter inside `RepaintBoundary` on the left.
2. Displays headline ("Increase Guanciale to 150g") in `titleMedium` bold.
3. Displays italic tasting note preview ("Why: Whole egg made sauce too set...") when `tastingNote != null`.
4. Displays `CommitHash`, author handle, and associated `BranchPill`s.
5. Displays "Branch from here" button when `isOwner == true` and fires `onBranchFromHere`.
6. Provides accessible `Semantics` label announcing commit details.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app && flutter test test/features/recipes/presentation/history/widgets/timeline_commit_row_test.dart`
Expected: FAIL (`TimelineCommitRow` does not exist).

- [ ] **Step 3: Implement `TimelineCommitRow` in `timeline_commit_row.dart`**

1. Create `TimelineCommitRow`:
   - Left: `SizedBox(width: (rowLayout.maxActiveLanes.clamp(1, 10) * 18.0 + 24.0), child: RepaintBoundary(child: CustomPaint(painter: CommitGraphRailPainter(...))))`.
   - Right: Expanded column containing:
     - Headline text with `FontWeight.w600`.
     - Tasting note italic preview with subtle flask/note icon and `Ink 60` muted color.
     - Metadata row: `CommitHash(hash: commit.hash)`, `@${commit.authorHandle}`, relative time, and `BranchPill`s pointing to this commit ID/hash.
     - Trailing: if `isOwner`, a compact icon button with `BrandAssets.iconBranch` and tooltip `l10n.actionBranchFromHere`.
   - InkWell wrapper with `isSelected` background accent (`surfaceContainerHighest`) when active in two-pane mode.
   - Wrap with `Semantics` node.

- [ ] **Step 4: Run test to verify it passes**

Run: `cd app && flutter test test/features/recipes/presentation/history/widgets/timeline_commit_row_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/history/widgets/timeline_commit_row.dart app/test/features/recipes/presentation/history/widgets/timeline_commit_row_test.dart
git commit -m "feat(recipes): implement TimelineCommitRow widget with rail painter and tasting note preview"
```

---

### Task 6: `RecipeHistoryController` (`@riverpod` AsyncNotifier)

**Files:**
- Create: `app/lib/features/recipes/presentation/history/recipe_history_controller.dart`
- Create: `app/test/features/recipes/presentation/history/recipe_history_controller_test.dart`

**Interfaces:**
- Produces:
  - `class RecipeHistoryState`:
    - `final List<CommitSummaryItem> commits`
    - `final List<BranchView> branches`
    - `final List<GraphRowLayout> layouts`
    - `final String? activeBranch`
    - `final bool firstParentOnly`
    - `final String? selectedCommitHash`
    - `final String? nextCursor`
    - `final bool hasMore`
    - `final bool isLoadingMore`
  - `@riverpod class RecipeHistoryController extends _$RecipeHistoryController`:
    - `Future<RecipeHistoryState> build(String owner, String slug)`
    - `Future<void> filterByBranch(String? branch)`
    - `Future<void> toggleFirstParentOnly()`
    - `void selectCommit(String? hash)`
    - `Future<void> loadMore()`
- Consumes:
  - `CommitsRepository.getRecipeHistory`, `CommitGraphLayoutEngine`.

- [ ] **Step 1: Write unit tests for `RecipeHistoryController`**

In `app/test/features/recipes/presentation/history/recipe_history_controller_test.dart`:
1. Initial fetch loads commits, branches, and computes `GraphRowLayout` list.
2. Filtering by branch passes `branch` query parameter to repository and updates state.
3. Toggling `firstParentOnly` reloads with first-parent filter and updates layout.
4. Cursor pagination (`loadMore`) appends commits and recomputes layouts.
5. `selectCommit` updates `selectedCommitHash`.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app && flutter test test/features/recipes/presentation/history/recipe_history_controller_test.dart`
Expected: FAIL (controller does not exist).

- [ ] **Step 3: Implement `RecipeHistoryController` and state**

1. Create `RecipeHistoryState` with `@freezed`.
2. Implement `@riverpod class RecipeHistoryController` extending `_$RecipeHistoryController`.
3. In `build(owner, slug)`:
   - Call `CommitsRepository.getRecipeHistory(ownerHandle: owner, recipeSlug: slug)`.
   - Pass commits and branches to `CommitGraphLayoutEngine.computeLayout`.
   - Default `selectedCommitHash` to the first commit's hash.
4. Implement `filterByBranch`, `toggleFirstParentOnly`, `loadMore`, `selectCommit`.
5. Run `dart run build_runner build --delete-conflicting-outputs`.

- [ ] **Step 4: Run unit tests to verify they pass**

Run: `cd app && flutter test test/features/recipes/presentation/history/recipe_history_controller_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/history/recipe_history_controller.dart app/lib/features/recipes/presentation/history/recipe_history_controller.g.dart app/lib/features/recipes/presentation/history/recipe_history_controller.freezed.dart app/test/features/recipes/presentation/history/recipe_history_controller_test.dart
git commit -m "feat(recipes): implement RecipeHistoryController with branch filter and pagination"
```

---

### Task 7: `RecipeHistoryScreen` & App Router Integration

**Files:**
- Create: `app/lib/features/recipes/presentation/history/recipe_history_screen.dart`
- Modify: `app/lib/core/routing/app_router.dart`
- Delete: `app/lib/features/recipes/presentation/recipe_history_placeholder_screen.dart`
- Create: `app/test/features/recipes/presentation/history/recipe_history_screen_test.dart`
- Modify: `app/test/core/routing/app_router_test.dart`
- Modify: `app/test/core/routing/placeholder_screens_test.dart`

**Interfaces:**
- Produces:
  - `class RecipeHistoryScreen extends ConsumerWidget`:
    - `final String owner`
    - `final String slug`
    - `final String? initialBranch`
- Consumes:
  - `RecipeHistoryController`, `TwoPaneLayout`, `TimelineCommitRow`, `VariantSwitcherSheet`, `showCreateVariantSheet`, `CommitDetailController`, `CulinaryVisualDiffCard`, `TastingNoteCallout`.

- [ ] **Step 1: Write widget tests for `RecipeHistoryScreen`**

In `app/test/features/recipes/presentation/history/recipe_history_screen_test.dart`:
1. Renders top filter bar with Active Variant pill and *Main line only* chip.
2. Toggling *Main line only* triggers `controller.toggleFirstParentOnly()`.
3. Tapping Variant pill opens `VariantSwitcherSheet`.
4. On compact viewport (`390x844`), tapping a commit row navigates to `/:owner/:slug/commits/:hash`.
5. On expanded viewport (`1280x800`), screen renders `TwoPaneLayout`: left pane shows timeline list (`420 px`), right pane shows selected commit's details and `CulinaryVisualDiffCard`.
6. Tapping "Branch from here" opens `showCreateVariantSheet`.

- [ ] **Step 2: Run test to verify it fails**

Run: `cd app && flutter test test/features/recipes/presentation/history/recipe_history_screen_test.dart`
Expected: FAIL (`RecipeHistoryScreen` does not exist).

- [ ] **Step 3: Implement `RecipeHistoryScreen` and update `app_router.dart`**

1. Build `RecipeHistoryScreen`:
   - Top filter bar:
     - Variant filter pill (`All variants` or `⎇ <branch>`) that calls `showVariantSwitcher`.
     - Filter chip for `firstParentOnly` (*Main line only*).
   - Responsive layout using `LayoutBuilder` / `WindowSize`:
     - Compact / Medium: `ListView.builder` with `TimelineCommitRow` items. Tapping row calls `context.go('/$owner/$slug/commits/${commit.hash}')`.
     - Expanded: `TwoPaneLayout(primaryWidth: 420.0, primary: ListView.builder(...), secondary: _CommitInspectionDetailPane(owner, slug, selectedHash))`.
   - Wire `showCreateVariantSheet` on "Branch from here" tap.
2. Update `app_router.dart` to use `RecipeHistoryScreen` instead of `RecipeHistoryPlaceholderScreen`.
3. Update routing tests in `app/test/core/routing/app_router_test.dart` and `placeholder_screens_test.dart`.

- [ ] **Step 4: Run screen and router tests to verify they pass**

Run: `cd app && flutter test test/features/recipes/presentation/history/recipe_history_screen_test.dart test/core/routing/app_router_test.dart`
Expected: ALL PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/features/recipes/presentation/history/recipe_history_screen.dart app/lib/core/routing/app_router.dart app/test/features/recipes/presentation/history/recipe_history_screen_test.dart app/test/core/routing/app_router_test.dart app/test/core/routing/placeholder_screens_test.dart
git commit -m "feat(recipes): implement responsive RecipeHistoryScreen and wire in app router"
```

---

### Task 8: 1,000-Commit Scrolling Performance Stress Test

**Files:**
- Create: `app/test/features/recipes/presentation/history/history_graph_performance_test.dart`

**Interfaces:**
- Produces:
  - Benchmark test generating a synthetic 1,000-commit DAG with 4 active branches.
  - Verifies `ListView.builder` flinging and row-scoped painting without frame build exceptions.

- [ ] **Step 1: Write performance stress test**

In `app/test/features/recipes/presentation/history/history_graph_performance_test.dart`:
1. Generate synthetic DAG: 1,000 commits, 4 branches (`main`, `exp/spicy`, `exp/vegan`, `exp/fast`), with forks and diamond merges.
2. Verify `CommitGraphLayoutEngine.computeLayout` completes in under 50 ms for 1,000 commits ($O(N \times L)$).
3. Pump `RecipeHistoryScreen` in test environment with 1,000 commits.
4. Fling `ListView` by `5,000 px` using `tester.fling(find.byType(ListView), const Offset(0, -5000), 2000)`.
5. Verify zero exceptions, pumpAndSettle succeeds, and only visible rows are instantiated and painted.

- [ ] **Step 2: Run performance test**

Run: `cd app && flutter test test/features/recipes/presentation/history/history_graph_performance_test.dart`
Expected: PASS.

- [ ] **Step 3: Commit**

```bash
git add app/test/features/recipes/presentation/history/history_graph_performance_test.dart
git commit -m "test(recipes): add 1,000-commit scrolling performance stress test"
```

---

### Task 9: Golden Tests & Widgetbook Use Case

**Files:**
- Create: `app/test/goldens/features/recipes/recipe_history_graph_golden_test.dart`
- Create: `app/widgetbook/lib/features/recipes/recipe_history_graph_use_case.dart`
- Modify: `app/widgetbook/lib/main.directories.g.dart`

**Interfaces:**
- Produces:
  - Alchemist golden tests for multi-lane history graph in compact (`390px`) and expanded (`1280px`) in light and dark themes.
  - Widgetbook use case showcasing Carbonara 3-branch DAG, diamond merge, and 1,000-commit stress test.

- [ ] **Step 1: Implement Widgetbook use case**

In `app/widgetbook/lib/features/recipes/recipe_history_graph_use_case.dart`:
- Use case 1: Carbonara 3-branch DAG (`main`, `exp/more-pepper`, `exp/grana-padano-40`).
- Use case 2: Diamond merge DAG.
- Use case 3: 1,000-commit scrollable history DAG.
Run `cd app/widgetbook && dart run build_runner build --delete-conflicting-outputs`.

- [ ] **Step 2: Implement golden tests**

In `app/test/goldens/features/recipes/recipe_history_graph_golden_test.dart`:
- Render `RecipeHistoryScreen` with Carbonara 3-branch DAG on compact (`390x844`) light/dark.
- Render `RecipeHistoryScreen` on expanded (`1280x800`) light/dark with two-pane selection.

- [ ] **Step 3: Generate and verify goldens**

Run: `cd app && flutter test test/goldens/features/recipes/recipe_history_graph_golden_test.dart --update-goldens`
Expected: Golden images generated and verified.

- [ ] **Step 4: Commit**

```bash
git add app/widgetbook/lib/features/recipes/recipe_history_graph_use_case.dart app/widgetbook/lib/main.directories.g.dart app/test/goldens/features/recipes/recipe_history_graph_golden_test.dart app/test/goldens/features/recipes/goldens/
git commit -m "feat(widgetbook, goldens): add history graph use cases and golden tests"
```

---

### Task 10: End-to-End Verification & Formatting

**Files:**
- Entire repository

- [ ] **Step 1: Run format and static analysis**

```powershell
cd app
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test
flutter analyze
```
Expected: Zero analyzer issues, formatted code.

- [ ] **Step 2: Run all unit and widget tests**

```powershell
cd app
flutter test --exclude-tags golden
```
Expected: All tests pass.

- [ ] **Step 3: Run golden tests**

```powershell
cd app
flutter test --tags golden
```
Expected: All golden tests pass.

- [ ] **Step 4: Update task documentation checklist**

Update `docs/tasks/phase-4/06-history-graph-and-timeline.md` marking task deliverables complete.

- [ ] **Step 5: Commit**

```bash
git add docs/tasks/phase-4/06-history-graph-and-timeline.md
git commit -m "docs(tasks): mark Task 06 history graph and timeline complete"
```
