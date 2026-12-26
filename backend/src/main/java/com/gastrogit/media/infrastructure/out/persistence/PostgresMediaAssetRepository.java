package com.gastrogit.media.infrastructure.out.persistence;

import com.gastrogit.media.application.port.out.MediaAssetRepository;
import com.gastrogit.media.domain.model.MediaAsset;
import com.gastrogit.media.domain.model.MediaPurpose;
import com.gastrogit.media.domain.model.MediaStatus;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class PostgresMediaAssetRepository implements MediaAssetRepository {

    private static final long QUOTA_ADVISORY_LOCK_KEY = 7_426_341_901L;

    private static final String SELECT_COLUMNS = """
            id, owner_user_id, purpose, status, object_key, content_type,
            size_bytes, sha256, width, height, created_at, confirmed_at
            """;

    private final JdbcClient jdbcClient;

    public PostgresMediaAssetRepository(JdbcClient jdbcClient) {
        this.jdbcClient = jdbcClient;
    }

    @Override
    public MediaAsset save(MediaAsset asset) {
        String sql = """
                INSERT INTO media_assets (
                    id, owner_user_id, purpose, status, object_key, content_type,
                    size_bytes, sha256, width, height, created_at, confirmed_at
                )
                VALUES (
                    :id, :ownerUserId, :purpose, :status, :objectKey, :contentType,
                    :sizeBytes, :sha256, :width, :height, :createdAt, :confirmedAt
                )
                """;
        Timestamp confirmedAt = asset.getConfirmedAt() != null ? Timestamp.from(asset.getConfirmedAt()) : null;
        jdbcClient
                .sql(sql)
                .param("id", asset.getId())
                .param("ownerUserId", asset.getOwnerUserId())
                .param("purpose", asset.getPurpose().name())
                .param("status", asset.getStatus().name())
                .param("objectKey", asset.getObjectKey())
                .param("contentType", asset.getContentType())
                .param("sizeBytes", asset.getSizeBytes())
                .param("sha256", asset.getSha256())
                .param("width", asset.getWidth(), Types.INTEGER)
                .param("height", asset.getHeight(), Types.INTEGER)
                .param("createdAt", Timestamp.from(asset.getCreatedAt()))
                .param("confirmedAt", confirmedAt, Types.TIMESTAMP)
                .update();
        return asset;
    }

    @Override
    public Optional<MediaAsset> findById(UUID id) {
        String sql = "SELECT " + SELECT_COLUMNS + " FROM media_assets WHERE id = :id";
        return jdbcClient
                .sql(sql)
                .param("id", id)
                .query(PostgresMediaAssetRepository::mapRow)
                .optional();
    }

    @Override
    public List<MediaAsset> findAllByIds(Set<UUID> ids) {
        if (ids == null || ids.isEmpty()) {
            return List.of();
        }
        String sql = "SELECT " + SELECT_COLUMNS + " FROM media_assets WHERE id IN (:ids)";
        return jdbcClient
                .sql(sql)
                .param("ids", ids)
                .query(PostgresMediaAssetRepository::mapRow)
                .list();
    }

    @Override
    public Optional<MediaAsset> findReadyByOwnerPurposeAndSha256(
            UUID ownerUserId, MediaPurpose purpose, String sha256) {
        String sql = "SELECT " + SELECT_COLUMNS + """
                FROM media_assets
                WHERE owner_user_id = :ownerUserId
                  AND purpose = :purpose
                  AND sha256 = :sha256
                  AND status = 'READY'
                ORDER BY confirmed_at ASC NULLS LAST
                LIMIT 1
                """;
        return jdbcClient
                .sql(sql)
                .param("ownerUserId", ownerUserId)
                .param("purpose", purpose.name())
                .param("sha256", sha256)
                .query(PostgresMediaAssetRepository::mapRow)
                .optional();
    }

    @Override
    public List<MediaAsset> findAllActiveByOwnerUserId(UUID ownerUserId) {
        String sql = "SELECT " + SELECT_COLUMNS + """
                FROM media_assets
                WHERE owner_user_id = :ownerUserId
                  AND status <> 'DELETED'
                ORDER BY created_at ASC
                """;
        return jdbcClient
                .sql(sql)
                .param("ownerUserId", ownerUserId)
                .query(PostgresMediaAssetRepository::mapRow)
                .list();
    }

    @Override
    public void lockQuotaForUpdate() {
        jdbcClient
                .sql("SELECT pg_advisory_xact_lock(:lockKey)")
                .param("lockKey", QUOTA_ADVISORY_LOCK_KEY)
                .query(Object.class)
                .optional();
    }

    @Override
    public long sumActiveBytesTotal() {
        String sql = "SELECT COALESCE(SUM(size_bytes), 0) FROM media_assets WHERE status <> 'DELETED'";
        Long total = jdbcClient.sql(sql).query(Long.class).single();
        return total != null ? total : 0L;
    }

    @Override
    public long sumActiveBytesByOwnerUserId(UUID ownerUserId) {
        String sql = """
                SELECT COALESCE(SUM(size_bytes), 0)
                FROM media_assets
                WHERE owner_user_id = :ownerUserId
                  AND status <> 'DELETED'
                """;
        Long total = jdbcClient
                .sql(sql)
                .param("ownerUserId", ownerUserId)
                .query(Long.class)
                .single();
        return total != null ? total : 0L;
    }

    @Override
    public boolean updateStatusToReady(UUID id, Instant confirmedAt) {
        String sql = """
                UPDATE media_assets
                SET status = 'READY', confirmed_at = :confirmedAt
                WHERE id = :id AND status = 'PENDING'
                """;
        int rows = jdbcClient
                .sql(sql)
                .param("id", id)
                .param("confirmedAt", Timestamp.from(confirmedAt))
                .update();
        return rows > 0;
    }

    @Override
    public boolean updateStatusToDeleted(UUID id) {
        String sql = "UPDATE media_assets SET status = 'DELETED' WHERE id = :id AND status <> 'DELETED'";
        int rows = jdbcClient.sql(sql).param("id", id).update();
        if (rows > 0) {
            jdbcClient
                    .sql("UPDATE users SET avatar_media_id = NULL WHERE avatar_media_id = :mediaId")
                    .param("mediaId", id)
                    .update();
            return true;
        }
        return false;
    }

    @Override
    public List<MediaAsset> findExpiredPending(Instant cutoff) {
        String sql = "SELECT " + SELECT_COLUMNS + """
                FROM media_assets
                WHERE status = 'PENDING'
                  AND created_at < :cutoff
                ORDER BY created_at ASC
                FOR UPDATE SKIP LOCKED
                """;
        return jdbcClient
                .sql(sql)
                .param("cutoff", Timestamp.from(cutoff))
                .query(PostgresMediaAssetRepository::mapRow)
                .list();
    }

    @Override
    public boolean deletePendingById(UUID id) {
        String sql = "DELETE FROM media_assets WHERE id = :id AND status = 'PENDING'";
        int rows = jdbcClient.sql(sql).param("id", id).update();
        return rows > 0;
    }

    @Override
    public List<MediaAsset> findUnreferencedReadyRecipePhotos(Instant confirmedBefore) {
        String sql = """
                SELECT m.id, m.owner_user_id, m.purpose, m.status, m.object_key, m.content_type,
                       m.size_bytes, m.sha256, m.width, m.height, m.created_at, m.confirmed_at
                FROM media_assets m
                WHERE m.purpose = 'RECIPE_PHOTO'
                  AND m.status = 'READY'
                  AND m.confirmed_at < :confirmedBefore
                  AND NOT EXISTS (
                      SELECT 1 FROM commit_media_refs cmr WHERE cmr.media_id = m.id
                  )
                ORDER BY m.confirmed_at ASC
                """;
        return jdbcClient
                .sql(sql)
                .param("confirmedBefore", Timestamp.from(confirmedBefore))
                .query(PostgresMediaAssetRepository::mapRow)
                .list();
    }

    private static MediaAsset mapRow(ResultSet rs, int rowNum) throws SQLException {
        Timestamp createdAt = rs.getTimestamp("created_at");
        Timestamp confirmedAt = rs.getTimestamp("confirmed_at");
        String sha256 = rs.getString("sha256");
        return MediaAsset.builder()
                .id(rs.getObject("id", UUID.class))
                .ownerUserId(rs.getObject("owner_user_id", UUID.class))
                .purpose(MediaPurpose.valueOf(rs.getString("purpose")))
                .status(MediaStatus.valueOf(rs.getString("status")))
                .objectKey(rs.getString("object_key"))
                .contentType(rs.getString("content_type"))
                .sizeBytes(rs.getLong("size_bytes"))
                .sha256(sha256 != null ? sha256.trim() : null)
                .width(rs.getObject("width", Integer.class))
                .height(rs.getObject("height", Integer.class))
                .createdAt(createdAt != null ? createdAt.toInstant() : null)
                .confirmedAt(confirmedAt != null ? confirmedAt.toInstant() : null)
                .build();
    }
}
