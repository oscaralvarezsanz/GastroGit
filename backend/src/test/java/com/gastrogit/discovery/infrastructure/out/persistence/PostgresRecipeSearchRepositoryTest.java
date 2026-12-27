package com.gastrogit.discovery.infrastructure.out.persistence;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.discovery.domain.model.DiscoveredRecipe;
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

class PostgresRecipeSearchRepositoryTest {

    private final JdbcClient jdbcClient = mock(JdbcClient.class);
    private final StatementSpec statementSpec = mock(StatementSpec.class);
    private final PostgresRecipeSearchRepository repository = new PostgresRecipeSearchRepository(jdbcClient);

    @Test
    @SuppressWarnings("unchecked")
    void shouldSelectAndMapCoverPhotoAndOwnerAvatarWithoutRawJsonbQuestionMarkOperator() throws Exception {
        MappedQuerySpec<DiscoveredRecipe> mappedQuerySpec = mock(MappedQuerySpec.class);
        UUID recipeId = UUID.randomUUID();
        UUID ownerId = UUID.randomUUID();
        UUID branchId = UUID.randomUUID();
        UUID coverId = UUID.randomUUID();
        UUID avatarId = UUID.randomUUID();
        String coverSha = "a".repeat(64);
        Instant createdAt = Instant.parse("2026-12-26T20:00:00Z");

        when(jdbcClient.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.query(any(RowMapper.class))).thenReturn(mappedQuerySpec);
        when(mappedQuerySpec.list()).thenReturn(List.of());

        repository.searchPublicRecipes("pasta", null, null, null, 21);

        ArgumentCaptor<String> sqlCaptor = ArgumentCaptor.forClass(String.class);
        verify(jdbcClient).sql(sqlCaptor.capture());
        String sql = sqlCaptor.getValue();
        assertThat(sql)
                .contains("LEFT JOIN branches b ON b.id = r.default_branch_id")
                .contains("LEFT JOIN commits c ON c.id = b.head_commit_id")
                .contains("u.avatar_media_id AS owner_avatar_media_id")
                .contains("(c.snapshot -> 'coverPhoto' ->> 'mediaId')::uuid AS cover_photo_media_id")
                .contains("c.snapshot -> 'coverPhoto' ->> 'sha256' AS cover_photo_sha256")
                .contains("(c.snapshot -> 'coverPhoto' ->> 'width')::integer AS cover_photo_width")
                .contains("(c.snapshot -> 'coverPhoto' ->> 'height')::integer AS cover_photo_height")
                .contains("c.snapshot -> 'coverPhoto' ->> 'altText' AS cover_photo_alt_text")
                .doesNotContain("?");

        ArgumentCaptor<RowMapper<DiscoveredRecipe>> rowMapperCaptor = ArgumentCaptor.forClass(RowMapper.class);
        verify(statementSpec).query(rowMapperCaptor.capture());
        RowMapper<DiscoveredRecipe> rowMapper = rowMapperCaptor.getValue();

        ResultSet rsWithMedia = mock(ResultSet.class);
        when(rsWithMedia.getObject("id", UUID.class)).thenReturn(recipeId);
        when(rsWithMedia.getObject("owner_id", UUID.class)).thenReturn(ownerId);
        when(rsWithMedia.getString("owner_handle")).thenReturn("oscar");
        when(rsWithMedia.getString("owner_display_name")).thenReturn("Oscar Alvarez");
        when(rsWithMedia.getString("name")).thenReturn("Carbonara Clasica");
        when(rsWithMedia.getString("slug")).thenReturn("carbonara-clasica");
        when(rsWithMedia.getString("description")).thenReturn("Roman pasta");
        when(rsWithMedia.getObject("default_branch_id", UUID.class)).thenReturn(branchId);
        when(rsWithMedia.getTimestamp("created_at")).thenReturn(Timestamp.from(createdAt));
        when(rsWithMedia.getObject("owner_avatar_media_id", UUID.class)).thenReturn(avatarId);
        when(rsWithMedia.getObject("cover_photo_media_id", UUID.class)).thenReturn(coverId);
        when(rsWithMedia.getString("cover_photo_sha256")).thenReturn(coverSha);
        when(rsWithMedia.getObject("cover_photo_width", Integer.class)).thenReturn(1600);
        when(rsWithMedia.getObject("cover_photo_height", Integer.class)).thenReturn(900);
        when(rsWithMedia.getString("cover_photo_alt_text")).thenReturn("Plated carbonara");

        ResultSet rsWithoutMedia = mock(ResultSet.class);
        when(rsWithoutMedia.getObject("id", UUID.class)).thenReturn(recipeId);
        when(rsWithoutMedia.getObject("owner_id", UUID.class)).thenReturn(ownerId);
        when(rsWithoutMedia.getString("owner_handle")).thenReturn("oscar");
        when(rsWithoutMedia.getString("owner_display_name")).thenReturn("Oscar Alvarez");
        when(rsWithoutMedia.getString("name")).thenReturn("Plain Broth");
        when(rsWithoutMedia.getString("slug")).thenReturn("plain-broth");
        when(rsWithoutMedia.getString("description")).thenReturn(null);
        when(rsWithoutMedia.getObject("default_branch_id", UUID.class)).thenReturn(branchId);
        when(rsWithoutMedia.getTimestamp("created_at")).thenReturn(Timestamp.from(createdAt));
        when(rsWithoutMedia.getObject("owner_avatar_media_id", UUID.class)).thenReturn(null);
        when(rsWithoutMedia.getObject("cover_photo_media_id", UUID.class)).thenReturn(null);
        when(rsWithoutMedia.getObject("cover_photo_width", Integer.class)).thenReturn(null);
        when(rsWithoutMedia.getObject("cover_photo_height", Integer.class)).thenReturn(null);

        DiscoveredRecipe withMedia = rowMapper.mapRow(rsWithMedia, 0);
        DiscoveredRecipe withoutMedia = rowMapper.mapRow(rsWithoutMedia, 1);

        assertThat(withMedia).isNotNull();
        assertThat(withMedia.getOwnerAvatarMediaId()).isEqualTo(avatarId);
        assertThat(withMedia.getCoverPhoto()).isNotNull();
        assertThat(withMedia.getCoverPhoto().getMediaId()).isEqualTo(coverId);
        assertThat(withMedia.getCoverPhoto().getSha256()).isEqualTo(coverSha);
        assertThat(withMedia.getCoverPhoto().getWidth()).isEqualTo(1600);
        assertThat(withMedia.getCoverPhoto().getHeight()).isEqualTo(900);
        assertThat(withMedia.getCoverPhoto().getAltText()).isEqualTo("Plated carbonara");

        assertThat(withoutMedia).isNotNull();
        assertThat(withoutMedia.getOwnerAvatarMediaId()).isNull();
        assertThat(withoutMedia.getCoverPhoto()).isNull();
    }
}
