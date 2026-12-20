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

## 3. Cloud Deployment (Aiven + Render + GitHub Pages)

This setup deploys the frontend on **GitHub Pages** (`https://oscaralvarezsanz.github.io/GastroGit/`), the backend on **Render** (`https://<service>.onrender.com`), and PostgreSQL on **Aiven.io** using manual tag-driven releases.

### 3.1. Aiven PostgreSQL Setup

1. Create a PostgreSQL service in [Aiven](https://aiven.io/).
2. Copy the JDBC connection details (`host`, `port`, `database`, `user`, `password`).
3. Append `?sslmode=require` to the JDBC URL:
   ```
   jdbc:postgresql://<aiven-host>:<aiven-port>/<db-name>?sslmode=require
   ```
   > **Note:** Flyway runs `CREATE EXTENSION IF NOT EXISTS ltree;` automatically on startup (`V1__enable_extensions.sql`).

### 3.2. Render Web Service Setup (Backend)

1. Generate an RSA-2048 JWT keypair locally:
   ```sh
   ./infra/scripts/generate-jwt-keys.sh
   ```
2. Create a new **Web Service** (or Blueprint from [`render.yaml`](../../render.yaml)) in Render pointing to this repository (`runtime: docker`, `dockerfilePath: ./backend/Dockerfile`, `dockerContext: .`, **Auto-Deploy: Off**).
3. Configure the following Environment Variables in the Render Dashboard:

   | Key | Value |
   |---|---|
   | `SPRING_PROFILES_ACTIVE` | `prod` |
   | `GASTROGIT_ENV` | `prod` |
   | `GASTROGIT_DB_URL` | `jdbc:postgresql://<aiven-host>:<aiven-port>/<db-name>?sslmode=require` |
   | `GASTROGIT_DB_USER` | `avnadmin` (or your Aiven user) |
   | `GASTROGIT_DB_PASSWORD` | `<aiven-password>` |
   | `GASTROGIT_JWT_PUBLIC_KEY` | Output from `generate-jwt-keys.sh` |
   | `GASTROGIT_JWT_PRIVATE_KEY` | Output from `generate-jwt-keys.sh` |
   | `GASTROGIT_JWT_COOKIE_SAME_SITE` | `None` |
   | `GASTROGIT_CORS_ALLOWED_ORIGINS` | `https://oscaralvarezsanz.github.io` |
   | `GASTROGIT_SEED_ENABLED` | `true` (set `false` for an empty database) |
   | `GASTROGIT_OTEL_METRICS_ENABLED` | `false` |

4. Copy the **Deploy Hook** URL from Render (**Settings -> Deploy Hook**).

### 3.3. GitHub Repository Settings (Pages & Secrets)

1. Go to **Settings -> Pages** and set **Source** to **GitHub Actions**.
2. Go to **Settings -> Secrets and variables -> Actions**:
   - **Secret** `RENDER_DEPLOY_HOOK_URL`: Paste the Render Deploy Hook URL.
   - **Variable** `API_BASE_URL`: Set to your Render service URL (e.g. `https://gastrogit-backend.onrender.com`, without trailing slash).
   - **Variable** `WEB_BASE_HREF` *(optional)*: Defaults to `/GastroGit/`.

### 3.4. Triggering Cloud Releases by Tag

- **Deploy Backend to Render:**
  ```sh
  git tag backend-v1.0.0
  git push origin backend-v1.0.0
  ```
- **Deploy Frontend to GitHub Pages:**
  ```sh
  git tag app-v1.0.0
  git push origin app-v1.0.0
  ```
  Or trigger either target manually from **Actions -> Release -> Run workflow**.
