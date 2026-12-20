# GastroGit Cloud Deployment Design (GitHub Pages + Render + Aiven)

- **Date:** 2026-11-19
- **Status:** Draft (Pending User Approval)
- **Target Topology:**
  - **Frontend (Flutter Web):** GitHub Pages (`https://oscaralvarezsanz.github.io/GastroGit/`)
  - **Backend (Spring Boot 4 / Java 21):** Render Web Service (`https://<service-name>.onrender.com`, Docker runtime)
  - **Database (PostgreSQL 17 + `ltree`):** Aiven for PostgreSQL (`sslmode=require`)
  - **Trigger Model:** Manual / Tag-driven releases (`backend-v*.*.*`, `app-v*.*.*`, or `workflow_dispatch`)

---

## 1. Intent & Why

Deploy GastroGit to a zero/low-cost cloud production environment without requiring custom domains upfront:
- **Frontend** hosted statically on **GitHub Pages** under the repository subpath (`/GastroGit/`).
- **Backend** hosted as a containerized **Render Web Service** built from `backend/Dockerfile`.
- **PostgreSQL** hosted on **Aiven.io**, with Flyway automatically managing schema migrations and the `ltree` extension.
- **All sensitive values** (database credentials, RSA JWT keypair, Render deploy hook) injected strictly via environment variables / GitHub Secrets—never committed to git.
- **Deployments triggered manually by version tags** (`backend-v*.*.*` and `app-v*.*.*`) or manual `workflow_dispatch` runs, rather than automatic push-to-main deployments.

---

## 2. Goals, Non-Goals, and Anti-Goals

### Goals
1. **Subpath & SPA Routing on GitHub Pages:** Ensure Flutter Web loads assets and routes properly under `/GastroGit/` and supports direct deep-link navigation/browser refreshes without GitHub Pages returning a dead 404.
2. **Cross-Origin Authentication Resilience (`github.io` ↔ `onrender.com`):** Support cross-origin requests between the GitHub Pages origin and the Render backend origin, including CORS preflight, `SameSite=None; Secure` cookies, and a fallback token transport when browsers block third-party cookies.
3. **Render Runtime Compatibility:** Respect Render's dynamic `PORT` environment variable, proxy forwarding headers (`X-Forwarded-For`, `X-Forwarded-Proto`), health check endpoint (`/actuator/health/readiness`), and disable local-only OTLP collector exports by default in `prod` unless explicitly enabled.
4. **Aiven PostgreSQL Compatibility:** Support JDBC SSL connections (`sslmode=require`) and automatic Flyway migration execution (including `CREATE EXTENSION IF NOT EXISTS ltree;`) with configurable showcase seeding (`GASTROGIT_SEED_ENABLED`).
5. **Tag-Driven Release Pipeline:** Extend `.github/workflows/release.yml` so tagging `app-v*.*.*` deploys Flutter Web to GitHub Pages and tagging `backend-v*.*.*` verifies the backend and triggers the Render Deploy Hook.

### Non-Goals
- Custom DNS domains or Cloudflare proxy configuration (using default `github.io` and `onrender.com` domains).
- Deploying an external OpenTelemetry Collector stack in Render (OTLP export remains configurable via env vars when an external observability provider is added later).
- Automated Play Store / App Store submission (mobile artifacts continue to be uploaded as workflow artifacts).

### Anti-Goals
- **No secrets in repository files:** `env/prod.json`, `application-prod.yml`, and `render.yaml` must never contain real database passwords, JWT private keys, or deploy hook tokens.
- **No broken local/Docker Compose setup:** Changes for cloud deployment must remain 100% backward-compatible with `infra/docker-compose.prod.yml` and local development.

---

## 3. Architecture & Technical Decisions

```mermaid
flowchart LR
  subgraph GitHub["GitHub (oscaralvarezsanz/GastroGit)"]
    GHA["GitHub Actions\n(.github/workflows/release.yml)"]
    GHP["GitHub Pages\nhttps://oscaralvarezsanz.github.io/GastroGit/"]
  end

  subgraph Render["Render.com"]
    RWS["Render Web Service (Docker)\nhttps://<service>.onrender.com"]
  end

  subgraph Aiven["Aiven.io"]
    PG[("PostgreSQL\n(SSL + ltree)")]
  end

  GHA -- "app-v*.*.* tag\nactions/deploy-pages" --> GHP
  GHA -- "backend-v*.*.* tag\nPOST RENDER_DEPLOY_HOOK_URL" --> RWS
  GHP -- "HTTPS REST API\n(CORS + Bearer JWT / Refresh)" --> RWS
  RWS -- "JDBC (sslmode=require)\nFlyway Migrations" --> PG
```

### 3.1. Database Layer (Aiven PostgreSQL)
- **Extension Support:** Aiven PostgreSQL supports `ltree` out of the box for the default `avnadmin` user. Flyway migration `V1__enable_extensions.sql` runs `CREATE EXTENSION IF NOT EXISTS ltree;` on startup.
- **Connection Variables:**
  - `GASTROGIT_DB_URL`: `jdbc:postgresql://<aiven-host>:<aiven-port>/<db-name>?sslmode=require`
  - `GASTROGIT_DB_USER`: `<aiven-user>` (e.g., `avnadmin`)
  - `GASTROGIT_DB_PASSWORD`: `<aiven-password>`
- **Initial Data Seeding (**Builder Call**):** Make `gastrogit.seed.enabled` configurable in `application-prod.yml` via `${GASTROGIT_SEED_ENABLED:true}` (or set `GASTROGIT_SEED_ENABLED=true` in Render env vars) so the deployed app starts with the bilingual Carbonara showcase recipe out-of-the-box (idempotent seeder only inserts if the showcase recipe does not exist).

### 3.2. Backend Layer (Render Web Service)
- **Container Build & Runtime:**
  - Render Web Service uses **Docker** runtime pointing to root context (`.`) and `backend/Dockerfile`.
  - **Auto-Deploy:** Disabled (`autoDeploy: false` in `render.yaml` / Render Dashboard) so deployments only happen when triggered by the GitHub Actions release workflow via Render's **Deploy Hook URL** (or manually from Render Dashboard).
- **Port & Proxy Headers (`application.yml` / `application-prod.yml`):**
  - Bind `server.port: ${PORT:8080}` so Render's injected `PORT` is respected while keeping `8080` as default.
  - Set `server.forward-headers-strategy: framework` so Spring Boot honors `X-Forwarded-Proto: https` and `X-Forwarded-For` from Render's load balancer (`HttpServletRequest.isSecure()` returns `true` and `RateLimitFilter` sees client IPs properly).
- **JWT RSA Keypair Handling (`JwtRsaKeyConfig.java`):**
  - Already strips PEM headers and all whitespace (`\s+`), AND we will additionally unescape literal `\n` sequences (`pem.replace("\\n", "")`) so pasting single-line PEM values from `infra/scripts/generate-jwt-keys.sh` into Render's Environment Variables UI works seamlessly whether pasted as multiline or single-line with `\n`.
- **Cross-Site Cookie `SameSite` Policy (`JwtProperties.java` & `RefreshTokenCookieHelper.java`):**
  - Add `cookieSameSite` to `JwtProperties` (`gastrogit.security.jwt.cookie-same-site`, env var `GASTROGIT_JWT_COOKIE_SAME_SITE`).
  - Default in `application.yml` (local): `Strict`.
  - Default in `application-prod.yml`: `${GASTROGIT_JWT_COOKIE_SAME_SITE:None}` (requires `secure-cookie: true`, which is already enabled in `prod`).
- **OpenTelemetry Default in Cloud (`application-prod.yml`):**
  - Change `management.otlp.metrics.export.enabled` in `application-prod.yml` from `${GASTROGIT_OTEL_METRICS_ENABLED:true}` to `${GASTROGIT_OTEL_METRICS_ENABLED:false}`. (`infra/docker-compose.prod.yml` already explicitly sets `GASTROGIT_OTEL_METRICS_ENABLED: "true"`, so local Docker prod stack continues exporting to its local collector while Render won't spam connection errors to `localhost:4318`).

### 3.3. Cross-Origin Web Auth Fallback (Flutter Web + GitHub Pages ↔ Render)
- **Problem:** Because `oscaralvarezsanz.github.io` and `*.onrender.com` are different eTLD+1 domains, browsers with strict third-party cookie blocking (Safari ITP, Brave, Firefox Enhanced Tracking Protection, Chrome Incognito) block `Set-Cookie` / `Cookie` headers on XHR requests even when `SameSite=None; Secure` is set.
- **Solution (**Builder Call**):**
  - The backend `IdentityController` already returns `refreshToken` in the `WebAuthResponse` JSON body AND `RefreshTokenCookieHelper.resolveRefreshToken` already checks the JSON request body `refreshToken` before falling back to the cookie.
  - Update `WebMemoryTokenStorage` (or replace with a web storage implementation backed by `SharedPreferences` / `sessionStorage` or `FlutterSecureStorage` web) and `AuthRepository` / `AuthInterceptor` so that on Web:
    - When `signIn`, `signUp`, or `refreshAccessToken` returns a `refreshToken` in the JSON body, `tokenStorage.writeRefreshToken(data.refreshToken)` persists it on Web too.
    - When calling `/api/v1/auth/refresh` or `/api/v1/auth/logout`, if `tokenStorage.readRefreshToken()` has a token, send it in `RefreshRequest(refreshToken: storedRefreshToken)` while keeping `withCredentials: true` for browsers that also accept the cookie.
    - On `signOut()`, `deleteAccount()`, or `401` refresh failure, `tokenStorage.clear()` removes the stored token.
  - This guarantees authentication and session restoration on **all** browsers when hosted on GitHub Pages + Render.

### 3.4. Frontend Layer (GitHub Pages)
- **Base Href & Subpath:**
  - GitHub Pages project sites serve at `https://<user>.github.io/<repo>/` (`/GastroGit/`).
  - Build Flutter Web with `--base-href "/GastroGit/"` (configurable via workflow variable `WEB_BASE_HREF`, defaulting to `/GastroGit/`).
- **SPA Routing Fallback (`404.html`) & `.nojekyll`:**
  - Flutter uses `usePathUrlStrategy()` (`go_router`). When a user refreshes or opens a deep link like `https://oscaralvarezsanz.github.io/GastroGit/explore`, GitHub Pages looks for `/GastroGit/explore/index.html`, fails, and serves `404.html` at that URL.
  - During the CI build, copy `build/web/index.html` to `build/web/404.html` and create `build/web/.nojekyll` (so GitHub Pages serves directories/files starting with underscores or dots like `.well-known`). When GitHub Pages serves `404.html`, Flutter boots at the current browser URL and `go_router` routes to the exact deep link.
- **Compile-time Environment Configuration (`--dart-define`):**
  - Update `app/env/prod.json` or override in CI via `--dart-define=API_BASE_URL=${{ vars.API_BASE_URL }}` so the production web bundle points to the Render backend URL (`https://<service>.onrender.com`).

### 3.5. CI/CD & Blueprint Files
1. **Render Blueprint (`render.yaml` at repo root):**
   - Declarative specification for the Render Web Service (`runtime: docker`, `dockerfilePath: ./backend/Dockerfile`, `dockerContext: .`, `healthCheckPath: /actuator/health/readiness`, `autoDeploy: false`, and all `GASTROGIT_*` environment variable placeholders with `sync: false` for secrets).
2. **Release Workflow (`.github/workflows/release.yml`):**
   - **`backend-release` job** (runs on `backend-v*.*.*` tag or manual `workflow_dispatch` with target `all`/`backend`):
     - Runs `mvn -B -ntp verify` and builds Docker image to validate.
     - Triggers Render deploy via `curl -fsSL -X POST "$RENDER_DEPLOY_HOOK_URL"` if the `RENDER_DEPLOY_HOOK_URL` secret is configured.
   - **`app-web-android-release` & `deploy-github-pages` job** (runs on `app-v*.*.*` tag or manual `workflow_dispatch` with target `all`/`app`):
     - Builds Flutter Web with `--base-href "${{ vars.WEB_BASE_HREF || '/GastroGit/' }}"` and `--dart-define=API_BASE_URL=${{ vars.API_BASE_URL }}`.
     - Copies `build/web/index.html` to `build/web/404.html` and creates `build/web/.nojekyll`.
     - Deploys `app/build/web` to GitHub Pages using `actions/configure-pages@v5`, `actions/upload-pages-artifact@v3`, and `actions/deploy-pages@v4` (with `pages: write` and `id-token: write` permissions).
3. **Deployment Runbook (`docs/release/README.md`):**
   - Step-by-step guide detailing:
     1. Aiven PostgreSQL setup & JDBC URL format.
     2. RSA JWT key generation command (`./infra/scripts/generate-jwt-keys.sh`).
     3. Render Web Service environment variables table & Deploy Hook copying.
     4. GitHub repository settings (Pages source = `GitHub Actions`, Secret `RENDER_DEPLOY_HOOK_URL`, Variable `API_BASE_URL`).
     5. Tag commands to trigger deployments (`git tag backend-v1.0.0`, `git tag app-v1.0.0`).

---

## 4. Environment Variables Reference

### Render Web Service (Backend)

| Variable | Type | Value / Example |
|---|---|---|
| `SPRING_PROFILES_ACTIVE` | Plain | `prod` |
| `GASTROGIT_ENV` | Plain | `prod` |
| `GASTROGIT_DB_URL` | Secret | `jdbc:postgresql://<host>:<port>/<db>?sslmode=require` |
| `GASTROGIT_DB_USER` | Secret | `avnadmin` |
| `GASTROGIT_DB_PASSWORD` | Secret | `<aiven-password>` |
| `GASTROGIT_JWT_PUBLIC_KEY` | Secret | `-----BEGIN PUBLIC KEY-----\n...\n-----END PUBLIC KEY-----` |
| `GASTROGIT_JWT_PRIVATE_KEY` | Secret | `-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----` |
| `GASTROGIT_JWT_COOKIE_SAME_SITE` | Plain | `None` |
| `GASTROGIT_CORS_ALLOWED_ORIGINS` | Plain | `https://oscaralvarezsanz.github.io` |
| `GASTROGIT_SEED_ENABLED` | Plain | `true` (or `false` for clean DB) |
| `GASTROGIT_OTEL_METRICS_ENABLED` | Plain | `false` |

### GitHub Repository Secrets & Variables (Actions)

| Name | Kind | Value / Example |
|---|---|---|
| `RENDER_DEPLOY_HOOK_URL` | Repository Secret | `https://api.render.com/deploy/srv-xxx?key=yyy` |
| `API_BASE_URL` | Repository Variable (or Secret) | `https://<your-service>.onrender.com` |
| `WEB_BASE_HREF` | Repository Variable (optional) | `/GastroGit/` (default) |
