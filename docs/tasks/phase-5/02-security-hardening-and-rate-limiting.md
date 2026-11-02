# Task 02 — Backend Security Hardening, Token-Bucket Rate Limiting (`429`) & Endpoint Authz Audit

- **Phase:** Phase 5 — MVP Hardening & Release
- **Module:** `com.gastrogit.identity.infrastructure.config`, `backend/src/main/resources`
- **Decision Record:** [ADR-003](../../decisions/003-authentication-spring-security-tokens.md), [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md), [ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md)
- **Depends On:** [Task 01](01-ugc-moderation-gdpr-export-and-client-policy.md)
- **Suggested Branch:** `feat/backend-security-and-rate-limiting`

---

## 1. Objective

Harden the backend security posture for production release (`PROJECT_PLAN.md` §2.1, §5, §6; [ADR-020 §6](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md)):

1. **In-Memory Token-Bucket Rate Limiter (`RateLimitFilter`):** Protect authentication endpoints (`/api/v1/auth/**`) and mutating endpoints (`POST`, `PUT`, `PATCH`, `DELETE` under `/api/v1/**`), returning RFC 9457 `429 Too Many Requests` with `errorCode = "RATE_LIMIT_EXCEEDED"`, `retryAfterSeconds` extension property, and the standard `Retry-After` HTTP header ([ADR-016 §4](../../decisions/016-rest-api-contract-and-error-handling.md)).
2. **HTTP Security Headers & Configurable CORS:** Configure strict browser security headers (`X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy`, `Content-Security-Policy`) and externalise allowed CORS origins (`gastrogit.security.cors.allowed-origin-patterns`).
3. **Production Profile Secrets Validation (`application-prod.yml` & `JwtRsaKeyConfig`):** Ensure the `prod` profile disables showcase seeding, requires explicit RSA public/private keys (failing fast on startup if missing instead of generating ephemeral keys), and sets `Secure` on the `gastrogit_refresh_token` cookie.
4. **Comprehensive Endpoint Authorization Audit Suite (`SecurityAuditIT`):** Systematically verify authentication, ownership, visibility, input validation, and rate-limiting rules across every REST endpoint.

---

## 2. Architectural Constraints

1. **Self-Contained Rate Limiting (No Redis Dependency):**
   - Implement a thread-safe, lock-free/fine-grained token bucket (`TokenBucketRateLimiter`) in `com.gastrogit.identity.infrastructure.config` using `ConcurrentHashMap` with bounded capacity (`maxBuckets = 10_000`) and periodic stale-entry eviction so memory usage is strictly bounded.
2. **RFC 9457 Problem Details Compliance:**
   - `429` responses from `RateLimitFilter` must return `Content-Type: application/problem+json` with `type`, `title`, `status: 429`, `detail`, `instance`, `errorCode: "RATE_LIMIT_EXCEEDED"`, `retryAfterSeconds`, and `timestamp`, plus header `Retry-After: <seconds>` (consuming the exact contract already wired in `app/lib/core/network/interceptors/problem_details_interceptor.dart`).
3. **Module Independence (`HexagonalArchitectureTest`):**
   - All security filter, rate-limiter, and CORS classes reside in `com.gastrogit.identity.infrastructure.config` (where `SecurityConfig` already lives), keeping `module_adapters_are_independent` green.

---

## 3. Package & File Structure to Create / Modify

```text
backend/src/main/resources/
├── application.yml                                                   (MODIFY)
└── application-prod.yml                                              (CREATE)

backend/src/main/java/com/gastrogit/identity/infrastructure/config/
├── CorsProperties.java                                               (CREATE)
├── JwtRsaKeyConfig.java                                              (MODIFY)
├── RateLimitFilter.java                                              (CREATE)
├── RateLimitProperties.java                                          (CREATE)
├── SecurityConfig.java                                               (MODIFY)
└── TokenBucketRateLimiter.java                                       (CREATE)

backend/src/test/java/com/gastrogit/identity/
├── infrastructure/config/
│   ├── JwtRsaKeyConfigProdTest.java                                  (CREATE)
│   └── TokenBucketRateLimiterTest.java                               (CREATE)
└── SecurityAuditIT.java                                              (CREATE)
```

---

## 4. Detailed Specifications

### 4.1 `TokenBucketRateLimiter` & `RateLimitFilter`

1. **`RateLimitProperties` (`@ConfigurationProperties(prefix = "gastrogit.security.rate-limit")`):**
   - `boolean enabled` (default `true`)
   - `int authRequestsPerMinute` (default `15`)
   - `int writeRequestsPerMinute` (default `60`)
   - `int maxTrackedKeys` (default `10000`)
2. **`TokenBucketRateLimiter`:**
   - Injectable `Clock` constructor (defaults to `Clock.systemUTC()`) so unit tests can advance time deterministically without `Thread.sleep`.
   - `RateLimitDecision tryConsume(String bucketKey, int capacityPerMinute)`:
     - Refills tokens proportionally based on elapsed nanoseconds (`capacityPerMinute / 60.0` tokens per second) up to `capacityPerMinute`.
     - If `tokens >= 1.0`, decrements `1.0` and returns `RateLimitDecision.allowed(remainingTokens)`.
     - Otherwise calculates `long retryAfterSeconds = Math.max(1L, (long) Math.ceil((1.0 - tokens) / refillRatePerSecond))` and returns `RateLimitDecision.rejected(retryAfterSeconds)`.
   - Evicts expired/full buckets when map size exceeds `maxTrackedKeys`.
3. **`RateLimitFilter` (extends `OncePerRequestFilter`):**
   - Placed in `SecurityFilterChain` after `BearerTokenAuthenticationFilter` so authenticated user IDs are available on write requests.
   - **Bucket classification:**
     - **Auth bucket:** any request matching `/api/v1/auth/**` → key `"auth:" + resolveClientIp(request)`, limit `authRequestsPerMinute`.
     - **Write bucket:** any `POST`, `PUT`, `PATCH`, `DELETE` request matching `/api/v1/**` (excluding `/api/v1/auth/**`) → key `"write:" + resolvePrincipalOrIp(request)`, limit `writeRequestsPerMinute`.
     - **Read (`GET` / `HEAD` / `OPTIONS`) requests:** not rate-limited by this filter.
   - When rejected:
     - Sets status `429`, header `Retry-After: <retryAfterSeconds>`, `Content-Type: application/problem+json`, and writes the RFC 9457 JSON body with `"errorCode":"RATE_LIMIT_EXCEEDED"`.

---

### 4.2 HTTP Security Headers & Configurable CORS (`SecurityConfig` & `CorsProperties`)

1. **`CorsProperties` (`@ConfigurationProperties(prefix = "gastrogit.security.cors")`):**
   - `List<String> allowedOriginPatterns` (default `["http://localhost:*", "http://127.0.0.1:*"]`, overridable via `GASTROGIT_CORS_ALLOWED_ORIGINS`).
   - Expose headers `Retry-After` and `X-Request-Id` via `configuration.setExposedHeaders(List.of("Retry-After", "X-Request-Id"))` so Flutter Web (`BrowserHttpClientAdapter`) can read `Retry-After` on `429` responses and `X-Request-Id` for correlation.
2. **Security Headers in `SecurityFilterChain`:**
   - `headers.contentTypeOptions(Customizer.withDefaults())` (`X-Content-Type-Options: nosniff`)
   - `headers.frameOptions(frame -> frame.deny())` (`X-Frame-Options: DENY`)
   - `headers.referrerPolicy(referrer -> referrer.policy(ReferrerPolicyHeaderWriter.ReferrerPolicy.STRICT_ORIGIN_WHEN_CROSS_ORIGIN))`
   - `headers.permissionsPolicyHeader(permissions -> permissions.policy("camera=(), microphone=(), geolocation=()"))`
   - `headers.contentSecurityPolicy(csp -> csp.policyDirectives("default-src 'none'; frame-ancestors 'none'"))`

---

### 4.3 Production Profile Configuration (`application-prod.yml` & `JwtRsaKeyConfig`)

1. **`JwtRsaKeyConfig`:**
   - Add `boolean allowEphemeralKeyGeneration` to `JwtProperties` (default `true` in `application.yml`, set to `false` in `application-prod.yml`).
   - If `publicKey` or `privateKey` is blank and `allowEphemeralKeyGeneration == false`, throw `IllegalStateException("Production profile requires explicit RSA keypair configured via GASTROGIT_JWT_PUBLIC_KEY and GASTROGIT_JWT_PRIVATE_KEY")`.
2. **`application-prod.yml`:**
   - `gastrogit.seed.enabled: false`
   - `gastrogit.security.jwt.allow-ephemeral-key-generation: false`
   - `gastrogit.security.jwt.secure-cookie: true`
   - `spring.jpa.show-sql: false`

---

## 5. Required Test Scenarios

### Unit Tests
1. **`TokenBucketRateLimiterTest`:**
   - Consumes `15` tokens in a minute and rejects the `16th` request with accurate `retryAfterSeconds`.
   - Advancing the injected `Clock` by `4` seconds refills `1` token (`15 / 60 * 4 = 1.0`) and allows the next request.
   - Evicts oldest entries cleanly when exceeding `maxTrackedKeys`.
2. **`JwtRsaKeyConfigProdTest`:**
   - Verifies startup fails with `IllegalStateException` when `allowEphemeralKeyGeneration = false` and RSA keys are blank.

### Integration Tests (`SecurityAuditIT`)
1. **Rate limit enforcement & recovery:**
   - Sending `> authRequestsPerMinute` requests to `POST /api/v1/auth/login` returns `429 Too Many Requests`, `Content-Type: application/problem+json`, `errorCode = "RATE_LIMIT_EXCEEDED"`, and `Retry-After` header `>= 1`.
2. **HTTP Security Headers & CORS:**
   - Every response includes `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, and `Content-Security-Policy`.
   - Preflight `OPTIONS` request from an allowed origin exposes `Retry-After` and `X-Request-Id`.
3. **Complete Endpoint Authorization Matrix:**
   - Anonymous caller rejected with `401 AUTHENTICATION_FAILED` on: `GET /api/v1/users/me`, `DELETE /api/v1/users/me`, `GET /api/v1/users/me/export`, `GET/PUT/DELETE /api/v1/users/me/blocks/**`, `POST /api/v1/reports`, `POST /api/v1/recipes`, `GET /api/v1/recipes`, `PATCH /api/v1/recipes/*/*/visibility`, `DELETE /api/v1/recipes/*/*`, `POST /api/v1/recipes/*/*/commits`, `POST /api/v1/recipes/*/*/branches`, `DELETE /api/v1/recipes/*/*/branches`.
   - Non-owner authenticated chef `mario` rejected with `403 ACCESS_DENIED` when reading `oscar`'s `PRIVATE` recipe, commits, branches, or history, and when attempting to mutate (`PATCH` visibility, `DELETE` recipe, `POST` commit, `POST/DELETE` branch) `oscar`'s `PUBLIC` recipe.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply verify
```

- [ ] `TokenBucketRateLimiterTest`, `JwtRsaKeyConfigProdTest`, `SecurityAuditIT`, and `HexagonalArchitectureTest` pass.
- [ ] Zero Error Prone warnings and Spotless check is clean.
