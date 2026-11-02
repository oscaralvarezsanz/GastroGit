# ADR-020: Phase 5 MVP hardening, OpenTelemetry observability, UGC compliance, and self-contained release

- **Status:** Accepted
- **Date:** 2026-11-02
- **Gate:** G1 / G2 / G3 / G4 / D8 (Hosting & Release Strategy)
- **Feature / Phase:** Phase 5 – MVP Hardening & Release

## Context

Phases 1–4 delivered the complete GastroGit MVP domain, PostgreSQL persistence (`ltree` + `JSONB` + CAS), REST API, brand identity, design system, and multi-platform Flutter app. Before closing the MVP (`PROJECT_PLAN.md` §5, §6, §7, §8), we need to harden security and performance, wire production observability, satisfy App Store / Google Play compliance rules for public user-generated content (UGC) and GDPR data portability, enforce forward-compatible client version checks, and package the entire stack for release.

The developer wants **everything in Phase 5 to remain 100 % self-contained inside the repository** (no external cloud accounts, third-party SaaS credentials, or paid store developer accounts required to build, test, or run the production stack), and specifically requested **OpenTelemetry for metrics** as well as traces.

## Decision

### 1. Self-Contained Packaging & Hosting Strategy (Closes D8)

- **Repository-contained production stack:**
  - `backend/Dockerfile`: multi-stage build (Maven + JDK 21 builder → non-root `eclipse-temurin:21-jre-alpine` runtime with container-aware JVM flags and `/actuator/health/readiness` healthcheck).
  - `app/Dockerfile`: multi-stage build (Flutter stable web release build → `nginx:stable-alpine` configured with SPA fallback `try_files $uri $uri/ /index.html`, `/api/` reverse proxy, security headers, and `.well-known/` deep-link manifests).
  - `infra/docker-compose.prod.yml`: self-contained production topology orchestrating PostgreSQL 17 (`ltree`), OpenTelemetry Collector (`otel/opentelemetry-collector-contrib`), `gastrogit-backend` (`prod` profile), and `gastrogit-web` (Nginx).
  - `.github/workflows/release.yml`: automated release workflow triggered on version tags (`backend-v*`, `app-v*`) or `workflow_dispatch`, building and archiving the backend container image, Flutter Web release bundle, Android release APK/AAB, and iOS release archive (`--no-codesign`).

### 2. Observability with OpenTelemetry Metrics & Traces (`PROJECT_PLAN.md` §2.1 & §5)

- **Backend OpenTelemetry stack:**
  - Uses Spring Boot 4 Actuator + Micrometer Observation with **`io.micrometer:micrometer-registry-otlp`** for **OpenTelemetry (OTLP) metrics export** and **`io.micrometer:micrometer-tracing-bridge-otel`** + **`io.opentelemetry:opentelemetry-exporter-otlp`** for **OpenTelemetry distributed tracing**.
  - Configured via environment variables (`GASTROGIT_OTEL_METRICS_ENABLED`, `GASTROGIT_OTEL_METRICS_ENDPOINT`, `GASTROGIT_OTEL_TRACING_ENDPOINT`, `GASTROGIT_OTEL_EXPORT_STEP`), defaulting to disabled in unit/integration tests and pointing to the local OTel Collector (`http://otel-collector:4318`) in the production compose stack.
  - Common resource tags: `service.name=gastrogit-backend`, `deployment.environment=${SPRING_PROFILES_ACTIVE:local}`.
  - **Custom domain metrics (`GastroGitMetrics` via `MeterRegistry`):**
    - Counters: `gastrogit.auth.registrations`, `gastrogit.auth.logins` (tagged `outcome=success|failure`), `gastrogit.auth.token_compromised`, `gastrogit.recipes.created`, `gastrogit.commits.created`, `gastrogit.commits.non_fast_forward`, `gastrogit.moderation.reports`, `gastrogit.ratelimit.rejected`.
    - Timers: `gastrogit.history.traversal.duration` (measuring commit history DAG queries).
  - **Request correlation & structured logging:**
    - `RequestCorrelationFilter` reads or generates `X-Request-Id`, places `requestId` alongside OpenTelemetry `traceId` and `spanId` into SLF4J MDC, and echoes `X-Request-Id` on every HTTP response.
    - `prod` profile outputs structured JSON logs (ECS / Logstash-compatible via Spring Boot structured logging) with zero credentials or tokens logged.
- **Frontend privacy-safe error & crash reporting:**
  - `AppErrorBoundary` hooks `FlutterError.onError` and `PlatformDispatcher.instance.onError` into a pluggable `CrashReporter` service (`ConsoleCrashReporter` / `RingBufferCrashReporter` in-repo, with token redaction from ADR-018 and zero third-party tracking SDKs, avoiding Apple ATT prompts per `PROJECT_PLAN.md` §8).

### 3. UGC Safety: Content Reporting & Chef Blocking (G1 / G2 / G3 / G4 — Apple 1.2 & Play UGC)

Because public recipes and commit messages are user-generated content (`PROJECT_PLAN.md` §8), the MVP includes built-in reporting and user blocking:

1. **Domain Model (`com.gastrogit.identity.domain.model`):**
   - **`ContentReport` (`@Value @Builder(toBuilder = true)`):**
     - `UUID id`, `UUID reporterUserId`, `UUID targetRecipeId`, `String targetOwnerHandle`, `String targetRecipeSlug`, `ReportReason reason` (`SPAM`, `INAPPROPRIATE`, `COPYRIGHT`, `OTHER`), `String details` (optional, trimmed, max `500` chars; required when `reason == OTHER`), `ReportStatus status` (`OPEN`, `RESOLVED`, `DISMISSED`), `Instant createdAt`.
   - **`UserBlock` (`@Value @Builder(toBuilder = true)`):**
     - `UUID blockerUserId`, `UUID blockedUserId`, `Instant createdAt`.
     - Invariant: `blockerUserId` must not equal `blockedUserId` (`InvalidUserException("Cannot block yourself")`).
2. **Persistence (`V3__phase5_moderation_and_blocks.sql`):**
   - `user_blocks (blocker_user_id UUID, blocked_user_id UUID, created_at TIMESTAMPTZ, PRIMARY KEY (blocker_user_id, blocked_user_id))` with `ON DELETE CASCADE` to `users(id)`.
   - `content_reports (id UUID PRIMARY KEY, reporter_user_id UUID, target_repo_id UUID, target_owner_handle VARCHAR(30), target_recipe_slug VARCHAR(100), reason VARCHAR(32), details VARCHAR(500), status VARCHAR(16), created_at TIMESTAMPTZ)` with `ON DELETE SET NULL` / `CASCADE`.
3. **Behaviour & API Contract (G2 / G3):**
   - `POST /api/v1/reports` (authenticated) → `201 Created` (`WebContentReportResponse`).
   - `PUT /api/v1/users/me/blocks/{handle}` (authenticated, idempotent) → `204 No Content`.
   - `DELETE /api/v1/users/me/blocks/{handle}` (authenticated, idempotent) → `204 No Content`.
   - `GET /api/v1/users/me/blocks` (authenticated) → `200 OK` (`List<WebPublicUserProfileResponse>`).
   - **Feed filtering:** When an authenticated user calls `GET /api/v1/explore/recipes`, `PostgresRecipeSearchRepository` automatically excludes recipes owned by any user that the requester has blocked (or who has blocked the requester).
4. **App UX (G4):**
   - `RecipeDetailScreen` overflow menu includes **Report recipe** (`ReportRecipeSheet` with radio reasons and optional note).
   - `PublicChefProfileScreen` includes **Block @handle** (with confirmation dialog; immediately hides their recipes and navigates back or shows a blocked banner with **Unblock**).
   - `SettingsScreen` includes **Blocked chefs** (`/settings/blocked-users`) to view and unblock handles.

### 4. GDPR Personal Data Export & Public Legal / Deletion Routes (`PROJECT_PLAN.md` §8)

1. **Personal Data Export (`GET /api/v1/users/me/export`):**
   - Authenticated endpoint returning `200 OK` (`WebUserDataExportResponse`) containing `exportedAt`, `user` (`WebUserProfileResponse`), `recipes` (list of owned recipes with their branches and full commit snapshots), and `blockedHandles`.
   - In `SettingsScreen`, an **Export my data (JSON)** action fetches the export and lets the user copy or save the formatted JSON archive.
2. **Public Web Legal & Account-Deletion Routes:**
   - `/privacy` (`PrivacyPolicyScreen`) and `/terms` (`TermsOfServiceScreen`) are standalone, deep-linkable public routes (in `en` and `es`) linked from `WelcomeScreen`, `SignUpScreen`, `SettingsScreen`, and store metadata.
   - `/account-deletion` (`PublicAccountDeletionInfoScreen`) is a public route required by **Google Play's external web account-deletion URL policy**: when signed in, it links directly to `/settings/delete-account`; when signed out, it explains exact data retention/deletion rules (hard deletion of profile, owned recipes, branches, tokens; anonymisation of surviving fork commits per ADR-014) and provides a one-tap **Sign in to delete account** CTA (`AppRoutes.signInWithFrom(AppRoutes.deleteAccount)`).

### 5. API Versioning & Client Compatibility Policy (`PROJECT_PLAN.md` §6)

- `GET /api/v1/meta/client-policy` (public, `permitAll`) returns `WebClientPolicyResponse`:
  - `apiVersion`: `"1.0.0"`
  - `minSupportedAppVersion`: configurable via `GASTROGIT_MIN_SUPPORTED_APP_VERSION` (default `"0.0.1"`)
  - `latestAppVersion`: configurable via `GASTROGIT_LATEST_APP_VERSION` (default `"1.0.0"`)
- On startup, the Flutter app's `ClientPolicyController` compares the current semantic app version (`AppEnvironment.appVersion`, default `"1.0.0"`) against `minSupportedAppVersion`. If `current < minSupported`, the router / app shell displays a non-dismissible **`ForceUpdateScreen`** (with localized instructions in `en`/`es`). Network failures on this check fail open so offline use is never blocked.

### 6. Security Hardening & Rate Limiting (`PROJECT_PLAN.md` §2.1 & §5)

- **Rate limiting ([ADR-016](016-rest-api-contract-and-error-handling.md)):**
  - Self-contained in-memory token-bucket filter (`RateLimitFilter`) keyed by client IP (for `/api/v1/auth/**`) or authenticated user ID (for mutating `POST`/`PATCH`/`DELETE` requests).
  - Configurable via `gastrogit.security.rate-limit.*` (`authRequestsPerMinute: 15`, `writeRequestsPerMinute: 60`).
  - When exceeded, returns `HTTP 429 Too Many Requests` (`application/problem+json`, `errorCode: "RATE_LIMIT_EXCEEDED"`) and sets the standard `Retry-After: <seconds>` HTTP header consumed by the Flutter app's `ProblemDetailsInterceptor` and `SignInScreen`.
- **HTTP security headers & CORS:**
  - `SecurityConfig` configures `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy: camera=(), microphone=(), geolocation=()`, and configurable `gastrogit.security.cors.allowed-origin-patterns`.
- **Production profile secrets validation:**
  - In the `prod` Spring profile (`application-prod.yml`), ephemeral RSA key generation (`JwtRsaKeyConfig`) and showcase seeding are disabled; missing RSA keys throw a startup configuration error.

## Alternatives considered

- **Prometheus scrape endpoint instead of OpenTelemetry (OTLP):** Rejected per developer direction; `micrometer-registry-otlp` + `micrometer-tracing-bridge-otel` gives a unified OpenTelemetry pipeline for both metrics and traces.
- **External Redis for rate limiting in MVP:** Adds an operational dependency for a single-instance modular monolith. An in-memory `ConcurrentHashMap` token bucket with bounded eviction keeps the repo self-contained and zero-dependency.
- **Third-party crash SDKs (Sentry / Firebase Crashlytics) wired by default:** Require external DSNs/Google-services files and privacy disclosures. A clean `CrashReporter` abstraction with an in-memory/console default keeps builds reproducible and 100 % self-contained while allowing a 20-line adapter later.

## Consequences

- Phase 5 is decomposed into 7 self-contained, executable tasks in `docs/tasks/phase-5/`.
- Every MVP exit requirement in `PROJECT_PLAN.md` (§5, §6, §7, §8) is verifiable inside the repository via `mvn verify`, `flutter test`, and `docker compose -f infra/docker-compose.prod.yml up`.
