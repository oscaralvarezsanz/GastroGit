# ADR-018: Flutter app shell architecture, navigation, session handling and offline behaviour

- **Status:** Accepted
- **Date:** 2026-10-28
- **Gate:** G4 (UX) / Technical
- **Feature / Phase:** Phase 3 – Brand Identity, Design System & App Shell

## Context

ADR-002 fixed the stack (Flutter, Riverpod, go_router, Dio, freezed, OpenAPI-generated client). Before Phase 4 features, the app needs a stable shell: project structure, environments, routing with deep links, responsive layouts, a generated API client, typed error handling for the RFC 9457 contract (ADR-016), token handling aligned with ADR-014, localisation, offline behaviour and quality tooling.

## Decision

### 1. Project structure (feature-first)
```text
app/
├── lib/
│   ├── main.dart                     # reads env, bootstraps ProviderScope
│   ├── app.dart                      # GastroGitApp (MaterialApp.router)
│   ├── core/{config,network,errors,storage,l10n,routing,logging}/
│   ├── design_system/{tokens,theme,components,domain,illustrations}/
│   └── features/<feature>/{data,domain,presentation}/
├── packages/gastrogit_api/           # generated OpenAPI client (committed)
├── widgetbook/                       # component catalogue app
├── assets/{brand,fonts,icons,illustrations}/
├── env/{local,staging,prod}.json
└── test/                             # mirrors lib/; goldens under test/goldens
```
Rule: `design_system` never imports `features` or `core/network`. `features/*` never import each other's `data` layer.

### 2. Libraries
Riverpod 2 + `riverpod_generator` · go_router · Dio · freezed + json_serializable · `flutter_secure_storage` · `shared_preferences` · `connectivity_plus` · `dio_cache_interceptor` + Hive store · `material_symbols_icons` · `flutter_svg` · `flutter_native_splash` · `flutter_launcher_icons` · `widgetbook` · `alchemist` · `mocktail` (tests). Versions are pinned in `pubspec.yaml` at implementation time (latest stable).

### 3. API client
- `openapi-generator` **`dart-dio`** generator with `serializationLibrary=json_serializable`, generated from `/api/openapi.yaml` into `app/packages/gastrogit_api/`.
- Generated code is **committed**. The generator config lives in `app/tool/openapi/config.yaml`, and `app/tool/generate_api.ps1` / `.sh` regenerate it.
- CI regenerates and fails on `git diff --exit-code app/packages/gastrogit_api` (contract drift check).
- Features use repositories in `features/*/data` that wrap generated APIs and map DTOs to app models. Widgets never see generated DTOs.

### 4. Error model
Problem Details (`errorCode`) map to a sealed `AppFailure`:

| `errorCode` / condition | `AppFailure` |
| --- | --- |
| `VALIDATION_ERROR` | `ValidationFailure(fieldErrors)` |
| `AUTHENTICATION_FAILED` | `UnauthenticatedFailure` |
| `TOKEN_COMPROMISED` | `TokenCompromisedFailure` |
| `ACCESS_DENIED` | `ForbiddenFailure` |
| `RESOURCE_NOT_FOUND` | `NotFoundFailure` |
| `NON_FAST_FORWARD` | `NonFastForwardFailure` |
| `RESOURCE_CONFLICT` | `ConflictFailure` |
| `RATE_LIMIT_EXCEEDED` | `RateLimitedFailure(retryAfter)` |
| timeout / no connection | `NetworkFailure` |
| anything else | `UnknownFailure(status)` |

Each failure has a localised message (`AppFailure.message(AppLocalizations)`).

### 5. Session & tokens (aligned with ADR-014)
- Access token: **memory only**.
- Mobile: the refresh token from the response body is stored in `flutter_secure_storage` (Keychain / Android Keystore).
- Web: the refresh token is **never stored by the app**. It relies on the HttpOnly `gastrogit_refresh_token` cookie (Dio `withCredentials: true` via `BrowserHttpClientAdapter`), and `/auth/refresh` is called with an empty body.
- `AuthInterceptor` attaches `Authorization: Bearer`. On `401 AUTHENTICATION_FAILED` it performs **one single-flight refresh** (concurrent requests wait) and retries once. If the refresh fails, the session is cleared.
- `TOKEN_COMPROMISED` → forced sign-out + explanatory dialog.
- Startup: session restore tries a silent refresh. Success → signed in, failure → guest.

### 6. Navigation
- go_router with `usePathUrlStrategy()` on web, a `StatefulShellRoute.indexedStack` for the tabs (Explore, My recipes, Profile) and redirects driven by the session state.
- Routes: `/welcome`, `/sign-in`, `/sign-up`, `/explore`, `/me/recipes`, `/profile`, `/settings`, `/settings/delete-account`, `/:owner/:slug`, `/:owner/:slug/tree/:branch`, `/:owner/:slug/commits/:hash`, `/:owner/:slug/history`, plus an `errorBuilder` 404. Reserved handles (ADR-014) prevent clashes with static routes.
- **Guest browsing:** `/explore` and `/:owner/...` routes are public. `/me/recipes`, `/profile`, `/settings*` require a session. When a guest hits one of them, the app shows the sign-in prompt and returns to the original location (`?from=`) after authenticating.
- Deep links: Android App Links / iOS Universal Links are configured at the platform level in Phase 5 (domain needed). Phase 3 guarantees that every route is reachable by URL on web and through `go_router` deep-link parsing on mobile.

### 7. Responsive shell
`AdaptiveScaffold` (own widget): compact → `NavigationBar`. Medium → `NavigationRail`. Expanded → extended rail with wordmark + optional `TwoPane(list, detail)`. Sheets on compact, dialogs on medium/expanded.

### 8. Environments
`--dart-define-from-file=env/<env>.json` with `API_BASE_URL`, `ENV_NAME` (`local|staging|prod`), `LOG_LEVEL`. `local.json` uses `http://localhost:8080`, and the Android emulator resolves `localhost` → `10.0.2.2` at runtime. Non-prod builds show a small env ribbon.

### 9. Offline & poor network
- `connectivity_plus` + a failed-request signal → global offline `GgBanner`.
- `dio_cache_interceptor` (Hive store, 50 MB, 7 days) on GET recipe/commit/explore requests with the `refreshForceCache` policy and `hitCacheOnErrorExcept: [401, 403]`, so recipes you've opened stay readable offline. Cache is cleared on sign-out and on account deletion.
- Retry with exponential backoff (3 attempts, 300 ms base) **only for idempotent GETs**. Writes never queue offline in the MVP.

### 10. Localisation & preferences
ARB in `lib/core/l10n/arb/app_{en,es}.arb`, `flutter gen-l10n` (synthetic package off, output `lib/core/l10n/gen`). Follows the device locale and falls back to `en`. Language and theme mode (system/light/dark) are overridable in Settings and persisted in `shared_preferences`.

### 11. Quality
- `flutter analyze` with the existing strict settings (strict casts/inference/raw types) and `flutter_lints`. No additional lint package.
- Golden tests with `alchemist` (CI goldens with bundled fonts), tagged `golden`.
- Widgetbook web build in CI as an artifact.
- Accessibility tests use `meetsGuideline(androidTapTargetGuideline | iOSTapTargetGuideline | labeledTapTargetGuideline | textContrastGuideline)` and 200 % text scale checks.

## Alternatives considered

- **Hand-written Dio client:** duplicates the contract and drifts. Rejected in favour of contract-first generation.
- **Generating the client in CI only (not committed):** needs Java/Node on every dev machine for a simple `flutter run`. Rejected.
- **`built_value` serialization (dart-dio default):** a second serialization stack next to freezed/json_serializable. Rejected.
- **Storing the refresh token in web storage:** exposed to XSS. Rejected because the backend already provides an HttpOnly cookie.
- **Forced sign-up before browsing:** worse first impression and an App Review risk. Rejected.

## Consequences

- Phase 4 features plug into an existing router, scaffold, client, error model and design system.
- Web and mobile auth paths differ slightly (cookie vs secure storage) and both need tests.
- The CORS configuration must allow credentials from the web origin(s) (backend config check in Task 07).
