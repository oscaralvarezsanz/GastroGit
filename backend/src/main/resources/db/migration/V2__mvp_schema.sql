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
