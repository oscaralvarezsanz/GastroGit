# ADR-005: Monorepo, trunk-based development and CI

- **Status:** Accepted
- **Date:** 2026-10-18
- **Gate:** Technical
- **Feature / Phase:** Phase 0 – Foundations

## Decision

- **Monorepo:** `backend/`, `app/`, `api/` (shared OpenAPI spec), `docs/`, `infra/`, hosted on **GitHub**.
- **Branching:** trunk-based. Short-lived `feat/…`, `fix/…` branches go through a PR and are **squash-merged** into `main`. Releases are tags.
- **Commits:** Conventional Commits. The PR title is validated in CI (`pr-title.yml`).
- **CI (GitHub Actions, `ci.yml`):**
  - Backend: `./mvnw verify` runs Error Prone, unit and ArchUnit tests, Testcontainers integration tests, Spotless check and the JaCoCo report.
  - App: `dart format` check, `flutter analyze`, `flutter test`, and a web release build.
  - Dependency review on PRs (fails on high-severity vulnerabilities). Dependabot runs weekly for Maven, pub and Actions, and monthly for Compose.
  - Path filters skip jobs that aren't affected on PRs. Everything runs on `main`.
- **Local environment:** `infra/docker-compose.yml` runs PostgreSQL 17 (alpine) with `ltree`. The same image is used by Testcontainers.

## Consequences

- To enforce the PR flow, protect `main` on GitHub: require the CI checks and the PR-title check, and allow squash merge only.
- Static analysis is Error Prone + Spotless rather than Checkstyle/Sonar. A hosted analyser (e.g. SonarCloud) can be added later without changing the build.
