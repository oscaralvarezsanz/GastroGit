# Phase 5 — MVP Hardening & Release: Task Specifications

> **Goal:** Harden, observe, and package the GastroGit MVP across Backend (`backend/`), Flutter App (`app/`), OpenAPI Contract (`api/`), and Infrastructure (`infra/`, `.github/workflows/`) so the entire production-ready stack is **100 % self-contained in the repository** ([ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md)): UGC Reporting & Chef Blocking (Apple 1.2 / Play UGC), GDPR Personal Data Export, Minimum-Supported Client Version Policy, Token-Bucket Rate Limiting (`429 RATE_LIMIT_EXCEEDED`), Security Headers & Audit Suite, **OpenTelemetry Metrics & Distributed Tracing** (`micrometer-registry-otlp` + `micrometer-tracing-bridge-otel`), Performance Benchmarks (`p95 < 200 ms`, 1,000-commit history), Public Legal & Web Account-Deletion Routes (`/privacy`, `/terms`, `/account-deletion`), Privacy-Safe Crash Boundary, Deep-Link Manifests, Multi-Stage Dockerfiles (`docker-compose.prod.yml`), Automated Release Workflows, and Store Compliance Documentation.

Each task file in this directory is a self-contained, executable specification created after passing **Gates G1–G4 & D8** with the developer ([ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md)).

## Execution Workflow

1. All Phase 5 domain, API contract, UX, observability, and packaging decisions are recorded in [ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md). Any deviation requires a new ADR.
2. **Implement & verify** each task in order on branch `feat/<scope>-<short-desc>`:
   - **Backend tasks (01–03):**
     - `mvn -f backend/pom.xml spotless:apply test` (unit + ArchUnit tests)
     - `mvn -f backend/pom.xml spotless:apply verify` (`*IT` Testcontainers integration tests, Spotless, Error Prone, JaCoCo)
   - **Frontend tasks (04–05):**
     - Regenerate API client (`./tool/openapi/generate_api.sh` or `.\tool\openapi\generate_api.ps1`) when `api/openapi.yaml` changes
     - `flutter gen-l10n`
     - `dart run build_runner build --delete-conflicting-outputs`
     - `dart format --output=none --set-exit-if-changed lib test`
     - `flutter analyze`
     - `flutter test --exclude-tags golden`
     - `flutter test --tags golden`
   - **Packaging, CI & Exit tasks (06–07):**
     - Verify Docker multi-stage builds (`docker compose -f infra/docker-compose.prod.yml config` / `up --build -d`) and full end-to-end verification suite.
3. Proceed to the next task only when the current task passes all acceptance criteria.

## Phase 5 Task Index

| # | Task | Area | ADR | Spec File | Depends On | Status |
| --- | --- | --- | --- | --- | --- | --- |
| 01 | **UGC Moderation (Report Recipe & Block Chef), GDPR Data Export & Client Version Policy** | `api`, `identity`, `discovery` | [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md) | [01-ugc-moderation-gdpr-export-and-client-policy.md](01-ugc-moderation-gdpr-export-and-client-policy.md) | Phase 4 | Spec Ready |
| 02 | **Backend Security Hardening, Token-Bucket Rate Limiting (`429`) & Endpoint Authz Audit** | `identity/infrastructure/config`, `security` | [ADR-003](../../decisions/003-authentication-spring-security-tokens.md), [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md) | [02-security-hardening-and-rate-limiting.md](02-security-hardening-and-rate-limiting.md) | 01 | Spec Ready |
| 03 | **OpenTelemetry Metrics & Tracing, Request Correlation Logging & Performance Benchmarks (`p95 < 200 ms`, 1,000 Commits)** | `backend`, `infra/otel` | [ADR-001](../../decisions/001-hexagonal-modular-monolith.md), [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md), [ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md) | [03-opentelemetry-metrics-tracing-and-performance.md](03-opentelemetry-metrics-tracing-and-performance.md) | 01, 02 | Spec Ready |
| 04 | **App UGC Moderation (Report Recipe & Block Chef), GDPR Data Export & Minimum-Version Gate** | `app/packages/gastrogit_api`, `app/lib/features/{moderation,settings,recipes,profile}` | [ADR-017](../../decisions/017-brand-identity-and-design-system.md)–[ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md) | [04-app-ugc-moderation-gdpr-export-and-version-gate.md](04-app-ugc-moderation-gdpr-export-and-version-gate.md) | 01 | Spec Ready |
| 05 | **App Public Legal & Web Account-Deletion Routes (`/privacy`, `/terms`, `/account-deletion`), Crash Boundary & Deep Links** | `app/lib/features/legal`, `app/lib/core/{errors,routing}`, `app/web/.well-known` | [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md), [ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md) | [05-app-legal-routes-error-boundary-and-deep-links.md](05-app-legal-routes-error-boundary-and-deep-links.md) | 04 | Spec Ready |
| 06 | **Self-Contained Production Containers (`Dockerfile`s, `docker-compose.prod.yml`), Release CI Workflow & Store Readiness Docs** | `backend/Dockerfile`, `app/Dockerfile`, `infra/`, `.github/workflows/release.yml`, `docs/release/` | [ADR-005](../../decisions/005-repository-and-delivery-conventions.md), [ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md) | [06-containers-ci-release-workflows-and-store-docs.md](06-containers-ci-release-workflows-and-store-docs.md) | 02, 03, 05 | Spec Ready |
| 07 | **End-to-End Hardening Journeys, A11y/Performance Verification & Phase 5 Exit Gate** | `cross-cutting` | [ADR-017](../../decisions/017-brand-identity-and-design-system.md)–[ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md) | [07-e2e-hardening-and-phase5-exit-verification.md](07-e2e-hardening-and-phase5-exit-verification.md) | 01–06 | Spec Ready |

> [!NOTE]
> Once Task 01 (OpenAPI contract + Backend UGC/Export/Client Policy) is complete, Backend Tasks 02–03 and Frontend Tasks 04–05 can be developed in sequence or parallel before converging in Tasks 06–07.

## Phase 5 Exit Criteria (from `PROJECT_PLAN.md` §5, §6, §7, §8)

- End-to-end tests of all main MVP and hardening journeys pass; performance targets verified (`p95 < 200 ms` read latency on PostgreSQL, 1,000-commit history DAG traversal and graph rendering).
- Security review complete: authorization enforced on every endpoint (`SecurityAuditIT`), token-bucket rate limiting (`429 RATE_LIMIT_EXCEEDED` + `Retry-After`), HTTP security headers, and `prod` profile secret validation.
- Production observability wired with **OpenTelemetry metrics** (`micrometer-registry-otlp`) and **OpenTelemetry traces** (`micrometer-tracing-bridge-otel`), `X-Request-Id` MDC correlation, structured JSON logging in `prod`, and privacy-safe crash boundary in the Flutter app.
- Store & GDPR compliance complete: in-app & API UGC reporting and chef blocking (Apple 1.2), personal data JSON export, public `/privacy`, `/terms`, and `/account-deletion` web routes (Google Play account deletion policy), deep-link manifests, and bilingual (`en`/`es`) store metadata packet in `docs/release/`.
- Self-contained production stack (`infra/docker-compose.prod.yml`) and `.github/workflows/release.yml` verified.
