# GastroGit Frontend (`app`)

> **GastroGit** — version control for recipes.  
> Concept: **"Kitchen meets terminal", warm editorial.**  
> Philosophy: **"Kitchen First, Git Under the Hood"** ([ADR-017](../../docs/decisions/017-brand-identity-and-design-system.md), [ADR-018](../../docs/decisions/018-flutter-app-shell-architecture.md), [ADR-019](../../docs/decisions/019-phase-4-mvp-app-ux.md)).

---

## Table of Contents

- [1. Architectural Overview](#1-architectural-overview)
  - [Core Principles](#core-principles)
  - [Dual-Layer Vocabulary ("Kitchen First, Git Under the Hood")](#dual-layer-vocabulary-kitchen-first-git-under-the-hood)
  - [High-Level Data Flow](#high-level-data-flow)
- [2. Project Structure & Layer Responsibilities](#2-project-structure--layer-responsibilities)
  - [Directory Hierarchy](#directory-hierarchy)
  - [Layer Separation & Boundaries](#layer-separation--boundaries)
- [3. Architectural Invariants (Enforced by Automated Tests)](#3-architectural-invariants-enforced-by-automated-tests)
- [4. State Management (Riverpod 2 + Code Generation)](#4-state-management-riverpod-2--code-generation)
- [5. Networking, API Client & Offline Strategy](#5-networking-api-client--offline-strategy)
  - [Contract-First OpenAPI Client](#contract-first-openapi-client)
  - [Interceptor Pipeline](#interceptor-pipeline)
  - [Offline Caching & Resilience](#offline-caching--resilience)
- [6. Error Handling Architecture (`AppFailure`)](#6-error-handling-architecture-appfailure)
- [7. Authentication & Session Management](#7-authentication--session-management)
  - [Platform Storage Strategy (Mobile vs Web)](#platform-storage-strategy-mobile-vs-web)
  - [Session Lifecycle & Guest Browsing](#session-lifecycle--guest-browsing)
- [8. Navigation & Deep Linking (GoRouter)](#8-navigation--deep-linking-gorouter)
  - [Routing Hierarchy & Shell Layout](#routing-hierarchy--shell-layout)
  - [Redirects & Security](#redirects--security)
- [9. Design System & Visual Invariants](#9-design-system--visual-invariants)
  - [Design Tokens](#design-tokens)
  - [The Red Rule](#the-red-rule)
  - [Branch Lane Colours](#branch-lane-colours)
  - [Typography & Monospace Rules](#typography--monospace-rules)
  - [Accessibility Standards (WCAG AA)](#accessibility-standards-wcag-aa)
- [10. Testing Strategy & Quality Pyramid](#10-testing-strategy--quality-pyramid)
- [11. Developer Workflows & CLI Commands](#11-developer-workflows--cli-commands)
  - [Prerequisites](#prerequisites)
  - [Running the App](#running-the-app)
  - [Code Generation & Localisation](#code-generation--localisation)
  - [Running Tests](#running-tests)
  - [Component Catalogue (Widgetbook)](#component-catalogue-widgetbook)

---

## 1. Architectural Overview

### Core Principles

GastroGit's frontend is a multiplatform application built with **Flutter** (supporting iOS, Android, and Web) targeting home cooks, culinary professionals, and curious developers.

1. **Warm Editorial UI:** Designed like a cookbook on cream paper with a developer's precise margin notes. Serif typography (`Fraunces`) and warm culinary tones provide welcoming readability, while clean sans-serif (`Inter`) handles functional controls and metadata.
2. **Feature-First Clean Architecture:** Code is organized by domain feature (`explore`, `recipes`, `auth`, `settings`, `profile`), with strict separation between `presentation`, `domain`, and `data` layers.
3. **Contract-First API Integration:** The OpenAPI 3.0 specification (`/api/openapi.yaml`) is the single source of truth. The Dart client is generated and committed to ensure zero drift.
4. **Resilient Offline-First UX:** Idempotent read operations are transparently cached using a persistent Hive store. The app seamlessly adapts when connectivity drops without crashing or locking the UI.
5. **Enforced Boundary Architecture:** Architectural rules are not mere recommendations—they are enforced by automated test suites executed in CI (`test/architecture/import_rules_test.dart`).

---

### Dual-Layer Vocabulary ("Kitchen First, Git Under the Hood")

Every screen presents **human, culinary-first language** as primary labels and interactive elements, surfacing technical Git concepts as quiet, monospace margin notes (`tokens.mono` / `JetBrains Mono`) for power users ([ADR-019](../../docs/decisions/019-phase-4-mvp-app-ux.md)):

| Git Primitive | Primary Culinary UI Term (en / es) | Secondary Git Margin Note |
| :--- | :--- | :--- |
| **Repository** | **Recipe** / **Receta** (*"New recipe"*, *"My recipes"*) | `owner/recipe-slug` (`RecipeAddress`) |
| **Commit** | **Iteration** / **Iteración** (*"Record iteration"*, *"Initial recipe"*) | 7-char `CommitHash` (`a3f8a80`, tap to copy full 64-char hash) |
| **Branch** | **Variant** / **Variante** (*"Original (`main`)"*, *"Start a variant"*) | `BranchPill` (`⎇ exp/more-pepper`) |
| **History DAG** | **Recipe Timeline** / **Evolución de la receta** | Multi-lane commit graph (`CustomPainter`) |
| **Diff** | **Culinary Changes** / **Cambios culinarios** | Ingredient Shift Chips + Technique Delta Badges |
| **`409 NON_FAST_FORWARD`** | **"This recipe was updated while you were cooking"** | One-tap recovery (*"Save as a new Variant"* or *"Review against latest version"*) |

---

### High-Level Data Flow

```mermaid
flowchart TD
    subgraph Presentation ["Presentation Layer (lib/features/*/presentation)"]
        UI[Widgets / Screens]
        Controller[Riverpod Controllers / Notifiers]
    end

    subgraph Domain ["Domain Layer (lib/features/*/domain)"]
        Models[Immutable Domain Models / Freezed]
        Services[Pure Domain Services & Parsers]
    end

    subgraph Data ["Data Layer (lib/features/*/data)"]
        Repo[Feature Repositories]
        Mapper[DTO Mappers]
    end

    subgraph Core ["Core Infrastructure (lib/core)"]
        DioClient[Dio HTTP Client]
        Cache[Hive Offline Cache Store]
        Interceptors[Auth / Error / Retry Interceptors]
    end

    subgraph External ["External Contract"]
        ApiClient[packages/gastrogit_api]
        Backend[Backend REST API RFC 9457]
    end

    UI -->|Reads state / Triggers actions| Controller
    Controller -->|Calls business logic & repos| Services
    Controller -->|Fetches / Persists via| Repo
    Repo -->|Maps DTOs to/from| Mapper
    Mapper -->|Produces| Models
    Repo -->|Executes requests via| ApiClient
    ApiClient -->|Configured with| DioClient
    DioClient --> Interceptors
    Interceptors --> Cache
    Interceptors -->|HTTP Requests| Backend
```

---

## 2. Project Structure & Layer Responsibilities

### Directory Hierarchy

```text
app/
├── lib/
│   ├── main.dart                               # Environment bootstrap entry point
│   ├── bootstrap.dart                          # Service initialization & ProviderScope setup
│   ├── app.dart                                # GastroGitApp (MaterialApp.router + themes)
│   ├── core/                                   # Cross-cutting foundational infrastructure
│   │   ├── config/                             # AppEnvironment (local, staging, prod defines)
│   │   ├── errors/                             # Sealed AppFailure model & Problem Details mapping
│   │   ├── l10n/                               # ARB localization files & generated classes
│   │   ├── logging/                            # Structured AppLogger
│   │   ├── network/                            # DioProvider, Interceptors, CacheConfig, Connectivity
│   │   ├── preferences/                        # SharedPreferences controller (themeMode, locale)
│   │   ├── routing/                            # GoRouter configuration, AppRoutes, guards, 404
│   │   ├── storage/                            # Secure token storage abstractions
│   │   └── widgets/                            # Generic core UI widgets (EnvRibbon, etc.)
│   ├── design_system/                          # Standalone visual system (ADR-017)
│   │   ├── tokens/                             # Colors, typography, spacing, radius, motion
│   │   ├── theme/                              # GastroTheme light & dark configurations
│   │   ├── components/                         # Foundations (buttons, cards, inputs) & States
│   │   ├── domain/                             # Reusable culinary widgets (IngredientRow, StepCard, etc.)
│   │   └── layout/                             # AdaptiveScaffold, TwoPaneLayout
│   └── features/                               # Domain feature modules (feature-first)
│       ├── auth/                               # Sign-in, sign-up, welcome, session state
│       ├── explore/                            # Public recipe discovery & search
│       ├── profile/                            # Chef profiles, user handles
│       ├── recipes/                            # Recipes, commits, variants, editor, history
│       └── settings/                           # User preferences & account deletion
├── packages/
│   └── gastrogit_api/                          # Generated OpenAPI client (committed)
├── widgetbook/                                 # Isolated UI Component Catalogue app
├── assets/
│   ├── brand/                                  # SVGs for logos, symbols, wordmarks
│   ├── fonts/                                  # Fraunces, Inter, JetBrains Mono
│   ├── icons/                                  # Custom 24px domain glyphs
│   └── illustrations/                          # Vector editorial illustrations
├── env/                                        # JSON configs for --dart-define-from-file
│   ├── local.json
│   ├── staging.json
│   └── prod.json
└── test/                                       # Mirrored unit, widget, golden & architecture tests
    ├── accessibility/                          # Tap target, contrast, 200% scaling, reduce-motion
    ├── architecture/                           # Strict import rules enforcement
    ├── goldens/                                # Visual regression tests (Alchemist)
    ├── helpers/                                # pumpApp, golden test harnesses
    └── integration_smoke/                      # End-to-end critical journey tests
```

---

### Layer Separation & Boundaries

Each feature inside `lib/features/<feature>/` strictly implements three layers:

#### 1. `domain/` (Pure Culinary Logic)
- **Contents:** Immutable business models (`freezed`), value objects, and pure domain services.
- **Rules:**
  - Must remain **framework-agnostic** (pure Dart where possible, zero Flutter widget imports).
  - Contains culinary algorithms:
    - `ConnectedStepParser`: Resolves dynamic `@ingredient` mentions and `[10 min]` / `180°C` tokens in cooking instructions.
    - `CulinarySnapshotComparator`: Computes ingredient shifts, technique deltas, substitutions, and visual diff cards.
    - `DisplayScalingService`: Computes non-destructive servings multipliers and Baker's % (`⚖️ %`) mass ratios.
    - `TastingNoteMessageCodec`: Encodes and parses the Two-Prompt commit message format (`<headline> — Why: <tastingNote>`).
    - `SlugGenerators`: Validates and generates deterministic slugs for ingredients and branch variants (`exp/<slug>`).
  - **Never imports generated OpenAPI DTOs directly.**

#### 2. `data/` (Repositories & Mappers)
- **Contents:** Repositories, DTO mappers (`*DtoMapper`), local data sources.
- **Rules:**
  - Interacts with `packages/gastrogit_api` endpoints.
  - Catches Dio errors and converts RFC 9457 Problem Details into sealed `AppFailure` exceptions.
  - Translates generated DTOs into clean, immutable domain models before exposing them outward.
  - Isolates data storage and network logic from the rest of the application.

#### 3. `presentation/` (State & UI)
- **Contents:** Riverpod controllers (`@riverpod`), screens, and feature-specific widgets.
- **Rules:**
  - Consumes domain models and repositories via Riverpod providers.
  - Handles UI state transitions (`AsyncValue.loading`, `AsyncValue.error`, `AsyncValue.data`).
  - Uses design system components (`design_system/components/`) and domain primitives (`design_system/domain/`).
  - **Never touches `gastrogit_api` DTOs or performs direct HTTP calls.**

---

## 3. Architectural Invariants (Enforced by Automated Tests)

To ensure that the architecture does not degrade over time, strict boundary rules are verified by automated tests in `test/architecture/import_rules_test.dart`:

```mermaid
graph TD
    DS[lib/design_system]
    CoreNet[lib/core/network]
    CoreRoute[lib/core/routing]
    FeatA[lib/features/feature_a]
    FeatBData[lib/features/feature_b/data]
    ApiPkg[package:gastrogit_api]

    DS -.->|FORBIDDEN IMPORT| CoreNet
    DS -.->|FORBIDDEN IMPORT| CoreRoute
    DS -.->|FORBIDDEN IMPORT| FeatA
    FeatA -.->|FORBIDDEN IMPORT| FeatBData
    FeatA -->|Allowed ONLY in data/| ApiPkg
    CoreNet -->|Allowed| ApiPkg
```

### The Three Inviolable Import Rules

1. **Rule 1: Design System Isolation**
   - `lib/design_system` must **NEVER** import `core/network`, `core/routing`, or any `features` (neither package imports nor relative imports).
   - *Rationale:* The design system is a universal UI kit. It must be testable and previewable in Widgetbook completely decoupled from business state and network infrastructure.

2. **Rule 2: Feature Data Isolation**
   - A feature `lib/features/<a>` must **NEVER** import another feature's data layer `lib/features/<b>/data`.
   - *Rationale:* Prevents cross-feature data entanglement. Features communicate solely via domain contracts, shared core services, or public provider interfaces.

3. **Rule 3: OpenAPI DTO Containment**
   - `package:gastrogit_api` may **ONLY** be imported within `lib/core/network` and `lib/features/*/data`.
   - *Rationale:* Presentation widgets and domain models must never be coupled to wire-format DTOs. If the API contract changes, only mappers in the `data` layer are updated.

Run the architectural boundary test at any time:
```powershell
flutter test test/architecture/import_rules_test.dart
```

---

## 4. State Management (Riverpod 2 + Code Generation)

GastroGit uses **Riverpod 2.6+** with annotation-driven code generation (`riverpod_annotation` / `riverpod_generator`).

### State Flow Guidelines

1. **Use `@riverpod` Annotations:**
   Declare controllers and dependencies using `@riverpod` or `@Riverpod(keepAlive: true)`:
   ```dart
   @riverpod
   class RecipeDetailController extends _$RecipeDetailController {
     @override
     FutureOr<RecipeDetail> build(String owner, String slug) async {
       return ref.read(recipesRepositoryProvider).getRecipe(owner: owner, slug: slug);
     }
   }
   ```

2. **Handle `AsyncValue` in Presentation:**
   Always use pattern matching (`when` / `maybeWhen`) to guarantee comprehensive UI state coverage (Loading, Error, Data):
   ```dart
   final recipeState = ref.watch(recipeDetailControllerProvider(owner, slug));

   return recipeState.when(
     loading: () => const GgLoadingIndicator(),
     error: (error, _) => GgErrorState(
       message: error is AppFailure ? error.message(context.l10n) : context.l10n.errorGeneric,
       onRetry: () => ref.invalidate(recipeDetailControllerProvider(owner, slug)),
     ),
     data: (recipe) => RecipeViewBody(recipe: recipe),
   );
   ```

3. **Immutable Controller State:**
   Controller state objects must be defined with `@freezed` unions and have copy/clone mechanics. Mutable state properties are strictly prohibited.

---

## 5. Networking, API Client & Offline Strategy

### Contract-First OpenAPI Client

The network client is automatically generated from `/api/openapi.yaml` using `openapi-generator-cli` (`dart-dio` generator with `serializationLibrary=json_serializable`).

- Located in: `app/packages/gastrogit_api/`
- **Committed to Version Control:** The generated client is kept under Git to allow instant checkouts without external Java/Node toolchain dependencies.
- **Regeneration Command:**
  ```powershell
  pwsh tool/openapi/generate_api.ps1
  ```
- **CI Contract Drift Check:** CI regenerates the package and executes `git diff --exit-code packages/gastrogit_api` to ensure the client stays synchronized with the OpenAPI spec.

---

### Interceptor Pipeline

All HTTP requests travel through a configured Dio instance managed by `dioProvider`:

1. **`AuthInterceptor`:**
   - Attaches `Authorization: Bearer <token>` to requests requiring authentication.
   - Intercepts `401 AUTHENTICATION_FAILED` errors and executes a **single-flight silent token refresh** (concurrent failed calls await the in-flight mutex `Completer`).
   - Retries the failed request once upon successful token renewal.
   - Clears credentials and navigates to sign-in if the refresh token is expired or compromised (`TOKEN_COMPROMISED`).
2. **`ProblemDetailsInterceptor`:**
   - Detects `application/problem+json` RFC 9457 error responses.
   - Maps the backend `errorCode` field directly into a typed `AppFailure` sealed class before it reaches repository handlers.
3. **`RetryInterceptor`:**
   - Applies exponential backoff retry (3 attempts, 300 ms base backoff) **exclusively for idempotent GET requests**.
   - **Crucial Rule:** Mutations (`POST`, `PUT`, `PATCH`, `DELETE`) are **never retried automatically** to prevent duplicate commits or race conditions.

---

### Offline Caching & Resilience

- **Engine:** `dio_cache_interceptor` backed by a persistent **Hive Cache Store** (capped at 50 MB, 7-day TTL).
- **Policy:** Applied to explore, recipe detail, and historical commit reads with `hitCacheOnErrorExcept: [401, 403]`.
- **User Experience:** If a user loses internet connectivity, previously viewed recipes remain readable.
- **Offline Notification:** `ConnectivityController` monitors network status via `connectivity_plus`. When offline, `OfflineBannerHost` displays a non-intrusive `GgBanner` informing the cook that cached data is being displayed.
- **Cache Eviction:** The local cache is purged on explicit user sign-out and account deletion.

---

## 6. Error Handling Architecture (`AppFailure`)

GastroGit maps RFC 9457 Problem Details error responses to a sealed hierarchy of `AppFailure` instances ([ADR-016](../../docs/decisions/016-rest-api-contract-and-error-handling.md), [ADR-018](../../docs/decisions/018-flutter-app-shell-architecture.md)):

| Backend `errorCode` / Condition | Sealed `AppFailure` Variant | User-Facing Action / Presentation |
| :--- | :--- | :--- |
| `VALIDATION_ERROR` | `ValidationFailure(fieldErrors)` | Inline field validation errors on inputs |
| `AUTHENTICATION_FAILED` | `UnauthenticatedFailure` | Prompts user sign-in modal / sheet |
| `TOKEN_COMPROMISED` | `TokenCompromisedFailure` | Forces immediate session clear + warning dialog |
| `ACCESS_DENIED` | `ForbiddenFailure` | Access denied error banner |
| `RESOURCE_NOT_FOUND` | `NotFoundFailure` | `NotFoundScreen` / empty state illustration |
| `NON_FAST_FORWARD` | `NonFastForwardFailure` | Conflict recovery sheet (Save as Variant / Review) |
| `RESOURCE_CONFLICT` | `ConflictFailure` | State conflict banner |
| `RATE_LIMIT_EXCEEDED` | `RateLimitedFailure(retryAfter)` | Rate limit warning with cooldown countdown |
| SocketException / Timeout | `NetworkFailure` | Offline banner / retry prompt |
| Unrecognized HTTP error | `UnknownFailure(status)` | Generic "Something burned on our side" error |

### Localized Messaging
Every failure implements `AppFailure.message(AppLocalizations l10n)` to ensure strings are fully localized (English and Spanish) without leaking raw exception trace details to the user.

---

## 7. Authentication & Session Management

### Platform Storage Strategy (Mobile vs Web)

Aligned with [ADR-014](../../docs/decisions/014-identity-auth-and-account-deletion.md) and [ADR-018](../../docs/decisions/018-flutter-app-shell-architecture.md), token handling adapts strictly to platform security capabilities:

- **Access Tokens:** Maintained **strictly in memory** across all platforms; never written to persistent disk storage.
- **Mobile (iOS & Android):**
  - Refresh tokens are stored securely in `FlutterSecureStorage` (iOS Keychain / Android Keystore with AES/RSA hardware encryption).
- **Web:**
  - Refresh tokens are **NEVER stored in browser storage** (`localStorage`, `sessionStorage`, or `IndexedDB`) to prevent Cross-Site Scripting (XSS) exfiltration.
  - Relies on an `HttpOnly`, `SameSite=Lax`, `Secure` cookie (`gastrogit_refresh_token`).
  - Web requests use `withCredentials: true` via `BrowserHttpClientAdapter`, calling `/auth/refresh` with an empty JSON body.

---

### Session Lifecycle & Guest Browsing

- **Startup:** The application performs a silent session restore during bootstrap (`authController.initSession()`). If the refresh token is valid, session state transitions to `Authenticated`; otherwise, it gracefully defaults to `Guest`.
- **Guest Browsing First:** Unauthenticated users can freely search and browse public recipes (`/explore`, `/:owner/:slug`).
- **Contextual Auth Redirection:** Attempting to access protected destinations (`/me/recipes`, `/profile`, `/settings`) presents a sign-in sheet. Upon successful authentication, the user is redirected back to their intended target (`?from=...`), sanitized to prevent open redirects.

---

## 8. Navigation & Deep Linking (GoRouter)

### Routing Hierarchy & Shell Layout

GastroGit uses `GoRouter` with `StatefulShellRoute.indexedStack` integrated with our `AdaptiveScaffold`:

```text
/ (redirects to /explore)
├── /welcome                              [Public, Guest entry]
├── /sign-in                              [Public, Guest entry]
├── /sign-up                              [Public, Guest entry]
│
├── [StatefulShellRoute - Primary Tabs via AdaptiveScaffold]
│   ├── /explore                          [Public, Tab 0: Recipe Discovery]
│   ├── /me/recipes                       [Protected, Tab 1: Current Chef's Recipes]
│   └── /profile                          [Protected, Tab 2: User Profile & Preferences]
│
├── /settings                             [Protected: Preferences]
│   └── /settings/delete-account          [Protected: Irreversible Account Deletion]
│
└── /:owner/:slug                         [Public: Canonical Recipe View]
    ├── /:owner/:slug/tree/:branch        [Public: Variant/Branch Head View]
    ├── /:owner/:slug/commits/:hash       [Public: Historical Iteration Detail]
    └── /:owner/:slug/history             [Public: Timeline & History DAG Graph]
```

### Redirects & Security

- **Web Path URL Strategy:** Web builds utilize `usePathUrlStrategy()` for clean, natural paths without hash bangs (`/#/`).
- **Redirect Sanitization (`_sanitizeFromRedirect`):** All `?from=` parameters are verified to be internal relative URLs starting with `/` (rejecting scheme-relative `//` or external domains) to prevent open-redirect vulnerabilities.
- **Reserved Handles:** Static route stems (`welcome`, `explore`, `me`, `profile`, `settings`, `api`) are protected so that user handles cannot collide with application paths.

---

## 9. Design System & Visual Invariants

The visual system is governed by [ADR-017](../../docs/decisions/017-brand-identity-and-design-system.md) ("kitchen meets terminal", warm editorial).

### Design Tokens

- **Palette:**
  - `Paper` (`#FBF7F0`) / `Cast Iron` (`#17140F`): App canvas background.
  - `Plate` (`#FFFFFF` / `#211D17`): Elevated card and container surfaces.
  - `Parchment` (`#F2EBDF`) / `Ember` (`#2C2720`): Surface variants and callouts.
  - `Ink` (`#1F1B16` / `#F3EDE3`): Primary typography.
  - `Crust` (`#8F8576` / `#7A7062`): Outlines and structural dividers.
- **4-pt Spacing Grid:** `xxs: 2`, `xs: 4`, `sm: 8`, `md: 12`, `lg: 16`, `xl: 24`, `xxl: 32`, `xxxl: 48`, `huge: 64`.
- **Border Radii:** `sm: 6` (chips, inputs), `md: 12` (cards, buttons), `lg: 20` (dialogs, bottom sheets), `pill: 999`.

---

### The Red Rule

> [!CRITICAL]
> **Tomato (`#B8321C`) is the GastroGit primary brand colour and the culinary diff "removed/reduced" indicator.**  
> **Errors MUST ALWAYS use Beet (`#8E1B3A`) paired with an explicit icon.**  
> **Never convey state, errors, or diffs by colour alone.** Every diff chip or alert MUST pair colour with an explicit text symbol (`+`, `−`, `⇄`) or icon (`🌡`, `⏱`).

---

### Branch Lane Colours

The commit DAG layout cycles through 6 distinct lane colours:
1. `Tomato`
2. `Basil`
3. `Saffron Deep` (`#A86F00` in light mode to guarantee WCAG 1.4.11 ≥ 3:1 contrast against Paper)
4. `Plum`
5. `Ocean`
6. `Paprika`

*Lanes are graphical objects and must never be displayed without their branch name.*

---

### Typography & Monospace Rules

GastroGit bundles open-source OFL fonts locally (zero runtime Google Fonts fetches):
- **Serif Display & Headings:** `Fraunces 600` (`displayLarge`, `headlineLarge`, `headlineMedium`).
- **Body & Controls:** `Inter` (`400 Regular`, `500 Medium`, `600 SemiBold`).
- **Numbers & Quantities:** `Inter` with tabular figures enabled (`FontFeature.tabularFigures()`).
- **Monospace Rule:** `JetBrains Mono Medium` (`tokens.mono`) is **STRICTLY RESERVED** for technical tokens (commit hashes, branch names, recipe addresses, git margin notes). It is **NEVER** used for general body copy or culinary instructions.

---

### Accessibility Standards (WCAG AA)

All screens and components are held to rigorous accessibility baselines:
- **Minimum Tap Targets:** Every interactive element must measure at least **48 × 48 dp**.
- **200% Dynamic Text Scaling:** All layouts must accommodate 200% text scaling on a 375 × 667 viewport without throwing `RenderFlex` overflows. Avoid rigid, fixed-height containers wrapping text elements.
- **Reduce-Motion Support:** All animations must query `MediaQuery.disableAnimations`. When active, animation durations collapse to `Duration.zero` and shimmers render as static placeholders.
- **Screen Reader Semantics:** Buttons, icons, and status badges must declare explicit `Semantics` labels and hints.

---

## 10. Testing Strategy & Quality Pyramid

GastroGit maintains a multi-layered verification harness:

```text
           ▲
          / \     Integration Smoke Journeys (phase3_shell_journey_test.dart)
         /   \
        /     \    Alchemist Golden Visual Regression (test/goldens/)
       /       \
      /         \   Accessibility Test Suites (a11y, text_scaling, keyboard, motion)
     /           \
    /             \  Riverpod Controller & Presentation Widget Tests
   /               \
  /                 \ Unit Tests (Domain Services, Mappers, Parsers, Codecs)
 /                   \
/─────────────────────\ Architecture Rules Test (import_rules_test.dart)
```

1. **Architecture Enforcement (`test/architecture/`):** Validates package import restrictions across layers.
2. **Accessibility Suites (`test/accessibility/`):** Verifies tap target geometry, contrast formulas, keyboard tab navigation, and 200% text scale rendering.
3. **Domain & Data Unit Tests (`test/features/*/`):** Validates parsers, codecs, comparators, and repository DTO mappers in isolation.
4. **Golden Visual Regression (`test/goldens/`):** Pixel-perfect verification across Light and Dark themes in English and Spanish using `alchemist`.
   - *Policy:* Only CI goldens (`test/**/goldens/ci/*.png`) are committed to Git. Platform-specific goldens (`goldens/windows/`, `goldens/macos/`) are ignored.

---

## 11. Developer Workflows & CLI Commands

### Prerequisites
- **Flutter SDK:** `>= 3.37.0`
- **Dart SDK:** `>= 3.10.0`
- **PowerShell 7+** (Windows) or **Bash** (macOS/Linux)

---

### Running the App

Execute with environment configuration using `--dart-define-from-file`:

```powershell
# Local environment (points to http://localhost:8080 or http://10.0.2.2:8080 on Android)
flutter run --dart-define-from-file=env/local.json

# Staging environment
flutter run --dart-define-from-file=env/staging.json

# Production environment
flutter run --dart-define-from-file=env/prod.json
```

---

### Code Generation & Localisation

Whenever you modify OpenAPI endpoints, ARB strings, Riverpod controllers, or Freezed models, run:

```powershell
# 1. Regenerate OpenAPI client from backend specification
# On Windows (PowerShell):
pwsh tool/openapi/generate_api.ps1
# On Linux / macOS (Bash):
./tool/openapi/generate_api.sh

# 2. Generate localization classes from ARB files
flutter gen-l10n

# 3. Run build_runner (Riverpod, Freezed, JsonSerializable)
dart run build_runner build --delete-conflicting-outputs

# 4. Format and analyze code
dart format --output=none --set-exit-if-changed lib test
flutter analyze
```

---

### Running Tests

```powershell
# 1. Run architectural boundary tests
flutter test test/architecture/import_rules_test.dart

# 2. Run unit and widget tests (excluding golden visual regression)
flutter test --exclude-tags golden

# 3. Run complete accessibility test suite
flutter test test/accessibility

# 4. Run golden visual regression tests
flutter test --tags golden

# 5. Update golden master baselines (only when intentional visual changes occur)
flutter test --tags golden --update-goldens
```

---

### Component Catalogue (Widgetbook)

Widgetbook lives in `app/widgetbook` as an isolated package showcasing tokens, domain widgets, components, and layout use cases:

```powershell
cd widgetbook

# Install dependencies and generate catalog tree
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# Launch catalog in Chrome
flutter run -d chrome

# Build static release bundle for web
flutter build web --release --base-href /
```
