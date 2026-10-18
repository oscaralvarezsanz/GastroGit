# ADR-003: Authentication – Spring Security with access and refresh tokens

- **Status:** Accepted (direction). Implementation details are validated in Phase 2.
- **Date:** 2026-10-18
- **Gate:** Technical (D2)
- **Feature / Phase:** Phase 0 decision, implemented in Phase 2

## Context

The plan originally compared external identity providers (Keycloak, Firebase Auth, Auth0, Supabase Auth). The developer chose to keep authentication inside the backend, using Spring Security only.

## Decision

The backend is its own authentication authority (module `identity`):

- Credentials: **username + password** (hashed with a modern adaptive algorithm via Spring Security's `PasswordEncoder`).
- **Short-lived access token** (signed JWT, validated statelessly by Spring Security's resource-server support) sent as `Authorization: Bearer`.
- **Long-lived refresh token**: opaque, stored server-side (hashed), **rotated on every use**, with reuse detection that revokes the whole token family, and revocable on sign-out and account deletion.
- No external identity provider in the MVP.

Details to validate in Phase 2 (gates G1/G3 for `identity`):

- token lifetimes;
- signing algorithm and key rotation;
- refresh-token storage on each platform (secure storage on mobile; HttpOnly cookie vs. memory on web);
- email verification and password reset;
- rate limiting on auth endpoints.

## Alternatives considered

- **Keycloak (self-hosted):** full-featured, but one more service to run and theme.
- **Managed IdP (Firebase/Auth0/Supabase):** quick to start, but adds vendor lock-in, cost and an external dependency for a core flow.

## Consequences

- We own password storage, token security and the account lifecycle. This needs careful security review (Phase 5).
- **Store compliance:** if a third-party social login (Google, etc.) is ever added, **Sign in with Apple** becomes mandatory (Apple 4.8). With username/password only, it is not required.
- Account deletion (Apple 5.1.1(v), Google Play) must revoke all refresh tokens.
