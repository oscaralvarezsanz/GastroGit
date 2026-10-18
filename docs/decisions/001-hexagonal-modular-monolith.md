# ADR-001: Hexagonal modular monolith on Spring Boot 4 / Java 21

- **Status:** Accepted
- **Date:** 2026-10-18
- **Gate:** Technical
- **Feature / Phase:** Phase 0 – Foundations

## Context

GastroGit's core (content-addressed commits, branches, history, and later diff/merge/scaling) is algorithm-heavy and must be testable without infrastructure. The developer wants a scalable hexagonal architecture from the MVP onwards, following the `hexagonal-spring-boot` conventions.

## Decision

- **Runtime:** Java 21 (LTS) and **Spring Boot 4.1.x**. This updates the plan's original "3.x": the 3.5 line's open-source support ended in 2026, and 4.x brings Jakarta EE 11, Jackson 3 and the modular starters.
- **Shape:** a single Maven module containing a **modular monolith**. Each bounded context is a package `com.gastrogit.<module>` with three layers:
  - `domain`: pure Java plus Lombok (see ADR-004). No Spring, JPA, Hibernate or Jackson.
  - `application`: `port.in` (`*Port` interfaces), `port.out` (`*Repository` or `*Port` interfaces), and `service` (use-case orchestration implementing incoming ports).
  - `infrastructure`: `in` (controllers, web mappers), `out` (persistence and other gateways), `config`.
- **Initial modules:** `identity`, `versioning`, `kitchen`, `discovery` (`proposals`, `cookruns`, `cookbooks` are added post-MVP).
- **Cross-module access:** a module talks to another only through that module's application ports or domain events. One exception: `kitchen` is a pure domain library that `versioning`'s domain may use directly.
- **Enforcement:** ArchUnit tests (`HexagonalArchitectureTest`) run in every build:
  - layer direction (infrastructure → application → domain);
  - the domain depends only on `java.*`, `lombok.*` and other domain packages;
  - the application layer has no persistence, web or serialisation imports;
  - port naming, and ports must be interfaces;
  - services are reachable only through ports;
  - no cycles between modules, and no direct adapter-to-adapter coupling across modules.
- **Persistence:** PostgreSQL 17 (`ltree`, `JSONB`, recursive CTEs). Flyway owns the schema and Hibernate only validates (`ddl-auto: validate`).
- **API:** API-first OpenAPI in `/api/openapi.yaml`. Generated DTOs are prefixed `Web*`, with MapStruct mappers. The generator and MapStruct are wired in Phase 2 together with the first approved contract (G3).
- **Errors:** RFC 9457 Problem Details (enabled from day one).
- **Quality tooling:** Error Prone (compile time), Spotless with palantir-java-format, JaCoCo, Testcontainers for `*IT` tests (via failsafe).

## Alternatives considered

- **Multi-module Maven (one module per context or layer):** stronger compile-time isolation, but too much ceremony for a single developer. ArchUnit gives equivalent guarantees. We can split later if a module needs to become independent.
- **Spring Boot 3.5:** what the plan originally said, but it no longer gets free updates.
- **Spring Modulith:** a good fit and still an option later. For now plain ArchUnit keeps the rules explicit and aligned with the skill conventions.

## Consequences

- Domain code can be built and tested at 100 % without Spring or a database (Phase 1).
- Rules fail CI immediately when broken. `archRule.failOnEmptyShould=false` is set only because the modules are empty in Phase 0.
- Spring Boot 4 / Jackson 3 compatibility must be checked when adding third-party libraries, especially the OpenAPI generator templates in Phase 2.
