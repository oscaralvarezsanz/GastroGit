# GastroGit

> Version control for cooking. Recipes are versioned as immutable, content-addressed snapshots (commits) inside repositories, with branches, history and, later, semantic diffs, forks, merges and Cook Runs.

The master guide is [PROJECT_PLAN.md](PROJECT_PLAN.md). The original concept, in Spanish, is [plan.md](plan.md).

## Repository layout

| Path | Contents |
| --- | --- |
| [`backend/`](backend) | Java 21 + Spring Boot 4 hexagonal modular monolith (Maven). |
| [`app/`](app) | Flutter app for iOS, Android and Web. |
| [`api/`](api) | OpenAPI 3 spec: the single source of truth for the backend DTOs and the app client. |
| [`infra/`](infra) | Local & production Docker Compose stacks (PostgreSQL with `ltree`, OpenTelemetry Collector). |
| [`docs/`](docs) | Architecture/domain decision records ([`docs/decisions/`](docs/decisions)), release runbook & store packet ([`docs/release/`](docs/release)), and diagrams. |
| [`.github/`](.github) | CI & release workflows, Dependabot, PR template. |

## Prerequisites

- JDK 21
- Apache Maven (3.9+ recommended), installed locally and configured on your `PATH`
- Docker (Docker Desktop on Windows/macOS), needed for the local DB and the Testcontainers integration tests
- Flutter SDK (stable channel) for `app/`

## Quick start

```bash
# 1. Database (PostgreSQL 17 + ltree)
docker compose -f infra/docker-compose.yml up -d

# 2. Backend -> http://localhost:8080/actuator/health
cd backend
mvn spring-boot:run

# (alternative: no compose, throw-away DB via Testcontainers)
mvn spring-boot:test-run

# 3. App
cd ../app
flutter run -d chrome
```

## Backend commands

| Command | What it does |
| --- | --- |
| `mvn test` | Compile (with Error Prone) and run unit and ArchUnit tests. No Docker needed. |
| `mvn verify` | Everything CI runs: tests, `*IT` integration tests (Testcontainers), Spotless check, JaCoCo report. |
| `mvn spotless:apply` | Auto-format Java code (palantir-java-format). |

Configuration comes from environment variables with local defaults: `GASTROGIT_DB_URL`, `GASTROGIT_DB_USER`, `GASTROGIT_DB_PASSWORD`.

## App commands

| Command | What it does |
| --- | --- |
| `flutter analyze` | Static analysis (strict mode). |
| `dart format lib test` | Format code. |
| `flutter test` | Unit and widget tests. |

## Production stack & releases

See [`docs/release/README.md`](docs/release/README.md) for the self-contained production Compose stack (`infra/docker-compose.prod.yml`), RSA key generation (`infra/scripts/generate-jwt-keys.sh`), and automated release workflows (`.github/workflows/release.yml`).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for the branching model, Conventional Commits and the feature validation gates.
