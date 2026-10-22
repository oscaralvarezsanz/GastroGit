# Task 01 — Identity Domain & Application Core (`identity` module)

- **Phase:** Phase 2 — Persistence, REST API & Security
- **Module:** `com.gastrogit.identity.domain`, `com.gastrogit.identity.application`
- **Decision Record:** [ADR-003](../../decisions/003-authentication-spring-security-tokens.md), [ADR-004](../../decisions/004-domain-model-style-lombok.md), [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md)
- **Suggested Branch:** `feat/identity-domain-and-application`

---

## 1. Objective

Implement the pure-domain models (`UserHandle`, `User`, `RefreshToken`, `AuthTokens`) and exceptions in `com.gastrogit.identity.domain`, together with the incoming/outgoing ports and application use-case services in `com.gastrogit.identity.application` for user registration, sign-in, refresh token rotation with family reuse detection, sign-out, profile lookup, and store-compliant account deletion.

---

## 2. Architectural Constraints

1. **Pure Java + Lombok in Domain:** Classes in `com.gastrogit.identity.domain..` may only import `java..`, `lombok..`, and `com.gastrogit..domain..` (`HexagonalArchitectureTest.domain_is_pure_java`).
2. **Framework-light Application Layer:** Classes in `com.gastrogit.identity.application..` must not import `jakarta.persistence..`, `org.hibernate..`, `org.springframework.web..`, `org.springframework.data..`, `com.fasterxml.jackson..`, `tools.jackson..`, or any `..infrastructure..` package (`HexagonalArchitectureTest.application_is_framework_light`).
3. **Port & Service Conventions (`HexagonalArchitectureTest`):**
   - Incoming ports in `com.gastrogit.identity.application.port.in` must be top-level `interface`s ending with `Port`.
   - Outgoing ports in `com.gastrogit.identity.application.port.out` must be top-level `interface`s ending with `Repository` or `Port`.
   - Services in `com.gastrogit.identity.application.service` implement incoming ports and are never referenced directly from outside `application.service`.
4. **Domain model style ([ADR-004](../../decisions/004-domain-model-style-lombok.md)):** Use Lombok `@Value` and `@Builder(toBuilder = true)` with explicit constructor validation.

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/identity/
├── domain/
│   ├── exception/
│   │   ├── AuthenticationFailedException.java
│   │   ├── DuplicateHandleException.java
│   │   ├── InvalidUserException.java
│   │   ├── TokenCompromisedException.java
│   │   └── UserNotFoundException.java
│   └── model/
│       ├── AuthTokens.java
│       ├── RefreshToken.java
│       ├── User.java
│       └── UserHandle.java
└── application/
    ├── port/
    │   ├── in/
    │   │   ├── AuthenticateUserPort.java
    │   │   ├── DeleteAccountPort.java
    │   │   ├── GetUserProfilePort.java
    │   │   ├── RefreshAccessTokenPort.java
    │   │   ├── RegisterUserPort.java
    │   │   └── RevokeRefreshTokenPort.java
    │   └── out/
    │       ├── AccessTokenIssuerPort.java
    │       ├── PasswordHasherPort.java
    │       ├── RefreshTokenRepository.java
    │       └── UserRepository.java
    └── service/
        ├── AuthApplicationService.java
        └── UserAccountApplicationService.java

backend/src/test/java/com/gastrogit/identity/
├── domain/model/
│   ├── RefreshTokenTest.java
│   ├── UserHandleTest.java
│   └── UserTest.java
└── application/service/
    ├── AuthApplicationServiceTest.java
    └── UserAccountApplicationServiceTest.java
```

---

## 4. Detailed Component Specifications

### 4.1 Domain Exceptions (`com.gastrogit.identity.domain.exception`)

All extend `RuntimeException` with a `public <Exception>(String message)` constructor:
- `InvalidUserException` — thrown when handle, display name, password length, or entity invariants are violated.
- `DuplicateHandleException` — thrown when registering a handle that already exists.
- `AuthenticationFailedException` — thrown when credentials or refresh tokens are unknown, expired, or invalid.
- `TokenCompromisedException` — thrown when an already-revoked/rotated refresh token is presented again (triggers full family revocation).
- `UserNotFoundException` — thrown when a user cannot be found by ID or handle.

---

### 4.2 `UserHandle` (`com.gastrogit.identity.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Constants:**
  - `public static final int MIN_LENGTH = 3;`
  - `public static final int MAX_LENGTH = 30;`
  - Pattern: `^[a-z0-9]+(-[a-z0-9]+)*$`
  - Reserved set: `Set.of("admin", "api", "auth", "explore", "health", "login", "logout", "me", "null", "profile", "recipes", "register", "root", "search", "settings", "signup", "system", "undefined", "users")`
- **Constructor invariants:**
  1. `value` must not be `null` or blank; otherwise throw `InvalidUserException("User handle must not be null or blank")`.
  2. Normalise: `String normalized = value.trim().toLowerCase(Locale.ROOT);`
  3. Length must be between `3` and `30` characters inclusive; otherwise throw `InvalidUserException("User handle must be between 3 and 30 characters")`.
  4. Must not be in the reserved set; otherwise throw `InvalidUserException("User handle is reserved: " + normalized)`.
  5. Must match `^[a-z0-9]+(-[a-z0-9]+)*$`; otherwise throw `InvalidUserException("Invalid user handle format: " + value)`.
- **Static factory:** `public static UserHandle of(String value)`

---

### 4.3 `User` (`com.gastrogit.identity.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Constants:**
  - `public static final int MAX_DISPLAY_NAME_LENGTH = 80;`
  - `public static final int MIN_PASSWORD_LENGTH = 8;`
  - `public static final int MAX_PASSWORD_LENGTH = 128;`
- **Fields:**
  - `UUID id` (required)
  - `UserHandle handle` (required)
  - `String displayName` (required; if `null` or blank in constructor, defaults to `handle.getValue()`; otherwise trimmed and internal whitespace collapsed `\s+` → `" "`, max `80` chars)
  - `String email` (nullable; reserved for Phase 5; if provided, trimmed and lowercased, non-blank)
  - `String passwordHash` (required, non-blank)
  - `Instant createdAt` (required)
- **Helper method:**
  - `public static void validateRawPassword(String rawPassword)`:
    - Rejects `null`, length `< 8`, or length `> 128` with `InvalidUserException("Password must be between 8 and 128 characters")`.

---

### 4.4 `RefreshToken` & `AuthTokens` (`com.gastrogit.identity.domain.model`)

- **`RefreshToken` (`@Value @Builder(toBuilder = true)`):**
  - **Fields:**
    - `UUID id` (required)
    - `UUID userId` (required)
    - `UUID familyId` (required)
    - `String tokenHash` (required, 64-char lowercase hex SHA-256 of the raw token, `^[0-9a-f]{64}$`)
    - `Instant expiresAt` (required)
    - `Instant createdAt` (required)
    - `Instant revokedAt` (nullable)
    - `UUID replacedByTokenId` (nullable)
  - **Constructor invariants:**
    - All required fields non-null; `tokenHash` matches `^[0-9a-f]{64}$`; `expiresAt.isAfter(createdAt)` must hold; otherwise throw `InvalidUserException`.
  - **Domain methods:**
    - `public boolean isRevoked()` → `revokedAt != null`
    - `public boolean isExpiredAt(Instant now)` → `!now.isBefore(expiresAt)`
    - `public RefreshToken revoke(Instant now, UUID replacedByTokenId)` → returns `this.toBuilder().revokedAt(now).replacedByTokenId(replacedByTokenId).build()`
  - **Static hashing helper:**
    - `public static String hashRawToken(String rawToken)` → computes SHA-256 lowercase 64-char hex of UTF-8 `rawToken` (throws `InvalidUserException` if `rawToken` is `null` or blank).
- **`AuthTokens` (`@Value @Builder(toBuilder = true)`):**
  - `User user`
  - `String accessToken`
  - `long accessTokenExpiresInSeconds`
  - `String refreshToken`
  - `Instant refreshTokenExpiresAt`

---

### 4.5 Incoming & Outgoing Ports (`com.gastrogit.identity.application.port`)

#### Outgoing Ports (`port.out`)
1. **`UserRepository`:**
   - `User save(User user);`
   - `Optional<User> findById(UUID id);`
   - `Optional<User> findByHandle(UserHandle handle);`
   - `boolean existsByHandle(UserHandle handle);`
   - `void deleteById(UUID id);`
2. **`RefreshTokenRepository`:**
   - `RefreshToken save(RefreshToken token);`
   - `Optional<RefreshToken> findByTokenHash(String tokenHash);`
   - `void revokeFamily(UUID familyId, Instant revokedAt);`
   - `void revokeAllByUserId(UUID userId, Instant revokedAt);`
   - `void deleteAllByUserId(UUID userId);`
3. **`PasswordHasherPort`:**
   - `String hash(String rawPassword);`
   - `boolean matches(String rawPassword, String passwordHash);`
4. **`AccessTokenIssuerPort`:**
   - `String issueAccessToken(User user, Instant issuedAt, Instant expiresAt);`
   - `String generateRawRefreshToken();`

#### Incoming Ports (`port.in`)
1. **`RegisterUserPort`:**
   - `AuthTokens register(RegisterCommand command);`
   - `record RegisterCommand(String handle, String displayName, String rawPassword) {}`
2. **`AuthenticateUserPort`:**
   - `AuthTokens authenticate(LoginCommand command);`
   - `record LoginCommand(String handle, String rawPassword) {}`
3. **`RefreshAccessTokenPort`:**
   - `AuthTokens refresh(String rawRefreshToken);`
4. **`RevokeRefreshTokenPort`:**
   - `void revoke(String rawRefreshToken);`
5. **`GetUserProfilePort`:**
   - `User getById(UUID userId);`
   - `User getByHandle(String handle);`
   - `Map<UUID, UserHandle> findHandlesByIds(Collection<UUID> userIds);` (used by `versioning` to resolve owner/author handles without breaking module boundaries).
6. **`DeleteAccountPort`:**
   - `void deleteAccount(UUID userId);`

---

### 4.6 Application Services (`com.gastrogit.identity.application.service`)

1. **`AuthApplicationService`** (implements `RegisterUserPort`, `AuthenticateUserPort`, `RefreshAccessTokenPort`, `RevokeRefreshTokenPort`):
   - Constants: `ACCESS_TOKEN_TTL = Duration.ofMinutes(15)` (`900L` seconds), `REFRESH_TOKEN_TTL = Duration.ofDays(30)`.
   - **`register`:**
     - Parses `UserHandle.of(command.handle())` and validates `User.validateRawPassword(command.rawPassword())`.
     - Checks `userRepository.existsByHandle(handle)` → if `true`, throws `DuplicateHandleException`.
     - Hashes password via `passwordHasherPort.hash(...)`, saves `User`, and issues initial access token + refresh token (new `familyId = UUID.randomUUID()`).
   - **`authenticate`:**
     - Parses `UserHandle.of(command.handle())` (wrapping `InvalidUserException` into `AuthenticationFailedException` so enumeration/format errors on login return `401`).
     - Looks up user via `userRepository.findByHandle(handle)` and checks `passwordHasherPort.matches(...)`; if either fails, throws `AuthenticationFailedException("Invalid handle or password")`.
     - Issues new access token + refresh token with a fresh `familyId`.
   - **`refresh`:**
     - Computes `String hash = RefreshToken.hashRawToken(rawRefreshToken)` (wrapping `InvalidUserException` into `AuthenticationFailedException`).
     - Looks up `RefreshToken` via `refreshTokenRepository.findByTokenHash(hash)` → if missing, throws `AuthenticationFailedException("Invalid refresh token")`.
     - **Reuse detection:** If `existing.isRevoked()` is `true`, calls `refreshTokenRepository.revokeFamily(existing.getFamilyId(), now)` and throws `TokenCompromisedException("Refresh token reuse detected; token family revoked")`.
     - If `existing.isExpiredAt(now)`, throws `AuthenticationFailedException("Refresh token has expired")`.
     - Loads `User` via `userRepository.findById(existing.getUserId())` (throws `AuthenticationFailedException` if user no longer exists).
     - Generates new `RefreshToken` in the **same `familyId`**, marks `existing` as revoked (`existing.revoke(now, newToken.getId())`), persists both, and returns new `AuthTokens`.
   - **`revoke`:**
     - If `rawRefreshToken` is non-blank and found by hash, marks it revoked (or revokes its family) idempotently.
2. **`UserAccountApplicationService`** (implements `GetUserProfilePort`, `DeleteAccountPort`):
   - `getById` / `getByHandle`: returns `User` or throws `UserNotFoundException`.
   - `deleteAccount(UUID userId)`: verifies user exists (`UserNotFoundException`), calls `refreshTokenRepository.deleteAllByUserId(userId)`, and calls `userRepository.deleteById(userId)`.

---

## 5. Required Unit Test Scenarios

### `UserHandleTest` & `UserTest` & `RefreshTokenTest`
1. `UserHandle` normalises `"  Oscar-Chef  "` → `"oscar-chef"`; rejects `< 3` chars, `> 30` chars, reserved handles (`"admin"`, `"me"`, `"recipes"`), and invalid symbols (`"oscar_chef"`, `"-oscar"`).
2. `User` defaults `displayName` to `handle.getValue()` when `displayName` is `null` or blank; trims/collapses `"  Oscar   Álvarez "` → `"Oscar Álvarez"`; validates raw password length (`8..128`).
3. `RefreshToken.hashRawToken` produces deterministic 64-char hex SHA-256; `isRevoked()`, `isExpiredAt()`, and `revoke(...)` behave as specified.

### `AuthApplicationServiceTest` & `UserAccountApplicationServiceTest`
1. **Registration:** happy path saves user with hashed password and returns `AuthTokens`; duplicate handle throws `DuplicateHandleException`.
2. **Authentication:** valid credentials issue tokens; wrong password or unknown handle throws `AuthenticationFailedException`.
3. **Refresh rotation:** valid active refresh token rotates to a new token in the same `familyId` and marks the old token `revokedAt != null` with `replacedByTokenId`.
4. **Refresh token reuse detection:** presenting an already-rotated `RefreshToken` invokes `refreshTokenRepository.revokeFamily(familyId, ...)` and throws `TokenCompromisedException`.
5. **Account deletion:** `deleteAccount` deletes refresh tokens and user; unknown user throws `UserNotFoundException`.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply test
```

- [ ] All unit tests in `identity` pass.
- [ ] `HexagonalArchitectureTest` passes (`domain_is_pure_java`, `application_is_framework_light`, port & service rules).
- [ ] Zero Error Prone warnings and Spotless check is clean.
