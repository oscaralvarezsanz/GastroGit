package com.gastrogit.media.infrastructure.out.persistence;

import com.gastrogit.media.application.port.out.CommitMediaRefRepository;
import java.util.Set;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class PostgresCommitMediaRefRepository implements CommitMediaRefRepository {

    private final JdbcClient jdbcClient;

    public PostgresCommitMediaRefRepository(JdbcClient jdbcClient) {
        this.jdbcClient = jdbcClient;
    }

    @Override
    public void attachAll(UUID commitId, Set<UUID> mediaIds) {
        if (mediaIds == null || mediaIds.isEmpty()) {
            return;
        }
        String sql = """
                INSERT INTO commit_media_refs (commit_id, media_id)
                VALUES (:commitId, :mediaId)
                ON CONFLICT DO NOTHING
                """;
        for (UUID mediaId : mediaIds) {
            jdbcClient
                    .sql(sql)
                    .param("commitId", commitId)
                    .param("mediaId", mediaId)
                    .update();
        }
    }

    @Override
    public void deleteAllByOwnerMedia(UUID ownerUserId) {
        String sql = """
                DELETE FROM commit_media_refs cmr
                USING media_assets m
                WHERE cmr.media_id = m.id
                  AND m.owner_user_id = :ownerUserId
                """;
        jdbcClient.sql(sql).param("ownerUserId", ownerUserId).update();
    }
}
