package com.gastrogit.media.infrastructure.out.persistence;

import com.gastrogit.media.application.port.out.MediaDeletionOutboxRepository;
import com.gastrogit.media.domain.model.MediaDeletionOutboxEntry;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class PostgresMediaDeletionOutboxRepository implements MediaDeletionOutboxRepository {

    private final JdbcClient jdbcClient;

    public PostgresMediaDeletionOutboxRepository(JdbcClient jdbcClient) {
        this.jdbcClient = jdbcClient;
    }

    @Override
    public void enqueue(MediaDeletionOutboxEntry entry) {
        String sql = """
                INSERT INTO media_deletion_outbox (
                    id, object_key, reason, attempts, next_attempt_at, last_error, created_at
                )
                VALUES (
                    :id, :objectKey, :reason, :attempts, :nextAttemptAt, :lastError, :createdAt
                )
                """;
        jdbcClient
                .sql(sql)
                .param("id", entry.getId())
                .param("objectKey", entry.getObjectKey())
                .param("reason", entry.getReason())
                .param("attempts", entry.getAttempts())
                .param("nextAttemptAt", Timestamp.from(entry.getNextAttemptAt()))
                .param("lastError", entry.getLastError(), Types.VARCHAR)
                .param("createdAt", Timestamp.from(entry.getCreatedAt()))
                .update();
    }

    @Override
    public void enqueueAll(List<MediaDeletionOutboxEntry> entries) {
        if (entries == null || entries.isEmpty()) {
            return;
        }
        for (MediaDeletionOutboxEntry entry : entries) {
            enqueue(entry);
        }
    }

    @Override
    public List<MediaDeletionOutboxEntry> findDue(Instant now, int limit) {
        if (limit <= 0) {
            return List.of();
        }
        String sql = """
                SELECT id, object_key, reason, attempts, next_attempt_at, last_error, created_at
                FROM media_deletion_outbox
                WHERE next_attempt_at <= :now
                ORDER BY next_attempt_at ASC, created_at ASC
                LIMIT :limit
                """;
        return jdbcClient
                .sql(sql)
                .param("now", Timestamp.from(now))
                .param("limit", limit)
                .query(PostgresMediaDeletionOutboxRepository::mapRow)
                .list();
    }

    @Override
    public void deleteById(UUID id) {
        jdbcClient
                .sql("DELETE FROM media_deletion_outbox WHERE id = :id")
                .param("id", id)
                .update();
    }

    @Override
    public void recordFailure(UUID id, int attempts, Instant nextAttemptAt, String lastError) {
        String sql = """
                UPDATE media_deletion_outbox
                SET attempts = :attempts, next_attempt_at = :nextAttemptAt, last_error = :lastError
                WHERE id = :id
                """;
        jdbcClient
                .sql(sql)
                .param("id", id)
                .param("attempts", attempts)
                .param("nextAttemptAt", Timestamp.from(nextAttemptAt))
                .param("lastError", lastError, Types.VARCHAR)
                .update();
    }

    private static MediaDeletionOutboxEntry mapRow(ResultSet rs, int rowNum) throws SQLException {
        Timestamp nextAttemptAt = rs.getTimestamp("next_attempt_at");
        Timestamp createdAt = rs.getTimestamp("created_at");
        return MediaDeletionOutboxEntry.builder()
                .id(rs.getObject("id", UUID.class))
                .objectKey(rs.getString("object_key"))
                .reason(rs.getString("reason"))
                .attempts(rs.getInt("attempts"))
                .nextAttemptAt(nextAttemptAt != null ? nextAttemptAt.toInstant() : null)
                .lastError(rs.getString("last_error"))
                .createdAt(createdAt != null ? createdAt.toInstant() : null)
                .build();
    }
}
