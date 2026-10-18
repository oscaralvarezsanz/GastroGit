# Decision Records

Short records of architecture and domain decisions. Each approved gate (G1–G4) or significant technical choice gets one.

- File name: `NNN-kebab-title.md`, numbered in sequence and never reused.
- Once a record is **Accepted** it is never rewritten. To change a decision, write a new ADR and mark the old one **Superseded by ADR-NNN**.
- Use [`000-template.md`](000-template.md).

| ADR | Title | Status |
| --- | --- | --- |
| [001](001-hexagonal-modular-monolith.md) | Hexagonal modular monolith on Spring Boot 4 / Java 21 | Accepted |
| [002](002-frontend-stack-flutter.md) | Frontend stack: Flutter | Accepted |
| [003](003-authentication-spring-security-tokens.md) | Authentication: Spring Security with access and refresh tokens | Accepted (details in Phase 2) |
| [004](004-domain-model-style-lombok.md) | Domain model style: Lombok `@Value` / `@Builder` | Accepted |
| [005](005-repository-and-delivery-conventions.md) | Monorepo, trunk-based development, CI | Accepted |
