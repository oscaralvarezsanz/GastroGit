-- ============================================================================
-- V3: Phase 5 UGC Moderation (user_blocks, content_reports)
-- ============================================================================

CREATE TABLE user_blocks (
    blocker_user_id UUID        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    blocked_user_id UUID        NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (blocker_user_id, blocked_user_id),
    CONSTRAINT chk_user_blocks_no_self_block CHECK (blocker_user_id <> blocked_user_id)
);

CREATE INDEX idx_user_blocks_blocked_user_id ON user_blocks (blocked_user_id);

CREATE TABLE content_reports (
    id                  UUID         PRIMARY KEY,
    reporter_user_id    UUID         REFERENCES users(id) ON DELETE SET NULL,
    target_repo_id      UUID         REFERENCES repositories(id) ON DELETE CASCADE,
    target_owner_handle VARCHAR(30)  NOT NULL,
    target_recipe_slug  VARCHAR(100) NOT NULL,
    reason              VARCHAR(32)  NOT NULL,
    details             VARCHAR(500),
    status              VARCHAR(16)  NOT NULL DEFAULT 'OPEN',
    created_at          TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_content_reports_reason CHECK (reason IN ('SPAM', 'INAPPROPRIATE', 'COPYRIGHT', 'OTHER')),
    CONSTRAINT chk_content_reports_status CHECK (status IN ('OPEN', 'RESOLVED', 'DISMISSED'))
);

CREATE INDEX idx_content_reports_target_repo ON content_reports (target_repo_id, created_at DESC);
CREATE INDEX idx_content_reports_reporter    ON content_reports (reporter_user_id, created_at DESC);
