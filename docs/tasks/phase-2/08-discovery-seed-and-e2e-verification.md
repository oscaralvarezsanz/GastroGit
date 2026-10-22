# Task 08 — Discovery (Explore/Search), Seed Data & End-to-End Verification

- **Phase:** Phase 2 — Persistence, REST API & Security
- **Module:** `com.gastrogit.discovery`, cross-cutting seed & E2E verification
- **Decision Record:** [ADR-001](../../decisions/001-hexagonal-modular-monolith.md), [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md), [ADR-016](../../decisions/016-rest-api-contract-and-error-handling.md)
- **Depends On:** [Task 06](06-recipes-application-and-api.md), [Task 07](07-commits-branches-history-api.md)
- **Suggested Branch:** `feat/discovery-explore-and-seed`

---

## 1. Objective

Implement the MVP `discovery` module (`GET /api/v1/explore/recipes` with case-insensitive search by recipe name/slug or chef handle and cursor pagination over `PUBLIC` recipes), implement an idempotent local/staging seed runner (`CarbonaraShowcaseSeeder` active under the `seed` or `local` profile) populating the Carbonara showcase family, and complete the Phase 2 exit verification suite.

---

## 2. Architectural Constraints

1. **Module Isolation (`HexagonalArchitectureTest`):**
   - `com.gastrogit.discovery` has its own `domain`, `application`, and `infrastructure` packages.
   - `discovery.infrastructure.out.persistence` queries public recipe read projections directly via `JdbcClient` (read-only query over `repositories` joined with `users` where `visibility = 'PUBLIC'`), keeping `discovery` completely decoupled from `versioning.infrastructure` (`module_adapters_are_independent`).
2. **Idempotent Seeding:**
   - The showcase seeder must check whether demo chef `"oscar"` and `"oscar/carbonara-clasica"` already exist before inserting, and must only run when `gastrogit.seed.enabled=true` (enabled in `local` profile, disabled by default in tests unless explicitly tested).

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/discovery/
├── domain/model/
│   └── DiscoveredRecipe.java
├── application/
│   ├── port/
│   │   ├── in/
│   │   │   └── ExploreRecipesPort.java
│   │   └── out/
│   │       └── RecipeSearchRepository.java
│   └── service/
│       └── ExploreRecipesApplicationService.java
└── infrastructure/
    ├── config/
    │   ├── CarbonaraShowcaseSeeder.java
    │   └── DiscoveryUseCaseConfig.java
    ├── in/web/
    │   └── ExploreController.java
    └── out/persistence/
        └── PostgresRecipeSearchRepository.java

backend/src/test/java/com/gastrogit/discovery/
├── ExploreRecipesIT.java
└── CarbonaraShowcaseSeederIT.java
```

---

## 4. Detailed Component Specifications

### 4.1 `DiscoveredRecipe` & `ExploreRecipesPort` (`com.gastrogit.discovery`)

- **`DiscoveredRecipe` (`@Value @Builder(toBuilder = true)`):**
  - `UUID id`
  - `String ownerHandle`
  - `String ownerDisplayName`
  - `String name`
  - `String slug`
  - `String description`
  - `Instant createdAt`
- **`ExploreRecipesPort`:**
  - `ExplorePage explore(String query, String cursor, int limit);`
  - `record ExplorePage(List<DiscoveredRecipe> items, String nextCursor, boolean hasMore) {}`
- **`PostgresRecipeSearchRepository`:**
  - Queries `repositories r JOIN users u ON u.id = r.owner_id WHERE r.visibility = 'PUBLIC'`.
  - When `query` is non-blank, filters by `(r.name ILIKE '%' || :q || '%' OR r.slug ILIKE '%' || :q || '%' OR u.handle ILIKE '%' || :q || '%')`.
  - Applies keyset cursor pagination `(r.created_at, r.id) < (:cursorCreatedAt, :cursorId) ORDER BY r.created_at DESC, r.id DESC LIMIT :limitPlusOne`.

---

### 4.2 `CarbonaraShowcaseSeeder`

When `gastrogit.seed.enabled=true`, populates on startup (if not already present) using the public incoming application ports (`RegisterUserPort`, `CreateRecipePort`, `CreateCommitPort`, `CreateBranchPort`):
1. Demo chef `oscar` (`"Oscar Álvarez"`).
2. Recipe `oscar/carbonara-clasica` (`PUBLIC`) with:
   - Root commit `c1` on `main`: traditional Roman Carbonara (`Spaghetti 320g [anchor]`, `Guanciale 100g`, `Pecorino Romano 50g`, `Whole Egg 1 unit`, `Egg Yolk 3 unit`, `Black Pepper to_taste`).
   - Commit `c2` on `main`: `"Increase Guanciale to 150g and use 4 yolks only for richer emulsion"`.
   - Branch `exp/more-pepper` from `c1` with commit `c3`: `"Toast 5g coarsely cracked black pepper in rendered guanciale fat"`.
   - Branch `exp/grana-padano-40` from `c2` with commit `c4`: `"Blend 40% Grana Padano with 60% Pecorino Romano for milder saltiness"`.
3. A second showcase recipe `oscar/cacio-e-pepe` (`PUBLIC`) with 2 commits on `main` so search and lists have multiple dishes out of the box.

---

## 5. Required Integration Test Scenarios (`ExploreRecipesIT` & `CarbonaraShowcaseSeederIT`)

1. **Explore filtering & visibility:**
   - Public recipes `"Carbonara Clásica"` and `"Cacio e Pepe"` appear in `GET /api/v1/explore/recipes`, whereas a `PRIVATE` recipe `"Secret Family Sauce"` never appears in explore results.
2. **Search query (`?q=`):**
   - `GET /api/v1/explore/recipes?q=carbonara` returns only `"Carbonara Clásica"`.
   - `GET /api/v1/explore/recipes?q=oscar` returns both public recipes by `"oscar"`.
3. **Cursor pagination on Explore:**
   - `?limit=1` returns the newest public recipe with `hasMore = true` and `nextCursor`, and requesting `?limit=1&cursor=<nextCursor>` returns the second public recipe.
4. **Showcase seeder idempotency (`CarbonaraShowcaseSeederIT`):**
   - Running `CarbonaraShowcaseSeeder.seed()` twice in a row creates `oscar/carbonara-clasica` (with `main`, `exp/more-pepper`, `exp/grana-padano-40`) and `oscar/cacio-e-pepe` on the first run and performs a clean no-op on the second run.

---

## 6. Verification Checklist (Phase 2 Exit Gate)

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply verify
```

- [ ] All unit tests, `HexagonalArchitectureTest`, and `*IT` Testcontainers integration suites (`GastroGitApplicationIT`, `MvpSchemaMigrationIT`, `IdentityAuthFlowIT`, `VersioningPersistenceIT`, `RecipesApiIT`, `VersioningGitFlowIT`, `ExploreRecipesIT`, `CarbonaraShowcaseSeederIT`) pass.
- [ ] `archRule.failOnEmptyShould=true` can be enabled in `backend/src/test/resources/archunit.properties` now that all 4 MVP modules (`kitchen`, `versioning`, `identity`, `discovery`) are populated.
- [ ] Zero Error Prone warnings and Spotless check is clean.
