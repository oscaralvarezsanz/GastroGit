# GastroGit Production & Release Runbook

This directory contains the self-contained production deployment runbook, App Store / Google Play listing copy (`en` / `es`), and store compliance documentation.

## 1. Local Production Stack (`infra/docker-compose.prod.yml`)

### Generate RSA JWT Keys

In `prod` profile (`backend/src/main/resources/application-prod.yml`), ephemeral RSA key generation is disabled. Generate a keypair before starting the production stack:

```sh
./infra/scripts/generate-jwt-keys.sh > .env.prod
```

Then start PostgreSQL 17 (`ltree`), OpenTelemetry Collector, `gastrogit-backend`, and `gastrogit-web` (Nginx):

```sh
docker compose --env-file .env.prod -f infra/docker-compose.prod.yml up --build -d
```

- **Web App:** `http://localhost:8088`
- **Backend Health:** `http://localhost:8088/api/v1/meta/client-policy`
- **OpenTelemetry Collector:** `localhost:4317` (gRPC) / `localhost:4318` (HTTP)

## 2. Automated Release Pipeline (`.github/workflows/release.yml`)

Releases are triggered automatically by pushing version tags:
- Backend: `git tag backend-v1.0.0 && git push origin backend-v1.0.0`
- Flutter App: `git tag app-v1.0.0 && git push origin app-v1.0.0`

Or manually via **Actions -> Release -> Run workflow**.
