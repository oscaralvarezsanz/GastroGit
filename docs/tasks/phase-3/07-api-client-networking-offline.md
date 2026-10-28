# Task 07 — Generated API Client, Networking & Offline Behaviour

- **Phase:** Phase 3 — Brand Identity, Design System & App Shell
- **Area:** `app/packages/gastrogit_api`, `app/lib/core/network`, `app/lib/core/storage`
- **Decision Record:** [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-018](../../decisions/018-flutter-app-shell-architecture.md)
- **Depends On:** [Task 03](03-app-core-config-l10n-failures.md)
- **Suggested Branch:** `feat/app-api-client-networking`

---

## 1. Objective

Generate the contract-first Dart API client (`gastrogit_api`) from `/api/openapi.yaml`, wire a production-grade `Dio` pipeline with platform-aware token storage (mobile `flutter_secure_storage` vs web `HttpOnly` cookie), single-flight token refresh on `401`, RFC 9457 Problem Details parsing into `AppFailure`, retry with exponential backoff on idempotent GETs, HTTP response caching for viewed recipes/commits (`dio_cache_interceptor` + Hive), and global connectivity/offline state tracking.

---

## 2. Constraints

1. **Contract-first & drift-checked:** `app/packages/gastrogit_api/` is generated from `/api/openapi.yaml` using `@openapitools/openapi-generator-cli` (or the Maven/Java OpenAPI generator CLI) with `generatorName: dart-dio` and `serializationLibrary: json_serializable`. Generated code is **committed** to git, and CI verifies zero diff after regeneration.
2. **DTO isolation:** Feature UI and presentation layers must never import `package:gastrogit_api/gastrogit_api.dart`. Only `lib/core/network/` and `lib/features/*/data/` may import `gastrogit_api` (add this rule to `test/architecture/import_rules_test.dart`).
3. **Zero refresh token exposure on Web (ADR-014 / ADR-018):**
   - On iOS/Android, the refresh token is persisted in `flutter_secure_storage` (`Keychain` / `EncryptedSharedPreferences`).
   - On Web (`kIsWeb`), the refresh token in the JSON response is ignored and never written to `localStorage`/`IndexedDB`. Instead, `Dio`'s `BrowserHttpClientAdapter(withCredentials: true)` sends the `HttpOnly` `gastrogit_refresh_token` cookie automatically.
   - Access tokens are stored **in memory only** on all platforms.
4. **Single-flight refresh:** If 3 concurrent requests return `401 AUTHENTICATION_FAILED`, only 1 call to `POST /api/v1/auth/refresh` is made (`Completer` lock / `QueuedInterceptorsWrapper`). All 3 requests wait for the new access token and retry once.

---

## 3. Files to Create / Modify

```text
app/
├── tool/openapi/
│   ├── config.yaml                    # dart-dio + json_serializable config
│   ├── generate_api.ps1               # regenerates packages/gastrogit_api + runs build_runner
│   └── generate_api.sh                # Linux/macOS/CI equivalent
├── packages/gastrogit_api/            # generated local package (committed)
├── pubspec.yaml                       # path dep gastrogit_api, dio, dio_cache_interceptor,
│                                      # dio_cache_interceptor_hive_store, hive_ce / path_provider,
│                                      # flutter_secure_storage, connectivity_plus
└── lib/core/
    ├── storage/
    │   ├── token_storage.dart         # abstract interface + MobileSecureTokenStorage + WebMemoryTokenStorage
    │   └── http_cache_store.dart      # HiveCacheStore init (path on mobile, memory/noop fallback if unavailable)
    ├── network/
    │   ├── dio_provider.dart          # base Dio + interceptors + GastroGitApi provider
    │   ├── web_credentials_stub.dart  # conditional import for BrowserHttpClientAdapter(withCredentials: true)
    │   ├── web_credentials_web.dart
    │   ├── interceptors/
    │   │   ├── auth_interceptor.dart          # Bearer header + single-flight 401 refresh + TOKEN_COMPROMISED hook
    │   │   ├── problem_details_interceptor.dart # maps DioException → AppFailureException(AppFailure)
    │   │   └── retry_interceptor.dart         # GET-only exponential backoff (3 tries, 300 ms base)
    │   ├── connectivity/
    │   │   ├── connectivity_controller.dart   # @Riverpod(keepAlive: true) → bool isOffline
    │   │   └── offline_banner_host.dart       # wraps child and shows GgBanner when offline
    │   └── api_call_guard.dart                # Future<Result<T, AppFailure>> guardApiCall(...)
    └── errors/
        └── failure_view.dart          # maps AppFailure → GgErrorState
```

---

## 4. Detailed Specifications

### 4.1 OpenAPI Generator Configuration (`app/tool/openapi/config.yaml`)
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
`generate_api.ps1` / `.sh` runs OpenAPI Generator, then runs `dart run build_runner build --delete-conflicting-outputs` and `dart format .` inside `app/packages/gastrogit_api`.

### 4.2 Token Storage (`TokenStorage`)
- Interface:
  - `String? get accessToken` / `void setAccessToken(String? token)` (synchronous, in-memory).
  - `Future<String?> readRefreshToken()` / `Future<void> writeRefreshToken(String? token)`.
  - `Future<void> clear()`.
- `MobileSecureTokenStorage`: stores refresh token under key `gastrogit.refresh_token` with `AndroidOptions(encryptedSharedPreferences: true)` and `IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device)`.
- `WebMemoryTokenStorage`: `readRefreshToken()` always returns `null`; `writeRefreshToken` is a no-op (cookie is managed by the browser).

### 4.3 `AuthInterceptor`
- Skips auth header on `/api/v1/auth/login`, `/api/v1/auth/register`, `/api/v1/auth/refresh`.
- When `accessToken != null`, sets `Authorization: Bearer <accessToken>`.
- On `401` response:
  1. Parses `ProblemDetails.errorCode` if present.
  2. If `errorCode == 'TOKEN_COMPROMISED'`, clears `TokenStorage`, clears HTTP cache, invokes `onSessionCompromised()` callback, and rejects.
  3. If request was already retried (`requestOptions.extra['retried'] == true`) or path starts with `/api/v1/auth/`, rejects.
  4. Acquires single-flight refresh lock:
     - Calls `POST /api/v1/auth/refresh` on a separate bare `Dio` instance (with `RefreshRequest(refreshToken: storedToken)` on mobile, or empty `{}` with `withCredentials: true` on web).
     - On `200`: updates `accessToken` and (on mobile) `refreshToken`, marks `extra['retried'] = true`, and replays the original request.
     - On `401` / failure: clears `TokenStorage`, invokes `onSessionExpired()`, and rejects.

### 4.4 `ProblemDetailsInterceptor` & `guardApiCall`
- Inspects `DioException`:
  - `connectionError`, `connectionTimeout`, `sendTimeout`, `receiveTimeout` → `AppFailure.network()` (and signals `ConnectivityController.reportNetworkFailure()`).
  - Response with JSON body containing `errorCode` (or RFC 9457 `status`/`detail`/`fieldErrors`) → `AppFailure.fromErrorCode(...)` (parses `Retry-After` header in seconds for `429`).
  - Anything else → `AppFailure.unknown(status: response?.statusCode)`.
- Attaches the resolved `AppFailure` to `DioException.error` so `guardApiCall(() => ...)` returns a clean sealed `Result<T, AppFailure>` (`Ok(T)` / `Err(AppFailure)`).

### 4.5 HTTP Caching & Retry
- `CacheOptions`:
  - Policy: `CachePolicy.refreshForceCache` for `GET` requests to `/api/v1/recipes/**` and `/api/v1/explore/**`; `CachePolicy.noCache` for `/api/v1/auth/**` and `/api/v1/users/me`.
  - `hitCacheOnErrorExcept: [401, 403, 404]` so previously viewed recipes and commits load seamlessly when offline.
  - `maxStale: const Duration(days: 7)`.
  - Provide `HttpCacheController.clear()` to wipe cached responses on sign-out or account deletion.
- `RetryInterceptor`: retries only when `requestOptions.method == 'GET'` and failure is connection/timeout or `502/503/504`, max 3 attempts with `300 ms * 2^attempt` delay. Never retries `POST`/`PUT`/`PATCH`/`DELETE`.

### 4.6 Connectivity & `OfflineBannerHost`
- Combines `Connectivity().onConnectivityChanged` with recent network outcomes (`reportNetworkSuccess` / `reportNetworkFailure`).
- When offline, `OfflineBannerHost` renders `GgBanner(tone: GgTone.warning, message: context.l10n.offlineBanner)` at the top of the viewport using `AnimatedSize` (`GastroMotion.of(context).fast`).

---

## 5. Required Tests

1. **`problem_details_interceptor_test`:** table-driven test with mock `HttpClientAdapter` returning every status/code from ADR-016 (`VALIDATION_ERROR` with `fieldErrors`, `AUTHENTICATION_FAILED`, `TOKEN_COMPROMISED`, `ACCESS_DENIED`, `RESOURCE_NOT_FOUND`, `NON_FAST_FORWARD`, `RESOURCE_CONFLICT`, `RATE_LIMIT_EXCEEDED` with `Retry-After: 30`, timeout, malformed body) → asserts exact `AppFailure` subtype.
2. **`auth_interceptor_test`:**
   - Attaches `Bearer` token when present.
   - 3 concurrent requests receiving `401` trigger **exactly 1** refresh call, then all 3 succeed with the new token.
   - `401` with `TOKEN_COMPROMISED` clears storage, clears cache, and triggers `onSessionCompromised` without calling refresh.
   - Failed refresh clears storage and triggers `onSessionExpired`.
3. **`retry_interceptor_test`:** `GET` failing twice with `503` then `200` succeeds on attempt 3; `POST` failing with `503` fails immediately on attempt 1.
4. **`cache_offline_test`:** `GET /api/v1/recipes/oscar/carbonara-clasica` succeeds (`200`), subsequent `GET` when adapter throws `connectionError` returns cached `200` data; after `clear()`, offline `GET` fails with `NetworkFailure`.
5. **`offline_banner_host_test`:** widget test verifying the `GgBanner` appears when `isOffline` is true and disappears when online.
6. **`import_rules_test`:** fails if a widget outside `data`/`network` imports `package:gastrogit_api`.

---

## 6. Verification Checklist

```powershell
pwsh app/tool/openapi/generate_api.ps1
cd app
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

- [ ] `app/packages/gastrogit_api` compiles cleanly with zero analyzer warnings.
- [ ] CI (`.github/workflows/ci.yml`) runs `generate_api.sh` and checks `git diff --exit-code app/packages/gastrogit_api`.
