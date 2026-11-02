# Task 03 — OpenTelemetry Metrics & Tracing, Request Correlation Logging & Performance Benchmarks

- **Phase:** Phase 5 — MVP Hardening & Release
- **Module:** `backend/pom.xml`, `com.gastrogit.*.infrastructure`, `infra/otel`
- **Decision Record:** [ADR-001](../../decisions/001-hexagonal-modular-monolith.md), [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md), [ADR-020](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md)
- **Depends On:** [Task 01](01-ugc-moderation-gdpr-export-and-client-policy.md), [Task 02](02-security-hardening-and-rate-limiting.md)
- **Suggested Branch:** `feat/backend-opentelemetry-and-perf`

---

## 1. Objective

Equip the backend with production **OpenTelemetry (OTLP) metrics and distributed tracing**, structured correlation logging, and automated performance benchmarks (`PROJECT_PLAN.md` §2.1, §5, §6; [ADR-020 §2](../../decisions/020-phase-5-hardening-observability-ugc-and-release.md)):

1. **OpenTelemetry Metrics & Distributed Tracing:**
   - Integrate `io.micrometer:micrometer-registry-otlp` for OpenTelemetry metrics export and `io.micrometer:micrometer-tracing-bridge-otel` + `io.opentelemetry:opentelemetry-exporter-otlp` for OpenTelemetry trace export.
   - Instrument domain-level business metrics (`gastrogit.auth.*`, `gastrogit.recipes.*`, `gastrogit.commits.*`, `gastrogit.moderation.*`, `gastrogit.ratelimit.*`, `gastrogit.history.traversal.duration`) via `MeterRegistry`.
   - Provide a self-contained OpenTelemetry Collector configuration (`infra/otel/otel-collector-config.yaml`) for local and production Docker Compose stacks.
2. **Request Correlation (`X-Request-Id`) & Structured Logging:**
   - Implement `RequestCorrelationFilter` to accept or generate `X-Request-Id`, bind `requestId` into SLF4J MDC alongside OpenTelemetry `traceId` and `spanId`, and echo `X-Request-Id` on every response.
   - Configure structured JSON log output in `application-prod.yml`.
3. **Performance & Latency Benchmarks (`PerformanceBenchmarkIT`):**
   - Verify the `PROJECT_PLAN.md` §6 targets against real PostgreSQL 17 (Testcontainers):
     - `p95 < 200 ms` for recipe detail, explore search, and paginated history reads.
     - 1,000-commit history DAG creation and `ltree` / recursive CTE traversal completing smoothly under the latency budget.

---

## 2. Architectural Constraints

1. **Pure Domain & Clean Application Layers (`HexagonalArchitectureTest`):**
   - `domain` and `application` packages must remain free of Micrometer or OpenTelemetry imports where possible, or instrumentation must be applied in `infrastructure` (controllers, filters, or persistence/security adapters) so `domain_is_pure_java` and `module_adapters_are_independent` pass without modification.
   - Each module (`identity`, `versioning`) records its own metrics in its `infrastructure` layer directly through Spring Boot's auto-configured `MeterRegistry` (`io.micrometer.core.instrument.MeterRegistry`), avoiding cross-module `infrastructure` dependencies!
2. **Zero External Network Calls in Tests:**
   - In default/test profiles (`application.yml`), OTLP network export is disabled (`management.otlp.metrics.export.enabled: ${GASTROGIT_OTEL_METRICS_ENABLED:false}`, `management.tracing.enabled: ${GASTROGIT_OTEL_TRACING_ENABLED:true}` with no-op/in-memory span handling when endpoint is unset) so `mvn test` and `mvn verify` run 100 % offline and fast while recording all meters in the `MeterRegistry`.

---

## 3. Package & File Structure to Create / Modify

```text
backend/
├── pom.xml                                                           (MODIFY)
├── src/main/resources/
│   ├── application.yml                                               (MODIFY)
│   └── application-prod.yml                                          (MODIFY)
└── src/main/java/com/gastrogit/
    ├── identity/infrastructure/
    │   ├── config/
    │   │   ├── RateLimitFilter.java                                  (MODIFY - record ratelimit counter)
    │   │   └── RequestCorrelationFilter.java                         (CREATE)
    │   └── in/web/
    │       ├── IdentityController.java                               (MODIFY - record auth counters)
    │       └── MetaAndModerationController.java                      (MODIFY - record report counter)
    └── versioning/infrastructure/
        └── in/web/
            ├── CommitController.java                                 (MODIFY - record commit & history metrics)
            └── RecipeController.java                                 (MODIFY - record recipe counter)

infra/
├── docker-compose.yml                                                (MODIFY)
└── otel/
    └── otel-collector-config.yaml                                    (CREATE)

backend/src/test/java/com/gastrogit/
├── ObservabilityAndMetricsIT.java                                    (CREATE)
└── versioning/
    └── PerformanceBenchmarkIT.java                                   (CREATE)
```

---

## 4. Detailed Specifications

### 4.1 Maven Dependencies (`backend/pom.xml`)

Add the Spring Boot-managed OpenTelemetry dependencies:

```xml
<!-- OpenTelemetry Metrics (OTLP) & Distributed Tracing -->
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-otlp</artifactId>
</dependency>
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-tracing-bridge-otel</artifactId>
</dependency>
<dependency>
    <groupId>io.opentelemetry</groupId>
    <artifactId>opentelemetry-exporter-otlp</artifactId>
</dependency>
```

---

### 4.2 OpenTelemetry Configuration (`application.yml` & `application-prod.yml`)

In `backend/src/main/resources/application.yml`:

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics
  endpoint:
    health:
      probes:
        enabled: true
  metrics:
    tags:
      service.name: ${spring.application.name}
      deployment.environment: ${GASTROGIT_ENV:local}
    distribution:
      percentiles-histogram:
        http.server.requests: true
  otlp:
    metrics:
      export:
        enabled: ${GASTROGIT_OTEL_METRICS_ENABLED:false}
        url: ${GASTROGIT_OTEL_METRICS_ENDPOINT:http://localhost:4318/v1/metrics}
        step: ${GASTROGIT_OTEL_EXPORT_STEP:30s}
    tracing:
      endpoint: ${GASTROGIT_OTEL_TRACING_ENDPOINT:http://localhost:4318/v1/traces}
  tracing:
    sampling:
      probability: ${GASTROGIT_OTEL_SAMPLING_PROBABILITY:1.0}

logging:
  pattern:
    correlation: "[%X{requestId:-},%X{traceId:-},%X{spanId:-}] "
```

In `backend/src/main/resources/application-prod.yml`:
- Enable structured logging (`logging.structured.format.console: ecs`) so production container stdout emits machine-parseable JSON lines containing `requestId`, `traceId`, `spanId`, timestamp, level, logger, and message.
- Enable `management.otlp.metrics.export.enabled: ${GASTROGIT_OTEL_METRICS_ENABLED:true}`.

---

### 4.3 Custom OpenTelemetry Metrics (`MeterRegistry`)

Record the following meters with consistent naming and low-cardinality tags:

| Meter Name | Type | Tags | Where Recorded |
| --- | --- | --- | --- |
| `gastrogit.auth.registrations` | `Counter` | — | `IdentityController.register` |
| `gastrogit.auth.logins` | `Counter` | `outcome=success\|failure` | `IdentityController.login` / `IdentityExceptionHandler` |
| `gastrogit.auth.token_compromised` | `Counter` | — | `IdentityExceptionHandler.handleTokenCompromised` |
| `gastrogit.recipes.created` | `Counter` | `visibility=PUBLIC\|PRIVATE` | `RecipeController.createRecipe` |
| `gastrogit.commits.created` | `Counter` | — | `CommitController.createCommit` & `createCommitOnBranch` |
| `gastrogit.commits.non_fast_forward` | `Counter` | — | `VersioningExceptionHandler.handleNonFastForward` |
| `gastrogit.moderation.reports` | `Counter` | `reason=SPAM\|INAPPROPRIATE\|COPYRIGHT\|OTHER` | `MetaAndModerationController.createContentReport` |
| `gastrogit.ratelimit.rejected` | `Counter` | `bucket=auth\|write` | `RateLimitFilter` |
| `gastrogit.history.traversal.duration` | `Timer` | `firstParentOnly=true\|false` | `CommitController.getRecipeHistory` |

---

### 4.4 `RequestCorrelationFilter` (`identity.infrastructure.config`)

- Annotated with `@Component` and `@Order(Ordered.HIGHEST_PRECEDENCE)`.
- Inspects incoming header `X-Request-Id`:
  - If present, non-blank, length `<= 64`, and matches `^[a-zA-Z0-9._-]+$`, reuses it; otherwise generates `UUID.randomUUID().toString()`.
- Sets `MDC.put("requestId", requestId)` and `response.setHeader("X-Request-Id", requestId)` before `filterChain.doFilter(request, response)`, and clears `MDC.remove("requestId")` in `finally`.

---

### 4.5 Self-Contained OpenTelemetry Collector (`infra/otel/otel-collector-config.yaml`)

Provide a clean OTel Collector configuration accepting OTLP HTTP (`4318`) and gRPC (`4317`) for both metrics and traces, processing with `batch`, and exporting to `debug` (stdout) so developers can inspect live OpenTelemetry metrics and trace spans via `docker compose logs otel-collector` without any external SaaS account.

---

## 5. Required Integration & Performance Tests

### `ObservabilityAndMetricsIT`
1. **Request correlation (`X-Request-Id`):**
   - Sending a request with `X-Request-Id: test-req-123` echoes `X-Request-Id: test-req-123` in the response.
   - Sending a request without `X-Request-Id` generates and returns a valid UUID `X-Request-Id`.
2. **OpenTelemetry MeterRegistry & Custom Domain Counters/Timers:**
   - Verifies `OtlpMeterRegistry` (or composite `MeterRegistry`) is wired on the classpath.
   - Exercises user registration, login, recipe creation, commit creation, non-fast-forward conflict, content report, and history query, and asserts that `gastrogit.auth.registrations`, `gastrogit.auth.logins`, `gastrogit.recipes.created`, `gastrogit.commits.created`, `gastrogit.commits.non_fast_forward`, `gastrogit.moderation.reports`, and `gastrogit.history.traversal.duration` increment in `MeterRegistry`.

### `PerformanceBenchmarkIT`
1. **1,000-Commit History DAG Seed & Traversal (`PROJECT_PLAN.md` §6):**
   - Programmatically inserts a recipe with a chain/DAG of **1,000 commits** (using batch JDBC / repository inserts for fast test setup) with valid `ltree` `tree_path` labels and multiple branches.
   - Measures 30 sequential calls to:
     - `GET /api/v1/recipes/{owner}/{slug}/history?limit=50`
     - `GET /api/v1/recipes/{owner}/{slug}`
     - `GET /api/v1/explore/recipes?q=carbonara`
   - Computes p95 latency across the measured runs and asserts **`p95 < 200 ms`** for each read endpoint.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply verify
```

- [ ] `ObservabilityAndMetricsIT` and `PerformanceBenchmarkIT` (`p95 < 200 ms` on 1,000-commit history) pass.
- [ ] `HexagonalArchitectureTest` passes with zero violations.
- [ ] Zero Error Prone warnings and Spotless check is clean.
