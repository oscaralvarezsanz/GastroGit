package com.gastrogit.discovery.infrastructure.out.persistence;

import com.gastrogit.discovery.application.port.out.RecipeSearchRepository;
import com.gastrogit.discovery.domain.model.DiscoveredRecipe;
import com.gastrogit.kitchen.domain.model.MediaRef;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class PostgresRecipeSearchRepository implements RecipeSearchRepository {

    private final JdbcClient jdbcClient;

    public PostgresRecipeSearchRepository(JdbcClient jdbcClient) {
        this.jdbcClient = jdbcClient;
    }

    private static final RowMapper<DiscoveredRecipe> ROW_MAPPER = (rs, rowNum) -> {
        Timestamp createdAtTimestamp = rs.getTimestamp("created_at");
        Instant createdAt = (createdAtTimestamp != null) ? createdAtTimestamp.toInstant() : null;

        UUID coverPhotoMediaId = rs.getObject("cover_photo_media_id", UUID.class);
        MediaRef coverPhoto = null;
        if (coverPhotoMediaId != null) {
            coverPhoto = new MediaRef(
                    coverPhotoMediaId,
                    rs.getString("cover_photo_sha256"),
                    rs.getObject("cover_photo_width", Integer.class),
                    rs.getObject("cover_photo_height", Integer.class),
                    rs.getString("cover_photo_alt_text"));
        }

        return DiscoveredRecipe.builder()
                .id(rs.getObject("id", UUID.class))
                .ownerId(rs.getObject("owner_id", UUID.class))
                .ownerHandle(rs.getString("owner_handle"))
                .ownerDisplayName(rs.getString("owner_display_name"))
                .name(rs.getString("name"))
                .slug(rs.getString("slug"))
                .description(rs.getString("description"))
                .defaultBranchId(rs.getObject("default_branch_id", UUID.class))
                .coverPhoto(coverPhoto)
                .ownerAvatarMediaId(rs.getObject("owner_avatar_media_id", UUID.class))
                .createdAt(createdAt)
                .build();
    };

    @Override
    public List<DiscoveredRecipe> searchPublicRecipes(
            String query, UUID requesterId, Instant cursorCreatedAt, UUID cursorId, int limit) {
        StringBuilder sql = new StringBuilder("""
            SELECT r.id,
                   r.owner_id,
                   u.handle AS owner_handle,
                   u.display_name AS owner_display_name,
                   u.avatar_media_id AS owner_avatar_media_id,
                   r.name,
                   r.slug,
                   r.description,
                   r.default_branch_id,
                   (c.snapshot -> 'coverPhoto' ->> 'mediaId')::uuid AS cover_photo_media_id,
                   c.snapshot -> 'coverPhoto' ->> 'sha256' AS cover_photo_sha256,
                   (c.snapshot -> 'coverPhoto' ->> 'width')::integer AS cover_photo_width,
                   (c.snapshot -> 'coverPhoto' ->> 'height')::integer AS cover_photo_height,
                   c.snapshot -> 'coverPhoto' ->> 'altText' AS cover_photo_alt_text,
                   r.created_at
            FROM repositories r
            JOIN users u ON u.id = r.owner_id
            LEFT JOIN branches b ON b.id = r.default_branch_id
            LEFT JOIN commits c ON c.id = b.head_commit_id
            WHERE r.visibility = 'PUBLIC'
        """);

        Map<String, Object> params = new HashMap<>();

        if (requesterId != null) {
            sql.append("""
                 AND NOT EXISTS (
                     SELECT 1 FROM user_blocks ub
                     WHERE (ub.blocker_user_id = :requesterId AND ub.blocked_user_id = r.owner_id)
                        OR (ub.blocker_user_id = r.owner_id AND ub.blocked_user_id = :requesterId)
                 )
            """);
            params.put("requesterId", requesterId);
        }

        if (query != null && !query.isBlank()) {
            sql.append(
                    " AND (r.name ILIKE '%' || :q || '%' OR r.slug ILIKE '%' || :q || '%' OR u.handle ILIKE '%' || :q || '%')");
            params.put("q", query.trim());
        }

        if (cursorCreatedAt != null && cursorId != null) {
            sql.append(" AND (r.created_at, r.id) < (CAST(:cursorCreatedAt AS TIMESTAMPTZ), CAST(:cursorId AS UUID))");
            params.put("cursorCreatedAt", Timestamp.from(cursorCreatedAt));
            params.put("cursorId", cursorId);
        }

        sql.append(" ORDER BY r.created_at DESC, r.id DESC LIMIT :limit");
        params.put("limit", limit);

        var querySpec = jdbcClient.sql(sql.toString());
        for (Map.Entry<String, Object> entry : params.entrySet()) {
            querySpec = querySpec.param(entry.getKey(), entry.getValue());
        }

        return querySpec.query(ROW_MAPPER).list();
    }
}
