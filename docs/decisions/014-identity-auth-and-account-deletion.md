# ADR-014: Identity domain model, password hashing, token lifecycle, and account deletion

- **Status:** Accepted
- **Date:** 2026-10-22
- **Gate:** G1 / G2 / Technical (completes ADR-003)
- **Feature / Phase:** Phase 2 – Feature 1 & 2 (Identity & Authentication)

## Context

In [ADR-003](003-authentication-spring-security-tokens.md), we decided that the `identity` module acts as our self-issued authentication authority using Spring Security, short-lived JWT access tokens, and rotating opaque refresh tokens. Before implementing Phase 2 persistence and security adapters, we need to lock down the `identity` domain model (`User`, `UserHandle`, `RefreshTokenFamily`), token lifetimes, signing algorithm, client transport, email scope, and store-mandated account deletion semantics (Apple 5.1.1(v), Google Play).

## Decision

### 1. Domain Model (G1) — `com.gastrogit.identity.domain`

- **`UserHandle` (`@Value @Builder(toBuilder = true)`):**
  - Wraps a normalised lowercase handle (`String value`) used in recipe addresses (`<handle>/<recipe-slug>`, e.g. `oscar/carbonara-clasica`).
  - Format: `^[a-z0-9]+(-[a-z0-9]+)*$`, length `3..30` characters (trimmed and lowercased with `Locale.ROOT`).
  - Reserved handles rejected: `"admin"`, `"api"`, `"auth"`, `"explore"`, `"health"`, `"login"`, `"logout"`, `"me"`, `"null"`, `"profile"`, `"recipes"`, `"register"`, `"root"`, `"search"`, `"settings"`, `"signup"`, `"system"`, `"undefined"`, `"users"`.
- **`User` (`@Value @Builder(toBuilder = true)`):**
  - `UUID id` (required).
  - `UserHandle handle` (required, unique across the system).
  - `String displayName` (required, trimmed & whitespace-collapsed, `1..80` chars; defaults to `handle.getValue()` if omitted at sign-up).
  - `String email` (optional/nullable in MVP; reserved column in DB for Phase 5 password reset).
  - `String passwordHash` (required, non-blank BCrypt/Argon2 encoded string produced via outgoing `PasswordHasherPort`).
  - `Instant createdAt` (required).
- **`RefreshToken` (`@Value @Builder(toBuilder = true)`):**
  - `UUID id` (required).
  - `UUID userId` (required).
  - `UUID familyId` (required — groups rotated tokens from the same sign-in session).
  - `String tokenHash` (required — SHA-256 hex digest of the raw 256-bit opaque token; raw token is never persisted).
  - `Instant expiresAt` (required).
  - `Instant createdAt` (required).
  - `Instant revokedAt` (nullable — set when rotated, signed out, or family-compromised).
  - `UUID replacedByTokenId` (nullable — points to the successor token on rotation).
- **Exceptions (`com.gastrogit.identity.domain.exception`):**
  - `InvalidUserException`, `AuthenticationFailedException`, `TokenCompromisedException`, `DuplicateHandleException`, `UserNotFoundException`.

### 2. Authentication & Token Rules (G2)

1. **No email required in Phase 2:** Sign-up and sign-in use `handle` + `password`. Password minimum length is `8` characters and maximum `128` characters. The `email` column is nullable in `users` to avoid requiring an email provider in the MVP.
2. **Access Token (JWT):**
   - Lifetime: **15 minutes** (`900` seconds).
   - Signing: **RS256** asymmetric RSA keypair with `kid` header to support zero-downtime key rotation (`NimbusJwtEncoder` / `NimbusJwtDecoder`).
   - Claims: `sub` (`user.id` UUID), `handle` (`user.handle.value`), `iat`, `exp`, `iss` (`"gastrogit"`).
3. **Refresh Token (Opaque, Rotating with Reuse Detection):**
   - Lifetime: **30 days**.
   - On `/api/v1/auth/refresh`:
     - Look up token by `SHA-256(rawToken)`.
     - If the token was **already revoked/rotated** (`revokedAt != null`), treat as **token theft / reuse**: immediately revoke **all tokens with the same `familyId`** and throw `TokenCompromisedException` (`HTTP 401`).
     - If expired (`now.isAfter(expiresAt)`), throw `AuthenticationFailedException` (`HTTP 401`).
     - Otherwise, mark current token revoked (`revokedAt = now`, `replacedByTokenId = newToken.id`) and issue a new access JWT + new refresh token in the same `familyId`.
4. **Dual-Transport for Web & Mobile:**
   - The raw refresh token is returned in the JSON response body (for iOS/Android secure storage) **and** set as an `HttpOnly; SameSite=Strict; Path=/api/v1/auth` cookie (`gastrogit_refresh_token`) for Web clients.
   - `/api/v1/auth/refresh` and `/api/v1/auth/logout` accept the refresh token from either the request body or the `gastrogit_refresh_token` cookie.
5. **Account Deletion & Lineage Safety (`DELETE /api/v1/users/me`):**
   - Hard-deletes the `User` row, all refresh tokens of the user, and all recipes owned by the user (along with their branches and commits owned exclusively by those recipes).
   - **Lineage protection for other recipes:** Before deleting a user or their recipes, any foreign references from *other* users' recipes or commits must be safely unlinked so no surviving recipe's commit DAG is ever broken:
     - `repositories.forked_from_repo_id` uses `ON DELETE SET NULL`.
     - `commits.author_id` is nullable in the database (`ON DELETE SET NULL`, representing a `"deleted-chef"` author on surviving commits in other recipes), or only commits belonging to the deleted user's own repositories are deleted while shared/forked commits in surviving repositories retain their `parent_id` / `merge_parent_id` chain intact.

## Alternatives considered

- **HS256 shared secret for JWTs:** simpler setup, but RS256 with `kid` cleanly separates token verification from signing and supports key rotation without invalidating active sessions.
- **Soft-deleting users (`deleted-user` placeholder):** rejected in favour of true hard deletion of the user's personal data and owned recipes, combined with `SET NULL` safeguards so external forks/recipes never lose commit lineage.

## Consequences

- Fulfils Apple App Store `5.1.1(v)` and Google Play account deletion requirements from the first backend release.
- Keeps `identity.domain` 100 % pure Java while delegating cryptographic hashing and JWT signing to `identity.infrastructure` adapters.
