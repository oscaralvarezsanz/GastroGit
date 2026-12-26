-- ============================================================================
-- V4: Cloudflare R2 Media Assets, Commit Refs, Deletion Outbox & Avatars
-- ============================================================================

CREATE TABLE media_assets (
    id            UUID         PRIMARY KEY,
    owner_user_id UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    purpose       VARCHAR(24)  NOT NULL,
    status        VARCHAR(16)  NOT NULL,
    object_key    VARCHAR(255) NOT NULL,
    content_type  VARCHAR(64)  NOT NULL,
    size_bytes    BIGINT       NOT NULL,
    sha256        CHAR(64)     NOT NULL,
    width         INTEGER,
    height        INTEGER,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    confirmed_at  TIMESTAMPTZ,
    CONSTRAINT uq_media_assets_object_key UNIQUE (object_key),
    CONSTRAINT chk_media_assets_purpose CHECK (purpose IN ('AVATAR', 'RECIPE_PHOTO')),
    CONSTRAINT chk_media_assets_status  CHECK (status IN ('PENDING', 'READY', 'DELETED')),
    CONSTRAINT chk_media_assets_size    CHECK (size_bytes > 0)
);

-- Fast per-user SHA-256 deduplication lookup
CREATE INDEX idx_media_assets_owner_dedup
    ON media_assets (owner_user_id, purpose, sha256)
    WHERE status = 'READY';

-- Fast quota aggregation & cleanup sweeps
CREATE INDEX idx_media_assets_owner_status ON media_assets (owner_user_id, status);
CREATE INDEX idx_media_assets_pending_created ON media_assets (created_at) WHERE status = 'PENDING';

-- Commit <-> Media reference table (many-to-many across commits, branches, and forks)
CREATE TABLE commit_media_refs (
    commit_id UUID NOT NULL REFERENCES commits(id) ON DELETE CASCADE,
    media_id  UUID NOT NULL REFERENCES media_assets(id) ON DELETE CASCADE,
    PRIMARY KEY (commit_id, media_id)
);

CREATE INDEX idx_commit_media_refs_media_id ON commit_media_refs (media_id);

-- Transactional outbox for reliable asynchronous R2 object deletion
CREATE TABLE media_deletion_outbox (
    id              UUID         PRIMARY KEY,
    object_key      VARCHAR(255) NOT NULL,
    reason          VARCHAR(32)  NOT NULL,
    attempts        INTEGER      NOT NULL DEFAULT 0,
    next_attempt_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    last_error      VARCHAR(500),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_media_deletion_outbox_due ON media_deletion_outbox (next_attempt_at);

-- Chef profile picture pointer
ALTER TABLE users
    ADD COLUMN avatar_media_id UUID REFERENCES media_assets(id) ON DELETE SET NULL;

-- Extend content_reports (V3) to support Apple 1.2 chef profile / avatar reporting
ALTER TABLE content_reports
    ADD COLUMN target_type VARCHAR(24) NOT NULL DEFAULT 'RECIPE',
    ALTER COLUMN target_recipe_slug DROP NOT NULL,
    ADD CONSTRAINT chk_content_reports_target_type
        CHECK (target_type IN ('RECIPE', 'USER_PROFILE')),
    ADD CONSTRAINT chk_content_reports_recipe_slug_required
        CHECK (target_type <> 'RECIPE' OR target_recipe_slug IS NOT NULL);
