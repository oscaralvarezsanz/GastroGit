# ADR-019: Phase 4 MVP app features UX — "Kitchen First, Git Under the Hood"

- **Status:** Accepted
- **Date:** 2026-10-31
- **Gate:** G4 (UX)
- **Feature / Phase:** Phase 4 – MVP Features in the App

## Context

Phase 3 established the brand identity ("kitchen meets terminal", warm editorial — [ADR-017](017-brand-identity-and-design-system.md)), design system, domain components (`IngredientRow`, `QuantityChip`, `StepCard`, `CommitNode`, `BranchPill`, `CommitHash`, `RecipeAddress`, `ChefChip`, `VisibilityBadge`), and app shell ([ADR-018](018-flutter-app-shell-architecture.md): routing, auth, settings, generated OpenAPI client, offline cache).

Phase 4 implements the six MVP user journeys on top of the Phase 2 REST API ([ADR-016](016-rest-api-contract-and-error-handling.md)):
1. Explore & My Recipes
2. Recipe View (branch head & historical commit view)
3. Recipe Editor & Commit Composer
4. History Graph
5. Branches (Variants)
6. Profile

We must ensure that GastroGit retains genuine version-control power (immutable content-addressed commits, branches, DAG history, optimistic locking) while remaining immediately intuitive and welcoming to home cooks and chefs who have **zero knowledge of Git**. At the same time, all Phase 4 features must work against the existing Phase 2 backend and `/api/openapi.yaml` contract without introducing breaking backend schema or endpoint changes.

## Decision

### 1. Core UX Principle: "Kitchen First, Git Under the Hood" (Dual-Layer Vocabulary)

Every screen presents **human, culinary-first language** as the primary label and action, while surfacing the underlying Git primitives as quiet, monospace margin notes (`tokens.mono`) for users who appreciate or rely on them:

| Git Primitive | Primary Culinary UI Term (en / es) | Secondary Git Margin Note |
| --- | --- | --- |
| Repository | **Recipe** / **Receta** (*"New recipe"*, *"My recipes"*) | `owner/recipe-slug` (`RecipeAddress`) |
| Commit | **Iteration** / **Iteración** (*"Record iteration"*, *"Initial recipe"*) | 7-char `CommitHash` (`a3f8a80`, tap to copy full 64-char hash) |
| Branch | **Variant** / **Variante** (*"Original (`main`)"*, *"Start a variant"*) | `BranchPill` (`⎇ exp/more-pepper`) |
| History DAG | **Recipe Timeline** / **Evolución de la receta** | Multi-lane commit graph (`CustomPainter`) |
| Diff | **Culinary Changes** / **Cambios culinarios** | Ingredient Shift Chips + Technique Delta Badges |
| `409 NON_FAST_FORWARD` | **"This recipe was updated while you were cooking"** | One-tap recovery (*"Save as a new Variant"* or *"Review against latest version"*) |

### 2. The Culinary "Visual Diff" Card (Client-Side Staging & Commit Inspection)

Rather than showing software-style red/green text lines (`+ 50g guanciale`, `- 2 eggs`), changes between a working (or selected) `RecipeSnapshot` and its parent `RecipeSnapshot` are computed in pure Dart (`CulinarySnapshotComparator`) and rendered as a **Culinary Visual Diff Card**:

1. **Ingredient Shift Chips:**
   - Matches ingredients by deterministic `IngredientSlug` ([ADR-007](007-ingredients-identity-and-model.md)).
   - **Quantity shifts:** e.g. `+ Guanciale: 100 g → 150 g (+50%)` (Basil `+` for increase, Tomato `−` for decrease, paired with preparation note changes if any).
   - **Added / Removed ingredients:** e.g. `+ Grana Padano: 20 g`, `− Whole egg: ×1`.
   - **Swaps / Blends:** When one ingredient is removed (or reduced) and another added in the same edit, highlights the substitution/blend with a Saffron `⇄` badge.
   - Always respects the **red rule** ([ADR-017 §3](017-brand-identity-and-design-system.md)): colour is never the sole indicator; every chip pairs colour with an explicit symbol (`+`, `−`, `⇄`, `🌡`, `⏱`).
2. **Technique Delta Highlights:**
   - Matches steps by stable `StepId` ([ADR-008](008-cooking-steps-and-temperature.md)).
   - Renders inline badge tags above the step instruction for procedural changes:
     - `🌡 Temp Change: 180 °C → 160 °C`
     - `⏱ Timing: 8 min → 10 min`
     - `↕ Reordered: Step 2 → Step 3` or `✎ Instruction refined`
3. **Where it renders in Phase 4:**
   - **Live inside the Commit Composer:** Compares the in-memory working snapshot against the base commit's snapshot in real time as the chef stages their iteration, and blocks no-op commits before calling the API.
   - **On the Historical Commit Detail view (`/:owner/:slug/commits/:hash`):** When viewing a commit that has a `parentId`, the app lazily fetches the parent commit (cached by `DioCacheInterceptor`) and renders the Culinary Visual Diff Card at the top of the commit view.
   - **History Graph list (`/:owner/:slug/history`):** Remains fast and lightweight (`CommitSummaryResponse` items without N+1 snapshot fetches), displaying the commit headline, Tasting Note preview, author, relative time, and `BranchPill`s. Arbitrary cross-branch/cross-fork backend diffs remain in Phase 6 (`PROJECT_PLAN.md` §5).

### 3. Two-Prompt "Tasting Note" Commit Message Convention

Instead of an intimidating Git commit message box, the Commit Composer presents two culinary prompts:
1. **What changed?** *(required headline, e.g. `"Increase Guanciale to 150g and use 4 yolks"`)*
2. **Why? / Tasting Note** *(optional culinary reasoning, e.g. `"Whole egg made the sauce too set last time; 4 yolks gave a glossier emulsion"`)*

**Wire encoding (`TastingNoteMessageCodec`):**
- Because the backend `Commit` domain model normalises whitespace (`\s+` → `" "`) and caps `message` at `500` characters ([ADR-011](011-commit-model-and-merkle-hashing.md)), both prompts are encoded into `Commit.message` using the delimiter `" — Why: "`:
  - With tasting note: `"<whatChanged> — Why: <tastingNote>"` (total ≤ 500 chars).
  - Without tasting note: `"<whatChanged>"`.
- `TastingNoteMessageCodec.parse(String rawMessage)` splits on the first `" — Why: "` into `(headline, tastingNote?)`. Existing single-line seed messages parse cleanly with `tastingNote = null`.
- On the History Graph and Commit Detail screens, `headline` renders as the commit title and `tastingNote` renders inside a warm Parchment/Ember callout card (`Chef's Tasting Note`).

### 4. Connected Step Blocks (`@ingredient` Mentions & `[timer]` / `temp` Tokens)

Instructions are authored and rendered as **Connected Step Blocks** without changing the backend `CookingStep.instruction` string schema:

1. **Dynamic Ingredient Mentions (`@slug`):**
   - Typing `@` or `+` in a step instruction opens an autocomplete chip bar of the recipe's current ingredients (or the user can tap quick-insert ingredient chips below the step input).
   - Mentions are stored in `CookingStep.instruction` as `@<ingredient-slug>` (e.g. `"Crisp the @guanciale in a skillet"`).
   - **Live resolution in Recipe View & Editor:** The step parser resolves `@<slug>` against the snapshot's `ingredients` list and renders an inline pill showing the ingredient's **display name and live (or scaled) quantity**, e.g. `[@Guanciale · 150 g]`. If the chef changes `Guanciale` from `150 g` to `200 g` in the ingredient list (or scales the recipe to `2×`), every step pill referencing `@guanciale` updates automatically.
   - **Ingredient Usage Coverage Detector:** In the Recipe Editor, a compact coverage bar highlights which ingredients are linked in steps and flags any ingredient not yet mentioned in any step (*"1 ingredient not used in any step: Pecorino Romano"*), preventing forgotten ingredients.
2. **Inline Timer (`[10 min]` / `/timer`) & Temperature (`180 °C`) Tokens:**
   - Typing `[8 min]`, `[45 s]`, `[1 h 30 min]` (or using the `/timer` quick chip) in a step instruction automatically populates `CookingStep.durationSeconds` (if not manually overridden) and renders as a Basil timer pill (`⏱ 8 min`) inline in the step text (ready to become an active countdown trigger in Phase 9 Cook Runs).
   - Typing temperatures like `180°C`, `180 °C`, or `350°F` (or using the `+ Temp` quick chip) automatically populates `CookingStep.temperature` and renders as a Saffron temperature pill (`🌡 180 °C`).

### 5. Read-Only Display Scaling & Baker's Percentage Bar in Recipe View

Because `RecipeIngredient.anchor` and `CookingMetadata.servings` are already present in the Phase 1/2 domain and OpenAPI contract ([ADR-007](007-ingredients-identity-and-model.md), [ADR-009](009-recipe-snapshot-and-metadata.md)):
- **Recipe View** includes a non-destructive **Servings & Multiplier bar** (`0.5×`, `1×`, `2×`, or `− / +` servings stepper) that scales `MeasuredQuantity` amounts proportionally in the UI (including inside `@ingredient` step pills!) without mutating the commit. A *"Scaled preview (2×)"* pill makes it explicit when viewing a non-`1×` multiplier.
- When a recipe has an `anchor: true` ingredient measured in mass (`mg`, `g`, `kg`), Recipe View offers a **Baker's % (`⚖️ %`) toggle** that displays each mass ingredient's percentage relative to the anchor ingredient (`100%`).
- Advanced server-side scaling (non-linear spice/salt/yeast curves, scaling by available ingredient weight, and saving a scaled snapshot as a commit) remains in Phase 8 (`PROJECT_PLAN.md` §5).

### 6. Friendly Variant (Branch) Creation & Graceful `NON_FAST_FORWARD` Recovery

1. **Creating a Variant (Branch):**
   - Users enter a natural-language experiment description (e.g. *"More Black Pepper"*) or tap a preset chip (*🌶 Spicier*, *🌱 Plant-based*, *⚡ Quick weeknight*, *🧀 Extra rich*).
   - The form live-generates a valid `BranchName` slug (`exp/more-black-pepper`, matching `^[a-z0-9]+(-[a-z0-9]+)*(/[a-z0-9]+(-[a-z0-9]+)*)*$` from [ADR-012](012-branch-model-and-fast-forward-rules.md)), with an optional toggle to edit the raw branch ref directly.
2. **Graceful `409 NON_FAST_FORWARD` Recovery:**
   - If `POST .../commits` returns `NonFastForwardFailure`, the editor never discards the chef's draft snapshot or tasting note.
   - Instead, it opens a **Conflict Recovery Sheet/Dialog** explaining: *"This recipe was updated while you were cooking."* with two one-tap choices:
     1. **Save my tweaks as a new Variant (Recommended):** Creates a new branch `exp/<auto-slug>` from the original `expectedHeadCommitId` and commits the draft snapshot onto that branch immediately.
     2. **Review against latest version:** Fetches the latest branch head, updates `expectedHeadCommitId`, and refreshes the **Culinary Visual Diff Card** so the chef can review their snapshot against the newest head before committing.

## Alternatives considered

- **Line-based unified or side-by-side text diff in Phase 4:** Rejected because raw `+`/`-` text lines feel like a software IDE rather than a kitchen tool.
- **Fetching full snapshots for every node in the History Graph list:** Rejected because `GET .../history` returns lightweight summaries; fetching N snapshots on list load would cause N+1 requests. Showing the Culinary Visual Diff in the Commit Composer and on the selected Commit Detail view achieves the exact UX with at most 1 cached parent fetch.
- **Changing the backend `Commit` or `CookingStep` schema in Phase 4:** Rejected because `"<what> — Why: <why>"` in `Commit.message` and `@slug` / `[10 min]` tokens in `CookingStep.instruction` are 100% compatible with the Phase 1/2 backend invariants and `/api/openapi.yaml` contract.

## Consequences

- Phase 4 delivers a cohesive, differentiated culinary version-control experience on iOS, Android, and Web without touching backend code.
- Phase 4 is decomposed into 8 self-contained, testable task specifications in `docs/tasks/phase-4/`.
- Phase 6 (Semantic Diff & Forks), Phase 8 (Scaling), and Phase 9 (Cook Runs) can build directly on the `CulinarySnapshotComparator`, `@ingredient` mention parser, and display scaling foundations introduced here.
