# API Client, Networking & Offline Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Generate the OpenAPI Dart Dio client (`gastrogit_api`), build a production-grade Dio networking pipeline with platform-aware token storage, single-flight 401 token refresh, RFC 9457 Problem Details error mapping, idempotent GET retries, offline HTTP response caching, and connectivity monitoring with an animated offline banner.

**Architecture:** Contract-first API client generated from `/api/openapi.yaml` into committed package `app/packages/gastrogit_api`. Configured Dio client provided via Riverpod (`dioProvider`, `gastroGitApiProvider`) with a chain of custom interceptors (`AuthInterceptor`, `ProblemDetailsInterceptor`, `RetryInterceptor`, and `DioCacheInterceptor`). Platform token storage (`TokenStorage`) abstracts `flutter_secure_storage` on mobile from cookie-based credentials on web. Connectivity and offline state are managed through `ConnectivityController` and displayed via `OfflineBannerHost`.

**Tech Stack:** Dart 3.10 / Flutter 3.37, `@openapitools/openapi-generator-cli` (`dart-dio` + `json_serializable`), `dio: ^5.7.0`, `dio_cache_interceptor: ^3.5.1`, `dio_cache_interceptor_hive_store: ^4.0.0`, `flutter_secure_storage: ^10.3.4`, `connectivity_plus: ^7.3.2`, `path_provider: ^2.1.5`, `flutter_riverpod: ^2.6.1`, `mocktail: ^1.0.4`.

**Spec:** `docs/tasks/phase-3/07-api-client-networking-offline.md`

## Global Constraints

- **Contract-first & drift-checked:** `app/packages/gastrogit_api/` is generated from `/api/openapi.yaml` using `@openapitools/openapi-generator-cli` with `generatorName: dart-dio` and `serializationLibrary: json_serializable`. Generated code is committed; CI checks zero diff.
- **DTO isolation:** Feature UI and presentation layers must never import `package:gastrogit_api/gastrogit_api.dart`. Only `lib/core/network/` and `lib/features/*/data/` may import `gastrogit_api` (enforced via `app/test/architecture/import_rules_test.dart`).
- **Zero refresh token exposure on Web (ADR-014 / ADR-018):** On iOS/Android, refresh token is stored in `flutter_secure_storage`. On Web (`kIsWeb`), refresh token in response body is ignored; Dio uses `BrowserHttpClientAdapter(withCredentials: true)` so the `HttpOnly` `gastrogit_refresh_token` cookie is transmitted automatically.
- **Access tokens are in-memory only:** Kept in memory across all platforms, never written to disk or browser local storage.
- **Single-flight refresh:** Concurrent `401 AUTHENTICATION_FAILED` errors trigger exactly 1 call to `POST /api/v1/auth/refresh`. Subsequent or concurrent callers await that result and retry once.
- **Retry safety:** Only `GET` requests failover with exponential backoff on network errors or `502/503/504`. Mutating methods (`POST`, `PUT`, `PATCH`, `DELETE`) are never retried automatically.
- **Cache scope:** Caching applies only to `GET /api/v1/recipes/**` and `GET /api/v1/explore/**` with `hitCacheOnErrorExcept: [401, 403, 404]`. Auth and personal endpoints (`/api/v1/auth/**`, `/api/v1/users/me`) are never cached.

## Review Focus

1. **Concurrent 401 refresh single-flight:** When multiple requests fail simultaneously with `401 AUTHENTICATION_FAILED`, only one refresh request must hit the network, and all waiting requests must be retried with the new token.
2. **TOKEN_COMPROMISED handling:** When a `401` response has `errorCode == 'TOKEN_COMPROMISED'`, the client must not attempt a refresh call; it must clear storage and cache immediately and notify `onSessionCompromised`.
3. **Web credentials transport:** Web requests must use `BrowserHttpClientAdapter(withCredentials: true)` without storing the refresh token in memory or storage, whereas mobile must explicitly store the refresh token and pass it in `RefreshRequest`.
4. **Idempotency of retries:** Non-GET requests (such as recipe creation or commit push) that fail with network timeout or 503 must never be re-issued by `RetryInterceptor`.
5. **Offline banner visibility and semantics:** When offline status changes, `OfflineBannerHost` must display `GgBanner` with `GgTone.warning` and `AppLocalizations.offlineBanner` using animated expansion and proper semantics live region.

---

### Task 1: OpenAPI Generator Tooling & Client Package Generation

**Files:**
- Create: `app/tool/openapi/config.yaml`
- Create: `app/tool/openapi/generate_api.ps1`
- Create: `app/tool/openapi/generate_api.sh`
- Create: `app/packages/gastrogit_api/` (generated)
- Modify: `.github/workflows/ci.yml`

**Interfaces:**
- Produces: `package:gastrogit_api/gastrogit_api.dart` exposing `GastroGitApi`, generated API classes (`IdentityApi`, `RecipesApi`, `CommitsApi`, `BranchesApi`, `DiscoveryApi`), and DTO models.

- [ ] **Step 1: Create OpenAPI generator configuration**
  Create `app/tool/openapi/config.yaml`:
  ```yaml
  generatorName: dart-dio
  inputSpec: ../../../api/openapi.yaml
  outputDir: ../../packages/gastrogit_api
  additionalProperties:
    pubName: gastrogit_api
    pubLibrary: gastrogit_api
    serializationLibrary: json_serializable
    nullableFields: true
    dateLibrary: core
  ```

- [ ] **Step 2: Create PowerShell and Bash generation scripts**
  Create `app/tool/openapi/generate_api.ps1` and `app/tool/openapi/generate_api.sh` that:
  1. Invoke OpenAPI Generator CLI (`npx --yes @openapitools/openapi-generator-cli generate -c ...`)
  2. Navigate into `app/packages/gastrogit_api`
  3. Run `dart pub get`
  4. Run `dart run build_runner build --delete-conflicting-outputs`
  5. Run `dart format .`

- [ ] **Step 3: Execute generation script to produce `gastrogit_api`**
  Run: `pwsh app/tool/openapi/generate_api.ps1`
  Verify `app/packages/gastrogit_api/pubspec.yaml` and `app/packages/gastrogit_api/lib/` exist and compile cleanly.

- [ ] **Step 4: Update CI workflow to verify generated client is up to date**
  In `.github/workflows/ci.yml`, add a step before `flutter analyze` in the `app` job:
  ```yaml
  - name: Verify generated API client is committed and up to date
    run: |
      chmod +x tool/openapi/generate_api.sh
      ./tool/openapi/generate_api.sh
      git diff --exit-code packages/gastrogit_api
  ```

- [ ] **Step 5: Commit generated package and scripts**
  ```bash
  git add app/tool/openapi app/packages/gastrogit_api .github/workflows/ci.yml
  git commit -m "feat(network): generate gastrogit_api client package and CI drift check"
  ```

---

### Task 2: App Dependencies, Architecture Import Rules & Result Model

**Files:**
- Modify: `app/pubspec.yaml`
- Modify: `app/test/architecture/import_rules_test.dart`
- Create: `app/lib/core/network/api_call_guard.dart`
- Create: `app/test/core/network/api_call_guard_test.dart`

**Interfaces:**
- Consumes: `AppFailure` from `package:gastrogit/core/errors/app_failure.dart`.
- Produces:
  - `sealed class Result<T, E>` with `Ok<T, E>(this.value)` and `Err<T, E>(this.error)`.
  - `Future<Result<T, AppFailure>> guardApiCall<T>(Future<T> Function() call)`.

- [ ] **Step 1: Add networking and storage dependencies to `app/pubspec.yaml`**
  Add dependencies:
  - `gastrogit_api: path: ./packages/gastrogit_api`
  - `dio: ^5.7.0`
  - `dio_cache_interceptor: ^3.5.1`
  - `dio_cache_interceptor_hive_store: ^4.0.0`
  - `flutter_secure_storage: ^10.3.4`
  - `connectivity_plus: ^7.3.2`
  - `path_provider: ^2.1.5`
  Run: `cd app; flutter pub get`

- [ ] **Step 2: Write failing architecture test for `package:gastrogit_api` imports**
  In `app/test/architecture/import_rules_test.dart`:
  Add test `'only core/network and features/*/data may import package:gastrogit_api'` checking all `.dart` files in `lib/`.
  Verify test runs and passes with current codebase.

- [ ] **Step 3: Write unit tests for `Result` and `guardApiCall`**
  In `app/test/core/network/api_call_guard_test.dart`:
  - When `call()` returns `T`, returns `Ok(T)`.
  - When `call()` throws `DioException` with `error is AppFailure`, returns `Err(error)`.
  - When `call()` throws generic `Exception`, returns `Err(UnknownFailure())`.

- [ ] **Step 4: Implement `Result` and `guardApiCall` in `app/lib/core/network/api_call_guard.dart`**
  Implement `sealed class Result<T, E>`, `final class Ok<T, E>`, `final class Err<T, E>`, and `guardApiCall`.

- [ ] **Step 5: Run tests and commit**
  Run: `cd app; flutter test test/core/network/api_call_guard_test.dart test/architecture/import_rules_test.dart`
  ```bash
  git add app/pubspec.yaml app/pubspec.lock app/lib/core/network/api_call_guard.dart app/test/core/network/api_call_guard_test.dart app/test/architecture/import_rules_test.dart
  git commit -m "feat(network): add dependencies, import rules, and guardApiCall Result utility"
  ```

---

### Task 3: Token Storage & Platform Conditional Web Credentials

**Files:**
- Create: `app/lib/core/storage/token_storage.dart`
- Create: `app/lib/core/network/web_credentials_stub.dart`
- Create: `app/lib/core/network/web_credentials_web.dart`
- Create: `app/test/core/storage/token_storage_test.dart`

**Interfaces:**
- Consumes: `flutter_secure_storage.FlutterSecureStorage`, `dio.HttpClientAdapter`.
- Produces:
  - `abstract interface class TokenStorage`:
    - `String? get accessToken`
    - `void setAccessToken(String? token)`
    - `Future<String?> readRefreshToken()`
    - `Future<void> writeRefreshToken(String? token)`
    - `Future<void> clear()`
  - `class MobileSecureTokenStorage implements TokenStorage`
  - `class WebMemoryTokenStorage implements TokenStorage`
  - `HttpClientAdapter createPlatformHttpClientAdapter({bool withCredentials = true})`

- [ ] **Step 1: Write failing unit test for `TokenStorage`**
  In `app/test/core/storage/token_storage_test.dart`:
  - Test `MobileSecureTokenStorage`:
    - Synchronous `accessToken` setter/getter in memory.
    - `readRefreshToken()` delegates to secure storage key `gastrogit.refresh_token`.
    - `writeRefreshToken(token)` writes or deletes if null.
    - `clear()` resets memory `accessToken` and deletes secure storage key.
  - Test `WebMemoryTokenStorage`:
    - Synchronous `accessToken` setter/getter in memory.
    - `readRefreshToken()` always returns `null`.
    - `writeRefreshToken(...)` is a no-op.
    - `clear()` clears `accessToken`.

- [ ] **Step 2: Implement `TokenStorage` and platform classes**
  In `app/lib/core/storage/token_storage.dart`:
  - Implement `TokenStorage`, `MobileSecureTokenStorage` (configured with `AndroidOptions(encryptedSharedPreferences: true)` and `IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device)`), and `WebMemoryTokenStorage`.
  - Factory constructor `TokenStorage.create({FlutterSecureStorage? secureStorage, bool isWeb = kIsWeb})`.

- [ ] **Step 3: Implement conditional Web adapter helper**
  - In `app/lib/core/network/web_credentials_stub.dart`:
    `HttpClientAdapter createPlatformHttpClientAdapter({bool withCredentials = true}) => IOHttpClientAdapter();`
  - In `app/lib/core/network/web_credentials_web.dart`:
    `HttpClientAdapter createPlatformHttpClientAdapter({bool withCredentials = true}) => BrowserHttpClientAdapter(withCredentials: withCredentials);`
  - In `app/lib/core/network/web_credentials.dart`:
    Conditional export: `export 'web_credentials_stub.dart' if (dart.library.js_interop) 'web_credentials_web.dart';` (or `dart.library.html`).

- [ ] **Step 4: Run unit tests to verify they pass**
  Run: `cd app; flutter test test/core/storage/token_storage_test.dart`
  Expected: PASS.

- [ ] **Step 5: Commit**
  ```bash
  git add app/lib/core/storage/token_storage.dart app/lib/core/network/web_credentials* app/test/core/storage/token_storage_test.dart
  git commit -m "feat(storage): implement platform-aware TokenStorage and web credentials adapter"
  ```

---

### Task 4: Problem Details & Retry Interceptors

**Files:**
- Create: `app/lib/core/network/interceptors/problem_details_interceptor.dart`
- Create: `app/lib/core/network/interceptors/retry_interceptor.dart`
- Create: `app/test/core/network/interceptors/problem_details_interceptor_test.dart`
- Create: `app/test/core/network/interceptors/retry_interceptor_test.dart`

**Interfaces:**
- Consumes: `AppFailure` from `app/lib/core/errors/app_failure.dart`.
- Produces:
  - `class ProblemDetailsInterceptor extends Interceptor`: Maps `DioException` to `AppFailure` attached to `DioException.error`.
  - `class RetryInterceptor extends Interceptor`: Retries idempotent `GET` requests on connection/timeout or `502/503/504` up to 3 attempts with exponential backoff (`300 ms * 2^attempt`).

- [ ] **Step 1: Write table-driven unit tests for `ProblemDetailsInterceptor`**
  In `app/test/core/network/interceptors/problem_details_interceptor_test.dart`:
  - 400 with `errorCode: VALIDATION_ERROR` and `fieldErrors: [{field: 'name', message: 'Required'}]` → `ValidationFailure`.
  - 401 with `errorCode: AUTHENTICATION_FAILED` → `UnauthenticatedFailure`.
  - 401 with `errorCode: TOKEN_COMPROMISED` → `TokenCompromisedFailure`.
  - 403 with `errorCode: ACCESS_DENIED` → `ForbiddenFailure`.
  - 404 with `errorCode: RESOURCE_NOT_FOUND` → `NotFoundFailure`.
  - 409 with `errorCode: NON_FAST_FORWARD` → `NonFastForwardFailure`.
  - 409 with `errorCode: RESOURCE_CONFLICT` → `ConflictFailure`.
  - 429 with `errorCode: RATE_LIMIT_EXCEEDED` and `Retry-After: 30` header → `RateLimitedFailure(Duration(seconds: 30))`.
  - Connection error / timeout → `NetworkFailure`.
  - Malformed body or unknown error code with 500 status → `UnknownFailure(status: 500)`.

- [ ] **Step 2: Implement `ProblemDetailsInterceptor`**
  In `app/lib/core/network/interceptors/problem_details_interceptor.dart`:
  Extract JSON response, parse RFC 9457 fields, map to `AppFailure`, and update `DioException.error = appFailure`.
  Optionally accept a callback `void Function()? onNetworkFailure` to inform connectivity.

- [ ] **Step 3: Write unit tests for `RetryInterceptor`**
  In `app/test/core/network/interceptors/retry_interceptor_test.dart`:
  - `GET` failing twice with `503` then succeeding with `200` completes on attempt 3.
  - `GET` failing 3 times with `503` stops after 3 attempts and propagates the error.
  - `POST` failing with `503` fails immediately without retrying.
  - `GET` failing with `400` or `401` fails immediately without retrying.

- [ ] **Step 4: Implement `RetryInterceptor`**
  In `app/lib/core/network/interceptors/retry_interceptor.dart`:
  Inspect `requestOptions.method == 'GET'`, check if error qualifies (`DioExceptionType.connectionError`, `connectionTimeout`, `sendTimeout`, `receiveTimeout`, or status in `[502, 503, 504]`). Use `extra['retries']` counter, delay with `delay = baseDelay * (1 << attempt)`.

- [ ] **Step 5: Run tests and commit**
  Run: `cd app; flutter test test/core/network/interceptors/`
  ```bash
  git add app/lib/core/network/interceptors/problem_details_interceptor.dart app/lib/core/network/interceptors/retry_interceptor.dart app/test/core/network/interceptors/
  git commit -m "feat(network): implement ProblemDetailsInterceptor and RetryInterceptor"
  ```

---

### Task 5: Auth Interceptor (Single-Flight Refresh & Session Expiry)

**Files:**
- Create: `app/lib/core/network/interceptors/auth_interceptor.dart`
- Create: `app/test/core/network/interceptors/auth_interceptor_test.dart`

**Interfaces:**
- Consumes: `TokenStorage`, `Dio` (for bare refresh request).
- Produces: `class AuthInterceptor extends QueuedInterceptor`:
  - Header injection: `Authorization: Bearer <accessToken>`.
  - Single-flight refresh on `401 AUTHENTICATION_FAILED` using `Completer<String?>? _refreshCompleter`.
  - Immediate session invalidation on `TOKEN_COMPROMISED`.
  - Callbacks `VoidCallback? onSessionExpired`, `VoidCallback? onSessionCompromised`, `VoidCallback? onClearCache`.

- [ ] **Step 1: Write failing unit tests for `AuthInterceptor`**
  In `app/test/core/network/interceptors/auth_interceptor_test.dart`:
  - Attaches `Bearer <accessToken>` when `accessToken` is present.
  - Skips auth header for `/api/v1/auth/login`, `/api/v1/auth/register`, `/api/v1/auth/refresh`.
  - 3 concurrent requests returning `401 AUTHENTICATION_FAILED`: exactly 1 call to `/api/v1/auth/refresh` is made; on refresh success, all 3 original requests retry and succeed with the new token.
  - 401 with `TOKEN_COMPROMISED`: does not call refresh, calls `tokenStorage.clear()`, triggers `onSessionCompromised`, and rejects.
  - Refresh call failing with 401: calls `tokenStorage.clear()`, triggers `onSessionExpired`, and rejects.

- [ ] **Step 2: Implement `AuthInterceptor`**
  In `app/lib/core/network/interceptors/auth_interceptor.dart`:
  - Extend `QueuedInterceptor` or `Interceptor` with `Completer<String?>? _refreshCompleter`.
  - On `onRequest`: attach Bearer header if `tokenStorage.accessToken != null` and path is not an auth exempt endpoint.
  - On `onError`:
    - If status == 401 and not already retried:
      - Check if problem details indicates `TOKEN_COMPROMISED`: wipe storage, call `onClearCache?.call()`, `onSessionCompromised?.call()`, reject.
      - If single-flight refresh is not running, initiate `_performRefresh()`.
      - Wait for `_refreshCompleter.future`. If new token is available, retry original request with `extra['retried'] = true`.

- [ ] **Step 3: Run unit tests to verify they pass**
  Run: `cd app; flutter test test/core/network/interceptors/auth_interceptor_test.dart`
  Expected: PASS.

- [ ] **Step 4: Commit**
  ```bash
  git add app/lib/core/network/interceptors/auth_interceptor.dart app/test/core/network/interceptors/auth_interceptor_test.dart
  git commit -m "feat(network): implement AuthInterceptor with single-flight 401 refresh"
  ```

---

### Task 6: HTTP Response Caching & Offline Cache Store

**Files:**
- Create: `app/lib/core/storage/http_cache_store.dart`
- Create: `app/lib/core/network/cache_config.dart`
- Create: `app/test/core/network/cache_offline_test.dart`

**Interfaces:**
- Consumes: `dio_cache_interceptor.DioCacheInterceptor`, `dio_cache_interceptor_hive_store.HiveCacheStore`, `path_provider.getApplicationDocumentsDirectory`.
- Produces:
  - `class HttpCacheStore`: wrapper managing `CacheStore` initialization (Hive on mobile/desktop, `MemCacheStore` or noop on web/testing) and `clear()`.
  - `CacheOptions createHttpCacheOptions(CacheStore store)`:
    - `refreshForceCache` for `GET /api/v1/recipes/**` and `GET /api/v1/explore/**`.
    - `noCache` for `/api/v1/auth/**` and `/api/v1/users/me`.
    - `hitCacheOnErrorExcept: [401, 403, 404]`.
    - `maxStale: const Duration(days: 7)`.

- [ ] **Step 1: Write failing unit test for cache & offline behavior**
  In `app/test/core/network/cache_offline_test.dart`:
  - `GET /api/v1/recipes/oscar/carbonara-clasica` returns 200 with recipe data and caches it.
  - Next `GET` with network error (adapter throws `DioException.connectionError`) succeeds returning cached data.
  - After `httpCacheStore.clear()`, next `GET` with network error fails with `NetworkFailure`.
  - `GET /api/v1/users/me` is never cached (policy: `noCache`).

- [ ] **Step 2: Implement `HttpCacheStore` and `createHttpCacheOptions`**
  Implement `app/lib/core/storage/http_cache_store.dart` and `app/lib/core/network/cache_config.dart`.
  Handle platform directory initialization safely via `path_provider` on native and fallback to in-memory on web/tests.

- [ ] **Step 3: Run unit tests to verify they pass**
  Run: `cd app; flutter test test/core/network/cache_offline_test.dart`
  Expected: PASS.

- [ ] **Step 4: Commit**
  ```bash
  git add app/lib/core/storage/http_cache_store.dart app/lib/core/network/cache_config.dart app/test/core/network/cache_offline_test.dart
  git commit -m "feat(network): implement HttpCacheStore and offline response caching"
  ```

---

### Task 7: Connectivity Tracking, Offline Banner & Failure View

**Files:**
- Create: `app/lib/core/network/connectivity/connectivity_controller.dart`
- Create: `app/lib/core/network/connectivity/offline_banner_host.dart`
- Create: `app/lib/core/errors/failure_view.dart`
- Create: `app/test/core/network/connectivity/offline_banner_host_test.dart`
- Create: `app/test/core/errors/failure_view_test.dart`

**Interfaces:**
- Consumes: `connectivity_plus.Connectivity`, `GgBanner`, `GgErrorState`, `AppFailure`.
- Produces:
  - `ConnectivityController`: Riverpod notifier tracking `isOffline` boolean combining `Connectivity` stream and `reportNetworkFailure` / `reportNetworkSuccess`.
  - `OfflineBannerHost extends ConsumerWidget`: wraps `child` and displays animated `GgBanner(tone: GgTone.warning, message: context.l10n.offlineBanner)` when `isOffline`.
  - `Widget failureToErrorState(BuildContext context, AppFailure failure, {VoidCallback? onRetry, VoidCallback? onBack, bool compact = false})`: maps `AppFailure` to `GgErrorState`.

- [ ] **Step 1: Write failing widget test for `OfflineBannerHost`**
  In `app/test/core/network/connectivity/offline_banner_host_test.dart`:
  - When `isOffline == false`, `GgBanner` is not present.
  - When `isOffline == true`, `GgBanner` with warning tone and `offlineBanner` string is present in viewport.

- [ ] **Step 2: Write failing unit test for `failureToErrorState`**
  In `app/test/core/errors/failure_view_test.dart`:
  - `NotFoundFailure` → `GgErrorState` with `GgIllustrationType.notFound` and not found message.
  - `NetworkFailure` → `GgErrorState` with `GgIllustrationType.offline` and network message.
  - `ValidationFailure` → `GgErrorState` with validation details.

- [ ] **Step 3: Implement `ConnectivityController` and `OfflineBannerHost`**
  In `app/lib/core/network/connectivity/connectivity_controller.dart`:
  - Riverpod keepAlive provider/notifier listening to `Connectivity().onConnectivityChanged`.
  - Methods `reportNetworkFailure()` and `reportNetworkSuccess()`.
  In `app/lib/core/network/connectivity/offline_banner_host.dart`:
  - Render `AnimatedSize` with duration `GastroMotion.of(context).fast` containing `GgBanner` when offline.

- [ ] **Step 4: Implement `failure_view.dart`**
  In `app/lib/core/errors/failure_view.dart`:
  - Implement extension or helper function returning `GgErrorState` with appropriate title, message, and illustration.

- [ ] **Step 5: Run tests and commit**
  Run: `cd app; flutter test test/core/network/connectivity/ test/core/errors/failure_view_test.dart`
  ```bash
  git add app/lib/core/network/connectivity/ app/lib/core/errors/failure_view.dart app/test/core/network/connectivity/ app/test/core/errors/failure_view_test.dart
  git commit -m "feat(network): implement connectivity controller, offline banner host and failure view"
  ```

---

### Task 8: Dio & GastroGitApi Riverpod Providers & Full Integration Verification

**Files:**
- Create: `app/lib/core/network/dio_provider.dart`
- Create: `app/test/core/network/dio_provider_test.dart`
- Modify: `app/lib/app.dart` (wrap scaffold in `OfflineBannerHost`)

**Interfaces:**
- Produces:
  - `@Riverpod(keepAlive: true) Dio dio(Ref ref)`
  - `@Riverpod(keepAlive: true) GastroGitApi gastroGitApi(Ref ref)`
  - `@Riverpod(keepAlive: true) TokenStorage tokenStorage(Ref ref)`
  - `@Riverpod(keepAlive: true) HttpCacheStore httpCacheStore(Ref ref)`

- [ ] **Step 1: Write integration tests for `dioProvider` and `gastroGitApiProvider`**
  In `app/test/core/network/dio_provider_test.dart`:
  - Providers instantiate without errors in `ProviderContainer`.
  - Dio base options use `appEnvironment.apiBaseUrl`.
  - Interceptors list contains `AuthInterceptor`, `ProblemDetailsInterceptor`, `RetryInterceptor`, `DioCacheInterceptor`.

- [ ] **Step 2: Implement `dio_provider.dart` with Riverpod annotations**
  Wire all components created in Tasks 1-7 into `dioProvider` and `gastroGitApiProvider`.
  Run: `cd app; dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 3: Integrate `OfflineBannerHost` into `app/lib/app.dart`**
  Wrap `GastroGitApp` builder or root router container in `OfflineBannerHost`.

- [ ] **Step 4: Run full test suite and verification commands**
  Run:
  ```powershell
  pwsh app/tool/openapi/generate_api.ps1
  cd app
  dart run build_runner build --delete-conflicting-outputs
  flutter analyze
  flutter test
  ```
  Verify all tests pass and `flutter analyze` reports zero issues.

- [ ] **Step 5: Final commit**
  ```bash
  git add app/lib/core/network/dio_provider* app/lib/app.dart app/test/core/network/dio_provider_test.dart
  git commit -m "feat(network): wire Dio and GastroGitApi providers with OfflineBannerHost integration"
  ```
