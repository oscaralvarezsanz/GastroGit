# Task 04 — Identity Persistence, Spring Security (RS256 + Refresh Rotation) & Auth API

- **Phase:** Phase 2 — Persistence, REST API & Security
- **Module:** `com.gastrogit.identity.infrastructure`
- **Decision Record:** [ADR-003](../../decisions/003-authentication-spring-security-tokens.md), [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md)
- **Depends On:** [Task 01](01-identity-domain-and-application.md), [Task 02](02-database-schema-and-migrations.md), [Task 03](03-openapi-contract-and-error-handling.md)
- **Suggested Branch:** `feat/identity-security-and-api`

---

## 1. Objective

Implement the outgoing persistence and security adapters (`PostgresUserRepository`, `PostgresRefreshTokenRepository`, `SpringSecurityPasswordHasherAdapter`, `NimbusJwtAccessTokenIssuerAdapter`), Spring Security RS256 resource-server configuration, dual-transport refresh token cookie/body handling, and the `IdentityController` (`register`, `login`, `refresh`, `logout`, `GET /users/me`, `DELETE /users/me`, `GET /users/{handle}`), verified with Testcontainers integration tests.

---

## 2. Architectural Constraints

1. **Self-issued RS256 JWTs ([ADR-014](../../decisions/014-identity-auth-and-account-deletion.md)):**
   - Use `spring-boot-starter-security` and `spring-boot-starter-oauth2-resource-server` (`NimbusJwtEncoder` / `NimbusJwtDecoder`).
   - Support loading an RSA keypair (`kid`, private key, public key) from configuration properties (`gastrogit.security.jwt.*`), generating an ephemeral 2048-bit RSA keypair on startup in `local`/`test` profiles if none is configured.
2. **Refresh Token Cookie + JSON Body ([ADR-014](../../decisions/014-identity-auth-and-account-deletion.md)):**
   - On `register`, `login`, and `refresh`, return the raw refresh token in `WebAuthResponse.refreshToken` **and** set `Set-Cookie: gastrogit_refresh_token=<token>; Path=/api/v1/auth; Max-Age=2592000; HttpOnly; SameSite=Strict` (plus `Secure` when configured).
   - On `refresh` and `logout`, resolve the raw refresh token from the request body first, falling back to the `gastrogit_refresh_token` cookie. On `logout` and `DELETE /api/v1/users/me`, clear the cookie (`Max-Age=0`).
3. **Stateless Resource Server:**
   - `SessionCreationPolicy.STATELESS`, CSRF disabled for Bearer API endpoints, CORS configured for local Flutter web development (`http://localhost:*`).

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/identity/infrastructure/
├── config/
│   ├── IdentityUseCaseConfig.java
│   ├── JwtProperties.java
│   ├── JwtRsaKeyConfig.java
│   └── SecurityConfig.java
├── in/
│   ├── web/
│   │   ├── IdentityController.java
│   │   ├── IdentityWebMapper.java
│   │   └── RefreshTokenCookieHelper.java
│   └── error/
│       └── IdentityExceptionHandler.java
└── out/
    ├── persistence/
    │   ├── PostgresRefreshTokenRepository.java
    │   ├── PostgresUserRepository.java
    │   ├── RefreshTokenJpaEntity.java
    │   ├── RefreshTokenSpringDataRepository.java
    │   ├── UserJpaEntity.java
    │   ├── UserPersistenceMapper.java
    │   └── UserSpringDataRepository.java
    └── security/
        ├── NimbusJwtAccessTokenIssuerAdapter.java
        └── SpringSecurityPasswordHasherAdapter.java

backend/src/test/java/com/gastrogit/identity/
└── IdentityAuthFlowIT.java
```

---

## 4. Detailed Component Specifications

### 4.1 Persistence Adapters (`identity.infrastructure.out.persistence`)

- **`UserJpaEntity`** (`@Entity @Table(name = "users")`) & **`UserSpringDataRepository`**:
  - Maps `id`, `handle`, `displayName`, `email`, `passwordHash`, `createdAt`.
  - `PostgresUserRepository` implements `UserRepository`, translating `DataIntegrityViolationException` on `uq_users_handle` into `DuplicateHandleException`.
- **`RefreshTokenJpaEntity`** (`@Entity @Table(name = "refresh_tokens")`) & **`RefreshTokenSpringDataRepository`**:
  - Maps `id`, `userId`, `familyId`, `tokenHash`, `expiresAt`, `createdAt`, `revokedAt`, `replacedByTokenId`.
  - Bulk `@Modifying` queries:
    - `UPDATE refresh_tokens SET revoked_at = :revokedAt WHERE family_id = :familyId AND revoked_at IS NULL`
    - `UPDATE refresh_tokens SET revoked_at = :revokedAt WHERE user_id = :userId AND revoked_at IS NULL`

---

### 4.2 Security Adapters & Configuration (`identity.infrastructure.out.security` & `config`)

- **`SpringSecurityPasswordHasherAdapter`:**
  - Wraps `PasswordEncoder` (`BCryptPasswordEncoder`).
- **`NimbusJwtAccessTokenIssuerAdapter`:**
  - Implements `AccessTokenIssuerPort`.
  - Uses `NimbusJwtEncoder` with `JwsHeader.with(SignatureAlgorithm.RS256).keyId(keyId).build()` and `JwtClaimsSet` (`issuer("gastrogit")`, `subject(user.getId().toString())`, `claim("handle", user.getHandle().getValue())`, `issuedAt`, `expiresAt`).
  - Generates 32-byte (`256-bit`) cryptographically random `SecureRandom` Base64URL-encoded strings for `generateRawRefreshToken()`.
- **`SecurityConfig`:**
  - Public endpoints (`permitAll`):
    - `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `POST /api/v1/auth/refresh`, `POST /api/v1/auth/logout`
    - `GET /actuator/health/**`, `GET /actuator/info`
    - Public `GET` endpoints on `/api/v1/explore/**`, `/api/v1/users/*`, `/api/v1/users/*/recipes`, `/api/v1/recipes/*/**` (controllers/services pass optional `requesterId` extracted from the `JwtAuthenticationToken` when present, so public recipes are visible anonymously while private recipes are visible to their authenticated owner).
  - Protected endpoints (`authenticated`):
    - `GET /api/v1/users/me`, `DELETE /api/v1/users/me`
    - `GET /api/v1/recipes` (list mine), `POST /api/v1/recipes`, `PATCH /api/v1/recipes/**`, `DELETE /api/v1/recipes/**`, `POST /api/v1/recipes/**`
  - Custom `AuthenticationEntryPoint` and `AccessDeniedHandler` writing RFC 9457 `ProblemDetail` (`AUTHENTICATION_FAILED` / `ACCESS_DENIED`).

---

## 5. Required Integration Test Scenarios (`IdentityAuthFlowIT`)

1. **Sign-up (`POST /api/v1/auth/register`):**
   - Registers `"oscar"` with `"CarbonaraSecret123!"` → returns `201 Created`, RS256 access JWT, opaque refresh token in body, and `HttpOnly; SameSite=Strict` cookie `gastrogit_refresh_token`.
   - Duplicate handle `"OSCAR"` returns `409 Conflict` with `errorCode = "RESOURCE_CONFLICT"`.
2. **Authenticated profile (`GET /api/v1/users/me`):**
   - Calling with `Authorization: Bearer <accessToken>` returns `200 OK` with `id`, `handle = "oscar"`, `displayName`.
   - Calling without token returns `401 Unauthorized` (`application/problem+json`, `errorCode = "AUTHENTICATION_FAILED"`).
3. **Refresh rotation & reuse detection (`POST /api/v1/auth/refresh`):**
   - Using `refreshToken1` (via body or cookie) returns `200 OK` with `refreshToken2` (`!= refreshToken1`).
   - Re-submitting the already-rotated `refreshToken1` triggers reuse detection: returns `401 Unauthorized` (`errorCode = "TOKEN_COMPROMISED"`) and revokes `refreshToken2` in the same family so `refreshToken2` also fails with `401`!
4. **Sign-out (`POST /api/v1/auth/logout`):**
   - Revokes the refresh token and clears the cookie (`Max-Age=0`).
5. **Account deletion (`DELETE /api/v1/users/me`):**
   - Deletes user and refresh tokens, returns `204 No Content`, and subsequent `GET /api/v1/users/oscar` returns `404 Not Found`.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply verify
```

- [ ] `IdentityAuthFlowIT` passes all 5 end-to-end security scenarios.
- [ ] `HexagonalArchitectureTest` passes.
- [ ] Zero Error Prone warnings and Spotless check is clean.
