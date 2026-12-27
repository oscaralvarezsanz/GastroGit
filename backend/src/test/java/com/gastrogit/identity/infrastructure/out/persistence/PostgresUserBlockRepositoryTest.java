package com.gastrogit.identity.infrastructure.out.persistence;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.identity.domain.model.User;
import java.sql.ResultSet;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.jdbc.core.simple.JdbcClient.MappedQuerySpec;
import org.springframework.jdbc.core.simple.JdbcClient.StatementSpec;

class PostgresUserBlockRepositoryTest {

    private final JdbcClient jdbcClient = mock(JdbcClient.class);
    private final StatementSpec statementSpec = mock(StatementSpec.class);
    private final PostgresUserBlockRepository repository = new PostgresUserBlockRepository(jdbcClient);

    @Test
    @SuppressWarnings("unchecked")
    void shouldSelectAndMapAvatarMediaIdWhenFindingBlockedUsers() throws Exception {
        MappedQuerySpec<User> mappedQuerySpec = mock(MappedQuerySpec.class);
        UUID blockerUserId = UUID.randomUUID();
        UUID blockedWithAvatarId = UUID.randomUUID();
        UUID blockedWithoutAvatarId = UUID.randomUUID();
        UUID avatarMediaId = UUID.randomUUID();
        Instant createdAt = Instant.parse("2026-12-26T20:00:00Z");

        when(jdbcClient.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.query(any(RowMapper.class))).thenReturn(mappedQuerySpec);
        when(mappedQuerySpec.list()).thenReturn(List.of());

        repository.findBlockedUsersByBlockerId(blockerUserId);

        ArgumentCaptor<String> sqlCaptor = ArgumentCaptor.forClass(String.class);
        verify(jdbcClient).sql(sqlCaptor.capture());
        assertThat(sqlCaptor.getValue()).contains("u.avatar_media_id");

        ArgumentCaptor<RowMapper<User>> rowMapperCaptor = ArgumentCaptor.forClass(RowMapper.class);
        verify(statementSpec).query(rowMapperCaptor.capture());
        RowMapper<User> rowMapper = rowMapperCaptor.getValue();

        ResultSet rsWithAvatar = mock(ResultSet.class);
        when(rsWithAvatar.getObject("id", UUID.class)).thenReturn(blockedWithAvatarId);
        when(rsWithAvatar.getString("handle")).thenReturn("chef1");
        when(rsWithAvatar.getString("display_name")).thenReturn("Chef One");
        when(rsWithAvatar.getString("email")).thenReturn("chef1@example.com");
        when(rsWithAvatar.getString("password_hash")).thenReturn("hashed");
        when(rsWithAvatar.getTimestamp("created_at")).thenReturn(Timestamp.from(createdAt));
        when(rsWithAvatar.getObject("avatar_media_id", UUID.class)).thenReturn(avatarMediaId);

        ResultSet rsWithoutAvatar = mock(ResultSet.class);
        when(rsWithoutAvatar.getObject("id", UUID.class)).thenReturn(blockedWithoutAvatarId);
        when(rsWithoutAvatar.getString("handle")).thenReturn("chef2");
        when(rsWithoutAvatar.getString("display_name")).thenReturn("Chef Two");
        when(rsWithoutAvatar.getString("email")).thenReturn(null);
        when(rsWithoutAvatar.getString("password_hash")).thenReturn("hashed");
        when(rsWithoutAvatar.getTimestamp("created_at")).thenReturn(Timestamp.from(createdAt));
        when(rsWithoutAvatar.getObject("avatar_media_id", UUID.class)).thenReturn(null);

        User mappedWithAvatar = rowMapper.mapRow(rsWithAvatar, 0);
        User mappedWithoutAvatar = rowMapper.mapRow(rsWithoutAvatar, 1);

        assertThat(mappedWithAvatar).isNotNull();
        assertThat(mappedWithAvatar.getAvatarMediaId()).isEqualTo(avatarMediaId);
        assertThat(mappedWithoutAvatar).isNotNull();
        assertThat(mappedWithoutAvatar.getAvatarMediaId()).isNull();
    }
}
