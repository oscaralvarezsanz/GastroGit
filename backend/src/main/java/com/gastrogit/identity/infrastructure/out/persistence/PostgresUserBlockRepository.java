package com.gastrogit.identity.infrastructure.out.persistence;

import com.gastrogit.identity.application.port.out.UserBlockRepository;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserBlock;
import com.gastrogit.identity.domain.model.UserHandle;
import java.sql.Timestamp;
import java.util.List;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class PostgresUserBlockRepository implements UserBlockRepository {

    private final JdbcClient jdbcClient;

    public PostgresUserBlockRepository(JdbcClient jdbcClient) {
        this.jdbcClient = jdbcClient;
    }

    @Override
    public void save(UserBlock block) {
        String sql = """
                INSERT INTO user_blocks (blocker_user_id, blocked_user_id, created_at)
                VALUES (:blockerUserId, :blockedUserId, :createdAt)
                ON CONFLICT (blocker_user_id, blocked_user_id) DO NOTHING
                """;
        jdbcClient
                .sql(sql)
                .param("blockerUserId", block.getBlockerUserId())
                .param("blockedUserId", block.getBlockedUserId())
                .param("createdAt", Timestamp.from(block.getCreatedAt()))
                .update();
    }

    @Override
    public void delete(UUID blockerUserId, UUID blockedUserId) {
        String sql = """
                DELETE FROM user_blocks
                WHERE blocker_user_id = :blockerUserId
                  AND blocked_user_id = :blockedUserId
                """;
        jdbcClient
                .sql(sql)
                .param("blockerUserId", blockerUserId)
                .param("blockedUserId", blockedUserId)
                .update();
    }

    @Override
    public List<User> findBlockedUsersByBlockerId(UUID blockerUserId) {
        String sql = """
                SELECT u.id, u.handle, u.display_name, u.email, u.password_hash, u.created_at, u.avatar_media_id
                FROM user_blocks ub
                JOIN users u ON u.id = ub.blocked_user_id
                WHERE ub.blocker_user_id = :blockerUserId
                ORDER BY ub.created_at DESC, u.handle ASC
                """;
        return jdbcClient
                .sql(sql)
                .param("blockerUserId", blockerUserId)
                .query((rs, rowNum) -> User.builder()
                        .id(rs.getObject("id", UUID.class))
                        .handle(UserHandle.of(rs.getString("handle")))
                        .displayName(rs.getString("display_name"))
                        .email(rs.getString("email"))
                        .passwordHash(rs.getString("password_hash"))
                        .createdAt(rs.getTimestamp("created_at").toInstant())
                        .avatarMediaId(rs.getObject("avatar_media_id", UUID.class))
                        .build())
                .list();
    }
}
