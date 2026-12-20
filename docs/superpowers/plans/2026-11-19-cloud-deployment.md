# GastroGit Cloud Deployment Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Prepare GastroGit for manual, tag-driven cloud deployment using GitHub Pages (Flutter Web), Render.com (Spring Boot Docker), and Aiven.io (PostgreSQL 17 with `ltree`), with all secrets injected via environment variables.

**Architecture:** The backend runs as a Dockerized Render Web Service (`autoDeploy: false`) respecting Render's dynamic `PORT`, proxy headers (`X-Forwarded-*`), `SameSite=None; Secure` cookies, and SSL JDBC connections to Aiven PostgreSQL. The frontend builds for GitHub Pages under `/GastroGit/` with a `404.html` SPA fallback and persists the backend's JSON `refreshToken` on Web as a cross-origin fallback when browsers block third-party cookies. GitHub Actions (`.github/workflows/release.yml`) orchestrates both deployments on `backend-v*.*.*` and `app-v*.*.*` tags.

**Tech Stack:** Spring Boot 4.1.1 (Java 21), Flyway, Docker, Flutter Web (Riverpod, Dio, GoRouter, SharedPreferences), GitHub Actions, GitHub Pages, Render Blueprint (`render.yaml`), Aiven PostgreSQL.

**Spec:** `docs/superpowers/specs/2026-11-19-cloud-deployment-design.md`

## Global Constraints

- **No secrets in git:** `env/prod.json`, `application-prod.yml`, `render.yaml`, and `.github/workflows/release.yml` must never contain real database passwords, RSA private keys, or Render deploy hook tokens.
- **Backward compatibility:** Local development and `infra/docker-compose.prod.yml` must remain 100% functional (`GASTROGIT_OTEL_METRICS_ENABLED: "true"` in compose, `Strict` SameSite default in local `application.yml`).
- **Tag-driven deploys:** Render `autoDeploy` must be `false`; deployments trigger only via `backend-v*.*.*` / `app-v*.*.*` tags or `workflow_dispatch`.
- **Architecture rules:** Keep backend formatting compliant with Spotless (`mvn spotless:check`) and Flutter imports compliant with `app/test/architecture/import_rules_test.dart`.

## Review Focus

- **Single-line escaped PEM keys in Render env vars:** Pasting `GASTROGIT_JWT_PUBLIC_KEY` / `GASTROGIT_JWT_PRIVATE_KEY` from `infra/scripts/generate-jwt-keys.sh` (which outputs literal `\n` characters) must parse without `IllegalArgumentException` in `JwtRsaKeyConfig`.
- **Null or blank `SameSite` config:** `JwtProperties` and `RefreshTokenCookieHelper` must default safely to `"Strict"` if `GASTROGIT_JWT_COOKIE_SAME_SITE` is null or blank rather than emitting an invalid `SameSite=` header.
- **Cross-origin Web refresh when third-party cookies are blocked:** On Web, `AuthRepository` and `AuthInterceptor` must still function if `tokenStorage.readRefreshToken()` returns `null` (falling back to the browser cookie) AND must send `RefreshRequest(refreshToken: ...)` when a fallback token is stored.
- **GitHub Pages subpath + deep-link refresh:** Flutter Web build in CI must use `--base-href` (`/GastroGit/`), copy `index.html` to `404.html`, and include `.nojekyll`.
- **Render deploy hook skipped safely when unconfigured:** `backend-release` job in `.github/workflows/release.yml` must only call `curl` on `RENDER_DEPLOY_HOOK_URL` when the secret is non-empty so tag/manual dry-runs don't fail on missing secrets.

---

### Task 1: Backend Cloud Runtime Config & Escaped PEM Key Parsing

**Files:**
- Modify: `backend/src/main/resources/application.yml`
- Modify: `backend/src/main/resources/application-prod.yml`
- Modify: `backend/src/main/java/com/gastrogit/identity/infrastructure/config/JwtRsaKeyConfig.java`
- Test: `backend/src/test/java/com/gastrogit/identity/infrastructure/config/JwtRsaKeyConfigProdTest.java`

**Interfaces:**
- Consumes: `JwtProperties` (existing record in `com.gastrogit.identity.infrastructure.config`)
- Produces:
  - `server.port=${PORT:8080}` and `server.forward-headers-strategy=framework` in `application.yml`
  - `gastrogit.seed.enabled=${GASTROGIT_SEED_ENABLED:true}` and `management.otlp.metrics.export.enabled=${GASTROGIT_OTEL_METRICS_ENABLED:false}` in `application-prod.yml`
  - `JwtRsaKeyConfig.rsaKey(JwtProperties)` supporting literal `\n` escapes in PEM strings

- [ ] **Step 1: Write failing test for single-line escaped `\n` PEM keys in `JwtRsaKeyConfigProdTest.java`**

Add a test in `backend/src/test/java/com/gastrogit/identity/infrastructure/config/JwtRsaKeyConfigProdTest.java` that generates a 2048-bit RSA keypair, formats both PEMs as single-line strings with literal `\\n` (matching `infra/scripts/generate-jwt-keys.sh`), passes them to `JwtProperties`, and asserts `config.rsaKey(properties)` returns a non-null `RSAKey` with the expected `keyID`.

```java
@Test
@DisplayName("parses single-line PEM keys containing literal \\n escapes")
void parsesEscapedNewlinePemKeys() throws Exception {
    KeyPairGenerator kpg = KeyPairGenerator.getInstance("RSA");
    kpg.initialize(2048);
    KeyPair kp = kpg.generateKeyPair();
    String pub = "-----BEGIN PUBLIC KEY-----\\n"
            + Base64.getMimeEncoder(64, "\\n".getBytes(StandardCharsets.US_ASCII))
                    .encodeToString(kp.getPublic().getEncoded())
            + "\\n-----END PUBLIC KEY-----\\n";
    String priv = "-----BEGIN PRIVATE KEY-----\\n"
            + Base64.getMimeEncoder(64, "\\n".getBytes(StandardCharsets.US_ASCII))
                    .encodeToString(kp.getPrivate().getEncoded())
            + "\\n-----END PRIVATE KEY-----\\n";

    JwtProperties properties = new JwtProperties("gastrogit-prod-1", pub, priv, false, true);
    RSAKey rsaKey = config.rsaKey(properties);
    assertThat(rsaKey).isNotNull();
    assertThat(rsaKey.getKeyID()).isEqualTo("gastrogit-prod-1");
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `mvn -f backend/pom.xml -Dtest=JwtRsaKeyConfigProdTest test`
Expected: FAIL with `IllegalArgumentException: Failed to parse RSA public key PEM` (because literal `\n` leaves `n` characters after `replaceAll("\\s+", "")`).

- [ ] **Step 3: Update `JwtRsaKeyConfig.java` to unescape literal `\\n` before stripping whitespace**

In `parsePublicKey(String pem)` and `parsePrivateKey(String pem)` in `backend/src/main/java/com/gastrogit/identity/infrastructure/config/JwtRsaKeyConfig.java`, chain `.replace("\\n", "")` before `.replaceAll("\\s+", "")`.

- [ ] **Step 4: Run test to verify it passes**

Run: `mvn -f backend/pom.xml -Dtest=JwtRsaKeyConfigProdTest test`
Expected: PASS (3 tests passing).

- [ ] **Step 5: Update `application.yml` and `application-prod.yml` for Render & Aiven**

In `backend/src/main/resources/application.yml` under `server:` add:
```yaml
server:
  port: ${PORT:8080}
  forward-headers-strategy: framework
  shutdown: graceful
```
And under `gastrogit.security.jwt:` add:
```yaml
      cookie-same-site: ${GASTROGIT_JWT_COOKIE_SAME_SITE:Strict}
```
And under `gastrogit.security.cors.allowed-origin-patterns` keep `${GASTROGIT_CORS_ALLOWED_ORIGINS:http://localhost:*,http://127.0.0.1:*}`.

In `backend/src/main/resources/application-prod.yml`:
- Change `management.otlp.metrics.export.enabled` to `${GASTROGIT_OTEL_METRICS_ENABLED:false}`.
- Change `gastrogit.seed.enabled` to `${GASTROGIT_SEED_ENABLED:true}`.
- Under `gastrogit.security.jwt:` add `cookie-same-site: ${GASTROGIT_JWT_COOKIE_SAME_SITE:None}`.

- [ ] **Step 6: Verify Spotless formatting and commit**

Run: `mvn -f backend/pom.xml spotless:check`
Expected: PASS.
```bash
git add backend/src/main/resources/application.yml backend/src/main/resources/application-prod.yml backend/src/main/java/com/gastrogit/identity/infrastructure/config/JwtRsaKeyConfig.java backend/src/test/java/com/gastrogit/identity/infrastructure/config/JwtRsaKeyConfigProdTest.java
git commit -m "chore(backend): configure cloud port, proxy headers, OTLP default, and escaped PEM parsing"
```

---

### Task 2: Configurable `SameSite` Cookie Policy in Backend

**Files:**
- Modify: `backend/src/main/java/com/gastrogit/identity/infrastructure/config/JwtProperties.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/infrastructure/in/web/RefreshTokenCookieHelper.java`
- Modify: `backend/src/main/java/com/gastrogit/identity/infrastructure/in/web/IdentityController.java`
- Test: `backend/src/test/java/com/gastrogit/identity/infrastructure/in/web/RefreshTokenCookieHelperTest.java`

**Interfaces:**
- Consumes: `JwtProperties.cookieSameSite()`
- Produces:
  - `JwtProperties(String kid, String publicKey, String privateKey, Boolean allowEphemeralKeyGeneration, Boolean secureCookie, String cookieSameSite)` + 5-arg delegating constructor defaulting `cookieSameSite` to `"Strict"`
  - `RefreshTokenCookieHelper.createCookie(String rawRefreshToken, boolean secure, String sameSite)`
  - `RefreshTokenCookieHelper.createClearCookie(boolean secure, String sameSite)`

- [ ] **Step 1: Write failing tests in `RefreshTokenCookieHelperTest.java`**

Add tests in `backend/src/test/java/com/gastrogit/identity/infrastructure/in/web/RefreshTokenCookieHelperTest.java` verifying:
- `helper.createCookie("test_token_123", true, "None")` produces `SameSite=None` and `Secure=true`.
- `helper.createClearCookie(true, "None")` produces `SameSite=None`, `Secure=true`, `Max-Age=0`.
- `helper.createCookie("test_token_123", false, null)` and `helper.createCookie("test_token_123", false, "  ")` fall back to `SameSite=Strict`.

- [ ] **Step 2: Run test to verify it fails**

Run: `mvn -f backend/pom.xml -Dtest=RefreshTokenCookieHelperTest test`
Expected: FAIL (compilation error: 3-arg `createCookie` and 2-arg `createClearCookie` do not exist).

- [ ] **Step 3: Implement `cookieSameSite` in `JwtProperties`, `RefreshTokenCookieHelper`, and `IdentityController`**

- In `JwtProperties.java`: add `String cookieSameSite` component; in compact constructor, default to `"Strict"` if `null` or blank; add 5-arg delegating constructor `public JwtProperties(String kid, String publicKey, String privateKey, Boolean allowEphemeralKeyGeneration, Boolean secureCookie)` passing `"Strict"`.
- In `RefreshTokenCookieHelper.java`:
  - Keep `createCookie(String rawRefreshToken, boolean secure)` delegating to `createCookie(rawRefreshToken, secure, "Strict")`.
  - Add `createCookie(String rawRefreshToken, boolean secure, String sameSite)` normalizing `sameSite` (default `"Strict"` if null/blank).
  - Keep `createClearCookie(boolean secure)` delegating to `createClearCookie(secure, "Strict")`.
  - Add `createClearCookie(boolean secure, String sameSite)` normalizing `sameSite` (default `"Strict"` if null/blank).
- In `IdentityController.java`: pass `jwtProperties.cookieSameSite()` into `cookieHelper.createCookie(..., isSecureCookie(), jwtProperties.cookieSameSite())` (in `register`, `login`, `refreshAccessToken`) and `cookieHelper.createClearCookie(isSecureCookie(), jwtProperties.cookieSameSite())` (in `logout`, `deleteCurrentUser`).

- [ ] **Step 4: Run tests and Spotless check**

Run: `mvn -f backend/pom.xml -Dtest=RefreshTokenCookieHelperTest,JwtRsaKeyConfigProdTest test spotless:check`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add backend/src/main/java/com/gastrogit/identity/infrastructure/config/JwtProperties.java backend/src/main/java/com/gastrogit/identity/infrastructure/in/web/RefreshTokenCookieHelper.java backend/src/main/java/com/gastrogit/identity/infrastructure/in/web/IdentityController.java backend/src/test/java/com/gastrogit/identity/infrastructure/in/web/RefreshTokenCookieHelperTest.java
git commit -m "feat(auth): make refresh cookie SameSite attribute configurable"
```

---

### Task 3: Cross-Origin Web Refresh Token Fallback in Flutter App

**Files:**
- Modify: `app/lib/core/storage/token_storage.dart`
- Modify: `app/lib/core/network/dio_provider.dart`
- Modify: `app/lib/features/auth/data/auth_repository.dart`
- Modify: `app/lib/core/network/interceptors/auth_interceptor.dart`
- Test: `app/test/core/storage/token_storage_test.dart`
- Test: `app/test/features/auth/data/auth_repository_test.dart`
- Test: `app/test/core/network/interceptors/auth_interceptor_test.dart`

**Interfaces:**
- Consumes: `SharedPreferences` (already provided via `sharedPreferencesProvider` in `bootstrap.dart`)
- Produces:
  - `TokenStorage.create({FlutterSecureStorage? secureStorage, SharedPreferences? sharedPreferences, bool isWeb = kIsWeb})`
  - `WebMemoryTokenStorage({SharedPreferences? sharedPreferences})` persisting `gastrogit.web.refresh_token` when `SharedPreferences` is supplied (and falling back to in-memory field if `sharedPreferences == null`)
  - `AuthRepository` and `AuthInterceptor` persisting `refreshToken` on Web when returned in JSON and sending `{'refreshToken': storedRefreshToken}` when non-empty (falling back to empty body/cookie when `null`)

- [ ] **Step 1: Write failing unit tests for Web refresh token fallback**

- In `app/test/core/storage/token_storage_test.dart`:
  - Update `WebMemoryTokenStorage` tests: `writeRefreshToken('web_refresh_123')` stores the token and `readRefreshToken()` returns `'web_refresh_123'`; `clear()` clears both `accessToken` and `refreshToken` (and also test with `SharedPreferences.setMockInitialValues({})` + `await SharedPreferences.getInstance()` to verify persistence across instances).
- In `app/test/features/auth/data/auth_repository_test.dart`:
  - Update `stores access token but does not persist refresh token on web` -> `stores access token and persists fallback refresh token on web` verifying `mockTokenStorage.writeRefreshToken('raw-refresh-token-456')` is called on Web `signIn` and `signUp`.
  - Add test in `AuthRepository.restoreSession`: when `isWeb: true` and `readRefreshToken()` returns `'web-fallback-token'`, `refreshAccessToken` is called with `RefreshRequest(refreshToken: 'web-fallback-token')`; when `readRefreshToken()` returns `null`, `refreshAccessToken` is still attempted (cookie fallback).
- In `app/test/core/network/interceptors/auth_interceptor_test.dart`:
  - Add test `web 401 refresh sends stored fallback refreshToken when available and persists rotated token`.

- [ ] **Step 2: Run Flutter tests to verify they fail**

Run: `flutter test test/core/storage/token_storage_test.dart test/features/auth/data/auth_repository_test.dart test/core/network/interceptors/auth_interceptor_test.dart` (from `app/`)
Expected: FAIL on the new/updated Web assertions.

- [ ] **Step 3: Implement Web fallback persistence in `token_storage.dart`, `dio_provider.dart`, `auth_repository.dart`, and `auth_interceptor.dart`**

- In `app/lib/core/storage/token_storage.dart`:
  - Update `TokenStorage.create` to accept optional `SharedPreferences? sharedPreferences` and pass it to `WebMemoryTokenStorage(sharedPreferences: sharedPreferences)`.
  - In `WebMemoryTokenStorage`, store `_refreshToken` in memory and, if `_sharedPreferences != null`, also persist/read/remove key `'gastrogit.web.refresh_token'`.
- In `app/lib/core/network/dio_provider.dart`:
  - In `tokenStorage(Ref ref)`, watch `sharedPreferencesProvider` and pass `sharedPreferences: ref.watch(sharedPreferencesProvider)` to `TokenStorage.create(...)`.
- In `app/lib/features/auth/data/auth_repository.dart`:
  - In `signIn` and `signUp`: persist `data.refreshToken` via `_tokenStorage.writeRefreshToken(data.refreshToken)` on Web too when non-null and non-empty.
  - In `restoreSession`: on Web, read `storedRefreshToken = await _tokenStorage.readRefreshToken()`; call `_identityApi.refreshAccessToken(refreshRequest: storedRefreshToken != null && storedRefreshToken.isNotEmpty ? RefreshRequest(refreshToken: storedRefreshToken) : null)`; if response includes a non-empty `data.refreshToken`, persist it via `_tokenStorage.writeRefreshToken(data.refreshToken)`.
  - In `signOut`: read `storedRefreshToken = await _tokenStorage.readRefreshToken()` regardless of `isWeb` so `logout` also sends the fallback token if present.
- In `app/lib/core/network/interceptors/auth_interceptor.dart`:
  - On 401 refresh: read `storedRefreshToken = await tokenStorage.readRefreshToken()`; if `!isWeb && (storedRefreshToken == null || storedRefreshToken.isEmpty)` trigger session expired; otherwise send `{'refreshToken': storedRefreshToken}` when `storedRefreshToken != null && storedRefreshToken.isNotEmpty`, else `{}` (cookie fallback); if response contains `refresh`, call `await tokenStorage.writeRefreshToken(refresh)`.

- [ ] **Step 4: Run Flutter tests and analyzer**

Run (from `app/`):
- `flutter analyze`
- `flutter test test/core/storage/token_storage_test.dart test/features/auth/data/auth_repository_test.dart test/core/network/interceptors/auth_interceptor_test.dart test/architecture/import_rules_test.dart`
Expected: PASS with 0 analyzer issues.

- [ ] **Step 5: Commit**

```bash
git add app/lib/core/storage/token_storage.dart app/lib/core/network/dio_provider.dart app/lib/features/auth/data/auth_repository.dart app/lib/core/network/interceptors/auth_interceptor.dart app/test/core/storage/token_storage_test.dart app/test/features/auth/data/auth_repository_test.dart app/test/core/network/interceptors/auth_interceptor_test.dart
git commit -m "feat(app): add cross-origin web refresh token fallback for strict cookie browsers"
```

---

### Task 4: Render Blueprint (`render.yaml`) and Tag-Driven GitHub Pages + Render Workflow

**Files:**
- Create: `render.yaml`
- Modify: `.github/workflows/release.yml`

**Interfaces:**
- Consumes: `backend/Dockerfile`, `app/env/prod.json`, GitHub Secrets (`RENDER_DEPLOY_HOOK_URL`), GitHub Variables (`API_BASE_URL`, `WEB_BASE_HREF`)
- Produces:
  - `render.yaml` blueprint at repository root
  - `.github/workflows/release.yml` deploying Web to GitHub Pages on `app-v*.*.*` and triggering Render Deploy Hook on `backend-v*.*.*`

- [ ] **Step 1: Create `render.yaml` at repository root**

Include a single `web` service (`name: gastrogit-backend`, `runtime: docker`, `dockerfilePath: ./backend/Dockerfile`, `dockerContext: .`, `autoDeploy: false`, `healthCheckPath: /actuator/health/readiness`) with:
- Plain env vars: `SPRING_PROFILES_ACTIVE: prod`, `GASTROGIT_ENV: prod`, `GASTROGIT_JWT_COOKIE_SAME_SITE: None`, `GASTROGIT_OTEL_METRICS_ENABLED: "false"`, `GASTROGIT_SEED_ENABLED: "true"`.
- Secret placeholders (`sync: false`): `GASTROGIT_DB_URL`, `GASTROGIT_DB_USER`, `GASTROGIT_DB_PASSWORD`, `GASTROGIT_JWT_PUBLIC_KEY`, `GASTROGIT_JWT_PRIVATE_KEY`, `GASTROGIT_CORS_ALLOWED_ORIGINS`.

- [ ] **Step 2: Update `.github/workflows/release.yml`**

1. In `backend-release`:
   - Add step `Trigger Render Deploy Hook` with `if: ${{ secrets.RENDER_DEPLOY_HOOK_URL != '' }}` running `curl -fsSL -X POST "${{ secrets.RENDER_DEPLOY_HOOK_URL }}"`.
2. In `app-web-android-release`:
   - Update `Build Flutter Web release` step to pass `--base-href "${{ vars.WEB_BASE_HREF || '/GastroGit/' }}"` and `--dart-define=API_BASE_URL="${{ vars.API_BASE_URL || 'https://api.gastrogit.com' }}"`.
   - Add step `Prepare GitHub Pages SPA fallback` in `app/build/web`:
     ```bash
     cp build/web/index.html build/web/404.html
     touch build/web/.nojekyll
     ```
   - Upload `app/build/web/` with `actions/upload-pages-artifact@v3` (when `github.ref` starts with `refs/tags/app-v` or `inputs.target == 'all' || inputs.target == 'app'`).
3. Add `deploy-github-pages` job:
   - `needs: app-web-android-release`
   - `permissions: { contents: read, pages: write, id-token: write }`
   - `environment: { name: github-pages, url: ${{ steps.deployment.outputs.page_url }} }`
   - Runs `actions/deploy-pages@v4` (with `id: deployment`).

- [ ] **Step 3: Validate YAML syntax**

Run: `python -c "import yaml; yaml.safe_load(open('render.yaml')); yaml.safe_load(open('.github/workflows/release.yml'))"` (or PowerShell / GitHub workflow check if Python+PyYAML is installed).
Expected: Exits 0 without syntax errors.

- [ ] **Step 4: Commit**

```bash
git add render.yaml .github/workflows/release.yml
git commit -m "ci(release): add render.yaml blueprint and GitHub Pages + Render tag deployment"
```

---

### Task 5: Production Deployment Runbook & Full Verification

**Files:**
- Modify: `docs/release/README.md`

- [ ] **Step 1: Update `docs/release/README.md` with Cloud Deployment Guide**

Add a `## 3. Cloud Deployment (Aiven + Render + GitHub Pages)` section covering:
1. **Aiven PostgreSQL:** Create PostgreSQL service, copy JDBC URL with `?sslmode=require`, `avnadmin` user and password (Flyway enables `ltree` automatically on boot).
2. **Render Web Service:** Connect repository using `render.yaml` (`autoDeploy: false`), generate RSA keys via `./infra/scripts/generate-jwt-keys.sh`, fill in `GASTROGIT_DB_*`, `GASTROGIT_JWT_*`, `GASTROGIT_CORS_ALLOWED_ORIGINS=https://oscaralvarezsanz.github.io`, and copy the **Deploy Hook URL** from Render Settings.
3. **GitHub Repository Settings:**
   - **Settings -> Pages -> Source:** `GitHub Actions`.
   - **Settings -> Secrets and variables -> Actions:**
     - Secret `RENDER_DEPLOY_HOOK_URL`: Render Deploy Hook URL.
     - Variable `API_BASE_URL`: `https://<your-service>.onrender.com`.
     - Variable `WEB_BASE_HREF` (optional): `/GastroGit/`.
4. **Triggering Releases by Tag:**
   - Backend: `git tag backend-v1.0.0 && git push origin backend-v1.0.0`
   - Frontend: `git tag app-v1.0.0 && git push origin app-v1.0.0`

- [ ] **Step 2: Run full backend unit/architecture tests & Spotless check**

Run: `mvn -f backend/pom.xml -B -ntp test spotless:check`
Expected: All unit/architecture tests pass and Spotless formatting passes.

- [ ] **Step 3: Run full Flutter analyzer and test suite**

Run (from `app/`):
- `flutter analyze`
- `flutter test --exclude-tags golden`
Expected: Zero analyzer errors/warnings and all non-golden tests pass.

- [ ] **Step 4: Commit documentation**

```bash
git add docs/release/README.md
git commit -m "docs(release): document Aiven, Render, and GitHub Pages cloud deployment setup"
```
