# Task 06 — Self-Contained Production Containers (`Dockerfile`s, `docker-compose.prod.yml`), Release CI Workflow & Store Readiness Docs

- **Phase:** Phase 5 — MVP Hardening & Release
- **Area:** `backend/Dockerfile`, `app/Dockerfile`, `app/nginx/`, `infra/docker-compose.prod.yml`, `.github/workflows/release.yml`, `docs/release/`
- **Decision Record:** [ADR-005](../../decisions/005-repository-and-delivery-conventions.md), [ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md)
- **Depends On:** [Task 02](02-security-hardening-and-rate-limiting.md), [Task 03](03-opentelemetry-metrics-tracing-and-performance.md), [Task 05](05-app-legal-routes-error-boundary-and-deep-links.md)
- **Suggested Branch:** `feat/infra-containers-and-release-pipeline`

---

## 1. Objective

Deliver the self-contained production packaging, container orchestration, automated GitHub Actions release pipeline, and App Store / Google Play readiness packet specified in `PROJECT_PLAN.md` §5, §7, §8 and [ADR-020 §1](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md):

1. **Multi-Stage `backend/Dockerfile`:** Builds the Spring Boot 4 / Java 21 fat/layered JAR from the monorepo (`api/openapi.yaml` + `backend/`) and runs it as a non-root user on `eclipse-temurin:21-jre-alpine` with `/actuator/health/readiness` healthcheck.
2. **Multi-Stage `app/Dockerfile` & Nginx SPA Config (`app/nginx/default.conf`):** Builds the Flutter Web release bundle (`--dart-define-from-file=env/prod.json`) and serves it behind `nginx:stable-alpine` with:
   - HTML5 history-mode SPA routing (`try_files $uri $uri/ /index.html;`) so deep links like `/oscar/carbonara-clasica/commits/<hash>` and `/account-deletion` resolve cleanly.
   - `/api/` reverse-proxy pass-through to the backend container.
   - `.well-known/apple-app-site-association` (`application/json`) and `.well-known/assetlinks.json` serving.
   - Gzip compression, immutable asset caching for hashed bundles, and no-cache headers on `index.html` and `flutter_service_worker.js`.
3. **Self-Contained Production Stack (`infra/docker-compose.prod.yml`):**
   - Runs `postgres` (`postgres:17-alpine` with `ltree`), `otel-collector` (`otel/opentelemetry-collector-contrib` with `infra/otel/otel-collector-config.yaml`), `backend` (`SPRING_PROFILES_ACTIVE=prod`, OpenTelemetry metrics & traces enabled, ephemeral-safe or pre-generated local prod-test RSA keypair injected via environment defaults), and `web` (Nginx on port `8088`).
4. **Automated Release Workflow (`.github/workflows/release.yml`):**
   - Triggered on version tags (`backend-v*.*.*`, `app-v*.*.*`) or manual `workflow_dispatch`.
   - Builds and verifies:
     1. Backend JAR & Docker image.
     2. Flutter Web production bundle (`flutter build web --release`).
     3. Android release APK & App Bundle (`flutter build apk --release`, `flutter build appbundle --release`).
     4. iOS release archive (`flutter build ios --release --no-codesign` on `macos-latest`).
5. **Bilingual Store Readiness & Compliance Documentation (`docs/release/`):**
   - Store listing copy (`en` & `es`), App Store Privacy Labels & Google Play Data Safety answers, App Review demo credentials & instructions (`@oscar`), age rating questionnaire summary, and production runbook.

---

## 2. Files to Create / Modify

```text
.dockerignore                                                         (CREATE)
backend/
└── Dockerfile                                                        (CREATE)
app/
├── Dockerfile                                                        (CREATE)
├── env/prod.json                                                     (MODIFY/VERIFY)
└── nginx/
    └── default.conf                                                  (CREATE)
infra/
├── docker-compose.prod.yml                                           (CREATE)
└── scripts/
    └── generate-jwt-keys.sh                                          (CREATE)
.github/workflows/
└── release.yml                                                       (CREATE)
docs/release/
├── README.md                                                         (CREATE - Release & Production Runbook)
├── store-listing-en.md                                               (CREATE - App Store & Play Store copy in English)
├── store-listing-es.md                                               (CREATE - App Store & Play Store copy in Spanish)
└── store-compliance-and-privacy.md                                   (CREATE - App Privacy Labels, Play Data Safety, Review Notes)
```

---

## 3. Detailed Specifications

### 3.1 `backend/Dockerfile` (Build Context: Repository Root)

- **Stage 1 (`builder` — `maven:3.9.9-eclipse-temurin-21`):**
  - Copies `api/openapi.yaml` to `/workspace/api/openapi.yaml` and `backend/pom.xml` + `backend/.mvn` + `backend/src` to `/workspace/backend/`.
  - Runs `mvn -f /workspace/backend/pom.xml -B -ntp package -DskipTests`.
- **Stage 2 (`runtime` — `eclipse-temurin:21-jre-alpine`):**
  - Creates non-root system user `gastrogit:gastrogit` (`UID 10001`).
  - Copies `/workspace/backend/target/gastrogit-backend-*.jar` to `/app/app.jar`.
  - Exposes `8080`.
  - `HEALTHCHECK --interval=10s --timeout=3s --retries=6 CMD wget -qO- http://127.0.0.1:8080/actuator/health/readiness || exit 1`
  - `ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75.0", "-jar", "/app/app.jar"]`

---

### 3.2 `app/Dockerfile` & `app/nginx/default.conf`

- **`app/nginx/default.conf`:**
  - Listens on `8080` (non-root friendly).
  - Serves `/usr/share/nginx/html`.
  - `location = /.well-known/apple-app-site-association { default_type application/json; add_header Content-Type application/json; }`
  - `location /api/ { proxy_pass http://backend:8080/api/; proxy_set_header Host $host; proxy_set_header X-Real-IP $remote_addr; proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; proxy_set_header X-Request-Id $request_id; }`
  - `location / { try_files $uri $uri/ /index.html; }`
  - Adds security headers: `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`.

---

### 3.3 `infra/docker-compose.prod.yml`

Orchestrates 4 services with healthchecks and service dependencies:
1. `postgres`: `postgres:17-alpine` with `./postgres/init` (`ltree`).
2. `otel-collector`: `otel/opentelemetry-collector-contrib:0.120.0` mounting `./otel/otel-collector-config.yaml`, exposing `4317` and `4318` internally.
3. `backend`: built from `..` (`dockerfile: backend/Dockerfile`), `SPRING_PROFILES_ACTIVE=prod`, `GASTROGIT_OTEL_METRICS_ENABLED=true`, `GASTROGIT_OTEL_METRICS_ENDPOINT=http://otel-collector:4318/v1/metrics`, `GASTROGIT_OTEL_TRACING_ENDPOINT=http://otel-collector:4318/v1/traces`, and RSA keypair env vars (`GASTROGIT_JWT_PUBLIC_KEY`, `GASTROGIT_JWT_PRIVATE_KEY` with a documented local-compose default keypair so `docker compose -f infra/docker-compose.prod.yml up` works out-of-the-box without external secret setup).
4. `web`: built from `../app` (`dockerfile: Dockerfile`), exposing `8088:8080`, depending on `backend` (`service_healthy`).

---

### 3.4 Store Readiness & Compliance Packet (`docs/release/`)

1. **`docs/release/store-compliance-and-privacy.md`:**
   - Complete checklist mapping every item in `PROJECT_PLAN.md` §8 to its concrete implementation in the repository:
     - Account deletion in-app (`/settings/delete-account`) and web URL (`/account-deletion`).
     - UGC reporting (`POST /api/v1/reports` + `ReportRecipeSheet`) and user blocking (`PUT /api/v1/users/me/blocks/{handle}` + `BlockedChefsScreen`).
     - GDPR data export (`GET /api/v1/users/me/export` + `DataExportSheet`).
     - Exact **Apple App Privacy nutritional label matrix** and **Google Play Data Safety form answers** (Data collected: Account Info [handle, display name, optional email], User Content [recipes, commits]; Encrypted in transit: Yes; Data deletion available: Yes; Used for tracking: No).
     - **App Review notes & demo account** (`@oscar`, password, pre-seeded `oscar/carbonara-clasica` with branches and commits).
2. **`docs/release/store-listing-en.md` & `docs/release/store-listing-es.md`:**
   - App title, subtitle, promotional text, full description, keywords, age rating (`4+` / `Everyone`), and screenshot shot-list in both English and Spanish.

---

## 4. Verification Checklist

Run from the repository root:

```powershell
# Validate Docker Compose production specification
docker compose -f infra/docker-compose.prod.yml config

# Verify web release build
cd app
flutter build web --release --dart-define-from-file=env/prod.json
```

- [ ] `backend/Dockerfile`, `app/Dockerfile`, and `infra/docker-compose.prod.yml` validate cleanly.
- [ ] `.github/workflows/release.yml` is valid YAML and covers Backend, Web, Android, and iOS release builds.
- [ ] All 4 store readiness & runbook files in `docs/release/` are complete and linked from `README.md` / `PROJECT_PLAN.md`.
