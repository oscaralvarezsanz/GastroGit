# ADR-004: Domain model style – Lombok `@Value` / `@Builder`

- **Status:** Accepted
- **Date:** 2026-10-18
- **Gate:** Technical (D3)
- **Feature / Phase:** Phase 0 (decided early because it affects the ArchUnit baseline)

## Context

The domain must be immutable and framework-free. The options were Java 21 records or the `hexagonal-spring-boot` skill convention, Lombok `@Value` + `@Builder(toBuilder = true)`.

## Decision

Domain models use **Lombok `@Value` and `@Builder(toBuilder = true)`**, following the skill convention.

- Lombok is the **only** non-JDK dependency allowed in `domain` (it is compile-time only and enforced by ArchUnit).
- Invariants are validated when objects are created, e.g. in a constructor or static factory annotated `@Builder`. A domain object must never exist in an invalid state.
- Java 21 features are still welcome where they fit: `sealed` interfaces and pattern matching for closed hierarchies (e.g. quantity kinds, diff deltas), `enum`s, and `record`s for small internal value tuples.

## Alternatives considered

- **Java records everywhere:** no extra dependency and native, but `with`-style copying is verbose for large snapshots and the code would differ from the skill convention.

## Consequences

- One consistent style across all modules.
- `toBuilder()` makes deriving the next snapshot from the current head straightforward.
- Builders can produce invalid objects unless invariants are enforced in the builder-backed constructor. Unit tests must cover this.
