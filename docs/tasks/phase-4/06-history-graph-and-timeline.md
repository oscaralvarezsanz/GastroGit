# Task 06 — Multi-Lane History Graph (`CustomPainter` DAG Layout & Timeline Screen)

- **Phase:** Phase 4 — MVP Features in the App
- **Area:** `app/lib/features/recipes/presentation/history`, `app/lib/design_system/domain/graph`
- **Decision Record:** [ADR-013](../../decisions/013-commit-graph-history-and-lca.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-017](../../decisions/017-brand-identity-and-design-system.md), [ADR-019](../../decisions/019-phase-4-mvp-app-ux.md)
- **Depends On:** [Task 01](01-culinary-domain-services-and-repositories.md), [Task 03](03-recipe-and-commit-view.md), [Task 04](04-branches-and-variants.md)
- **Suggested Branch:** `feat/app-history-graph`

---

## 1. Objective

Replace `RecipeHistoryPlaceholderScreen` (`/:owner/:slug/history`) with the interactive **Recipe Timeline & Multi-Lane Commit Graph**:
1. **Pure-Dart Deterministic Graph Layout Engine (`CommitGraphLayoutEngine`):**
   - Assigns each commit row a lane column (`0..K`), node type (`normal`, `head`, `merge`, `root`), and smooth Bézier / vertical connector segments (`GraphEdgeSegment`) for both `parentId` (first parent) and `mergeParentId` (second parent) across branches.
2. **`CommitGraphRailPainter` (`CustomPainter`):**
   - Renders the multi-lane DAG alongside each commit row using the 6 WCAG-verified cycling branch lane colours from `context.tokens.lanes` ([ADR-017 §3](../../decisions/017-brand-identity-and-design-system.md): Tomato, Basil, Saffron Deep, Plum, Ocean, Paprika).
   - Built with `RepaintBoundary` per row inside `ListView.builder` so a history of **1,000 commits scrolls at 60 fps** (`PROJECT_PLAN.md` §6 R2).
3. **Culinary Timeline Rows (`TimelineCommitRow`):**
   - Displays the parsed **What changed?** headline, an inline italic **Why / Tasting Note** preview when present, `CommitHash`, author, relative timestamp, and all `BranchPill`s pointing to that commit.
4. **Responsive Master-Detail Inspection (`TwoPaneLayout`):**
   - On `compact` / `medium`: tapping a commit node navigates to `CommitDetailScreen` (`/:owner/:slug/commits/:hash`, Task 03).
   - On `expanded` (`>= 1024`): uses `TwoPaneLayout` with the Multi-Lane Timeline on the left (`420 px`) and the selected commit's full details + **`CulinaryVisualDiffCard`** + **"Start a Variant from here"** button on the right pane.

---

## 2. Constraints

1. **Performance Target (`PROJECT_PLAN.md` §6 R2):**
   - Never paint all 1,000 commits on a single giant `Canvas`. Compute row geometry (`GraphRowLayout`) in $O(N)$ as a lightweight list and paint each row's slice with a row-scoped `CustomPainter` inside `ListView.builder` so only visible rows are painted.
2. **Accessibility & Contrast (ADR-017 §3):**
   - Lane lines use `context.tokens.lanes` (`>= 3:1` against Paper and Cast Iron).
   - Colour is never the sole indicator: every branch head row displays its named `BranchPill`, and each row's semantics label announces commit headline, tasting note (if any), short hash, author, branch names, and whether it is a merge commit.
3. **Filter Controls:**
   - Top bar includes the **Variant filter chip** (All / specific branch via `?branch=`) and a **"Main line only (`firstParentOnly`)"** toggle chip for cooks who want a simple linear timeline without side-branch merges.

---

## 3. Files to Create / Modify

```text
app/lib/features/recipes/
├── domain/graph/
│   ├── commit_graph_layout_models.dart              # @freezed GraphRowLayout, GraphEdgeSegment, GraphNodeType
│   └── commit_graph_layout_engine.dart              # pure O(N) lane assignment & edge builder for parentId + mergeParentId
└── presentation/history/
    ├── recipe_history_controller.dart               # @riverpod AsyncNotifier with branch filter, firstParentOnly & cursor pagination
    ├── recipe_history_screen.dart                   # replaces RecipeHistoryPlaceholderScreen (supports TwoPaneLayout on expanded)
    └── widgets/
        ├── commit_graph_rail_painter.dart           # row-scoped CustomPainter for vertical lines, fork/merge S-curves & commit dots
        └── timeline_commit_row.dart                 # combines CommitGraphRailPainter + headline + TastingNote preview + BranchPills

app/lib/core/routing/app_router.dart                 # wire RecipeHistoryScreen
app/widgetbook/lib/features/recipes/
└── recipe_history_graph_use_case.dart               # showcases Carbonara 3-branch DAG + diamond merge + 1,000-commit stress test
app/test/features/recipes/
├── domain/graph/
│   └── commit_graph_layout_engine_test.dart
└── presentation/history/
    ├── recipe_history_screen_test.dart
    └── history_graph_performance_test.dart          # pumps 1,000 commits in ListView.builder and verifies smooth scrolling
app/test/goldens/features/recipes/
└── recipe_history_graph_golden_test.dart
```

---

## 4. Detailed Specifications

### 4.1 `CommitGraphLayoutEngine`
- Input: `List<CommitSummaryItem> commits` (in topological/reverse-chronological order as returned by `GET .../history`) + `List<BranchView> branches` + `String? defaultBranchId`.
- Algorithm ($O(N \times L)$ where $L$ is active lanes):
  1. Maintain `List<String?> activeLanes` tracking which commit ID each vertical lane is currently seeking downward toward the root.
  2. Pre-seed lane `0` with the default branch (`main`) head commit if present so the Original Recipe (`main`) stays anchored on lane `0` (Tomato).
  3. For each commit $c$ at row index $i$:
     - Find if $c.\text{id}$ is already expected in `activeLanes`:
       - If found at lane $k$, place node at `nodeLane = k`. If $c.\text{id}$ also appears in other lanes $k' > k$ (because multiple child branches branched off $c$), record incoming fork-join curves from $k' \to k$ and free lane $k'$.
       - If not found (e.g. a new branch head), allocate the first free lane (or append a new lane) as `nodeLane = k`.
     - Record pass-through vertical segments for all other active lanes `!= k`.
     - Advance `activeLanes`:
       - Replace `activeLanes[k]` with `c.parentId` (or `null` if $c$ is the root commit).
       - If `c.mergeParentId != null`, if `c.mergeParentId` is already in `activeLanes` at $m$, record outgoing merge curve $k \to m$; otherwise allocate a lane $m$ for `c.mergeParentId` and record outgoing merge curve $k \to m$.
  4. Output `List<GraphRowLayout>` where each row knows `nodeLane`, `nodeColorIndex`, `isHead`, `isMerge`, `isRoot`, `passThroughLanes`, `incomingCurves`, and `outgoingCurves`.

### 4.2 `CommitGraphRailPainter` (`CustomPainter`)
- Lane spacing: `laneWidth = 18.0`, `strokeWidth = 2.5`, node radius `6.0` (head: outer ring `r = 7.0` + inner dot `r = 3.5`; merge: double ring).
- Curves between lane $x_1$ and lane $x_2$ use cubic Bézier `Path.cubicTo(x1, midY, x2, midY, x2, endY)` with `StrokeCap.round`.
- Wrapped in `RepaintBoundary` with proper `shouldRepaint(covariant CommitGraphRailPainter oldDelegate)` comparing `rowLayout` and `lanes` palette.

### 4.3 `RecipeHistoryScreen` (`/:owner/:slug/history`)
- Top filter bar:
  - Active Variant pill (`All variants` or `⎇ <branch>`), tapping opens `VariantSwitcherSheet`.
  - Toggle chip: *Main line only* (`firstParentOnly`).
- Each `TimelineCommitRow` renders:
  - Left: `CustomPaint(painter: CommitGraphRailPainter(...))` sized to `(maxActiveLanes * 18.0 + 16.0)`.
  - Right:
    - `commit.headline` (`titleMedium` bold).
    - If `commit.tastingNote != null`: a compact 1-line italic preview `"Why: <tastingNote>"` in `onSurfaceVariant` with a small tasting-note icon.
    - Meta row: `CommitHash(hash: commit.hash)`, `@author`, relative time, and `BranchPill`s pointing to this commit.
    - Trailing action for recipe owner: *"Branch from here"* icon button (`BrandAssets.iconBranch`) that opens `showCreateVariantSheet(sourceCommitId: commit.id)`.
- On `expanded` (`>= 1024`):
  - Renders `TwoPaneLayout`:
    - Primary pane (`420 px`): the scrollable `TimelineCommitRow` list.
    - Secondary pane: the selected commit's `CommitDetailView` (including the **`TastingNoteCallout`** and **`CulinaryVisualDiffCard`** comparing against its parent commit!).

---

## 5. Required Tests

1. **`commit_graph_layout_engine_test`:**
   - Carbonara 4-commit DAG (`c1` root on `main`, `c2` on `main`, `c3` on `exp/more-pepper` from `c1`, `c4` on `exp/grana-padano-40` from `c2`):
     - `main` commits (`c2`, `c1`) stay on lane `0`.
     - `c3` and `c4` are assigned distinct lanes (`1` and `2`) with outgoing fork curves joining `c1` and `c2` respectively.
   - Diamond merge DAG (`c1` → `c2` & `c3` → merge commit `c4` with `parentId = c2, mergeParentId = c3`):
     - `c4` is marked `isMerge: true` and produces two outgoing parent edges (`lane 0` to `c2` and curve to `c3` on `lane 1`).
2. **`recipe_history_screen_test`:**
   - Renders Carbonara commits, tasting note previews, and `BranchPill`s (`main`, `exp/more-pepper`, `exp/grana-padano-40`).
   - Toggling *Main line only* reloads with `firstParentOnly: true`.
   - On compact viewport (`390×844`), tapping a row navigates to `/oscar/carbonara-clasica/commits/<hash>`.
   - On expanded viewport (`1280×800`), tapping a row displays the commit's `CulinaryVisualDiffCard` and snapshot in the right-hand detail pane.
3. **`history_graph_performance_test`:**
   - Generates a synthetic 1,000-commit DAG with 4 active branches, pumps `RecipeHistoryScreen`, flings the `ListView` by `5000 px`, and verifies zero frame-build exceptions and that only visible row painters execute.
4. **Goldens (`recipe_history_graph_golden_test`):**
   - Carbonara 3-branch DAG + merge node in compact (`390 px`) and expanded two-pane (`1280 px`) in light + dark.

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

- [x] `/oscar/carbonara-clasica/history` renders the multi-lane commit graph smoothly on iOS, Android, and Web.
