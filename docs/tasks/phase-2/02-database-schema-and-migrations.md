# Task 02 — Database Schema & Flyway Migrations (`ltree`, `JSONB`)

- **Phase:** Phase 2 — Persistence, REST API & Security
- **Module:** `backend/src/main/resources/db/migration`
- **Decision Record:** [ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md)
- **Depends On:** [Task 01 — Identity Domain & Application Core](01-identity-domain-and-application.md)
- **Suggested Branch:** `feat/db-mvp-schema`

---

## 1. Objective

Create the Flyway migration `V2__mvp_schema.sql` defining the PostgreSQL 17 tables, constraints, foreign-key deletion rules (including lineage protection on account deletion), `ltree` GiST index, and `JSONB` GIN index for `users`, `refresh_tokens`, `repositories`, `commits`, and `branches`, verified with Testcontainers integration tests.

---

## 2. Architectural Constraints

1. **Flyway-owned schema ([ADR-001](../../decisions/001-hexagonal-modular-monolith.md)):** Flyway manages all DDL (`spring.jpa.hibernate.ddl-auto: validate`). Migrations are immutable once merged.
2. **Lineage safety on account deletion ([ADR-014](../../decisions/014-identity-auth-and-account-deletion.md), [ADR-015](../../decisions/015-persistence-schema-ltree-and-cas.md)):**
   - Deleting a `users` row cascades to `refresh_tokens` and to `repositories` owned by that user (`ON DELETE CASCADE`).
   - Deleting a `repositories` row cascades to its own `branches` and `commits` (`ON DELETE CASCADE`), and sets `forked_from_repo_id = NULL` on any downstream forked repositories (`ON DELETE SET NULL`).
   - On `commits`, `author_id` is nullable with `REFERENCES users(id) ON DELETE SET NULL`, so if a user authored a commit in another user's repository, deleting the author never deletes that commit or breaks the repository's `parent_id` / `merge_parent_id` DAG.
   - Within a surviving repository, `commits.parent_id` and `commits.merge_parent_id` use `ON DELETE RESTRICT` so an individual parent commit can never be deleted or set to `NULL` behind a child commit's back.

---

## 3. Package & File Structure to Create

```text
backend/src/main/resources/db/migration/
└── V2__mvp_schema.sql

backend/src/test/java/com/gastrogit/
└── MvpSchemaMigrationIT.java
```

---

## 4. Detailed DDL Specification (`V2__mvp_schema.sql`)

```sql
-- ============================================================================
-- V2: MVP Schema for Identity (users, refresh_tokens) and Versioning
--     (repositories, commits, branches)
-- ============================================================================

-- 1. Users (Identity)
CREATE TABLE users (
    id            UUID         PRIMARY KEY,
    handle        VARCHAR(30)  NOT NULL,
    display_name  VARCHAR(80)  NOT NULL,
    email         VARCHAR(255),
    password_hash VARCHAR(255) NOT NULL,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_users_handle UNIQUE (handle),
    CONSTRAINT uq_users_email  UNIQUE (email)
);

-- 2. Refresh Tokens (Rotating token families, SHA-256 hashed)
CREATE TABLE refresh_tokens (
    id                   UUID        PRIMARY KEY,
    user_id              UUID        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    family_id            UUID        NOT NULL,
    token_hash           CHAR(64)    NOT NULL,
    expires_at           TIMESTAMPTZ NOT NULL,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    revoked_at           TIMESTAMPTZ,
    replaced_by_token_id UUID        REFERENCES refresh_tokens(id) ON DELETE SET NULL,
    CONSTRAINT uq_refresh_tokens_hash UNIQUE (token_hash)
);

CREATE INDEX idx_refresh_tokens_user_id   ON refresh_tokens (user_id);
CREATE INDEX idx_refresh_tokens_family_id ON refresh_tokens (family_id);

-- 3. Repositories (Recipes)
CREATE TABLE repositories (
    id                  UUID         PRIMARY KEY,
    owner_id            UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name                VARCHAR(120) NOT NULL,
    slug                VARCHAR(100) NOT NULL,
    description         VARCHAR(500),
    visibility          VARCHAR(16)  NOT NULL,
    default_branch_id   UUID,
    forked_from_repo_id UUID         REFERENCES repositories(id) ON DELETE SET NULL,
    created_at          TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_repositories_owner_slug UNIQUE (owner_id, slug),
    CONSTRAINT chk_repositories_visibility CHECK (visibility IN ('PUBLIC', 'PRIVATE')),
    CONSTRAINT chk_repositories_no_self_fork CHECK (forked_from_repo_id IS NULL OR forked_from_repo_id <> id)
);

CREATE INDEX idx_repositories_owner_created ON repositories (owner_id, created_at DESC, id DESC);
CREATE INDEX idx_repositories_public_created ON repositories (created_at DESC, id DESC) WHERE visibility = 'PUBLIC';

-- 4. Commits (Immutable Content-Addressable Merkle DAG)
CREATE TABLE commits (
    id              UUID         PRIMARY KEY,
    repo_id         UUID         NOT NULL REFERENCES repositories(id) ON DELETE CASCADE,
    author_id       UUID         REFERENCES users(id) ON DELETE SET NULL,
    parent_id       UUID         REFERENCES commits(id) ON DELETE RESTRICT,
    merge_parent_id UUID         REFERENCES commits(id) ON DELETE RESTRICT,
    commit_hash     CHAR(64)     NOT NULL,
    message         VARCHAR(500) NOT NULL,
    tree_path       ltree        NOT NULL,
    snapshot        JSONB        NOT NULL,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_commits_repo_hash UNIQUE (repo_id, commit_hash),
    CONSTRAINT chk_commits_root_no_merge_parent CHECK (parent_id IS NOT NULL OR merge_parent_id IS NULL),
    CONSTRAINT chk_commits_distinct_parents CHECK (parent_id IS NULL OR merge_parent_id IS NULL OR parent_id <> merge_parent_id)
);

CREATE INDEX idx_commits_repo_created  ON commits (repo_id, created_at DESC);
CREATE INDEX idx_commits_tree_path     ON commits USING GIST (tree_path);
CREATE INDEX idx_commits_snapshot_gin  ON commits USING GIN (snapshot jsonb_path_ops);

-- 5. Branches (Movable Commit Pointers with CAS updates)
CREATE TABLE branches (
    id             UUID        PRIMARY KEY,
    repo_id        UUID        NOT NULL REFERENCES repositories(id) ON DELETE CASCADE,
    name           VARCHAR(50) NOT NULL,
    head_commit_id UUID        NOT NULL REFERENCES commits(id) ON DELETE RESTRICT,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_branches_repo_name UNIQUE (repo_id, name)
);

CREATE INDEX idx_branches_repo_id ON branches (repo_id);

-- Mutual FK between repositories.default_branch_id and branches.id
ALTER TABLE repositories
    ADD CONSTRAINT fk_repositories_default_branch
    FOREIGN KEY (default_branch_id) REFERENCES branches(id)
    ON DELETE SET NULL
    DEFERRABLE INITIALLY DEFERRED;
```

---

## 5. Required Integration Test Scenarios (`MvpSchemaMigrationIT`)

Using `@SpringBootTest` + `@Import(TestcontainersConfiguration.class)` + `JdbcClient`:
1. **Migration validation:** Flyway applies `V1` and `V2` cleanly and Hibernate schema validation passes.
2. **Atomic recipe + root commit + `main` branch insertion:** Inserting a user, a repository, a root commit with `ltree` path `'c_1111'`, a `main` branch, and setting `default_branch_id` succeeds.
3. **Content-addressed uniqueness (`uq_commits_repo_hash`):** Inserting two commits with the same `(repo_id, commit_hash)` fails with `DuplicateKeyException`, whereas the same `commit_hash` in two different `repo_id`s succeeds.
4. **Parent commit protection (`ON DELETE RESTRICT`):** Attempting to delete a parent commit while a child commit references it via `parent_id` or while a branch references it via `head_commit_id` is rejected by PostgreSQL (`DataIntegrityViolationException`), ensuring `parent_id` can never become `NULL`.
5. **Account deletion & cross-recipe lineage safety:**
   - User A owns Recipe A (`c1 -> c2`).
   - User B owns Recipe B (forked from Recipe A, `forked_from_repo_id = repoA.id`), and Recipe B contains a commit `b2` authored by User A (`author_id = userA.id`, `parent_id = b1.id`).
   - Deleting User A (`DELETE FROM users WHERE id = :userAId`):
     - Deletes User A and Recipe A (including Recipe A's branches and commits).
     - Preserves Recipe B with `forked_from_repo_id = NULL`.
     - Preserves commit `b2` in Recipe B with `author_id = NULL` and `parent_id = b1.id` intact!

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply verify
```

- [ ] `MvpSchemaMigrationIT` and `GastroGitApplicationIT` pass against PostgreSQL 17 Testcontainer.
- [ ] Zero Error Prone warnings and Spotless check is clean.
