package com.gastrogit.versioning.infrastructure.out.persistence;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import com.gastrogit.kitchen.domain.model.CookingMetadata;
import com.gastrogit.kitchen.domain.model.CookingStep;
import com.gastrogit.kitchen.domain.model.Difficulty;
import com.gastrogit.kitchen.domain.model.IngredientSlug;
import com.gastrogit.kitchen.domain.model.MediaRef;
import com.gastrogit.kitchen.domain.model.Quantity;
import com.gastrogit.kitchen.domain.model.RecipeIngredient;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.kitchen.domain.model.StepId;
import com.gastrogit.kitchen.domain.model.Unit;
import com.gastrogit.versioning.domain.exception.CommitNotFoundException;
import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.infrastructure.out.persistence.json.RecipeSnapshotJsonCodec;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.simple.JdbcClient;

@ExtendWith(MockitoExtension.class)
class CommitPersistenceAdapterTest {

    @Mock
    private JdbcClient jdbc;

    @Mock
    private RecipeSnapshotJsonCodec jsonCodec;

    @Mock
    private JdbcClient.StatementSpec statementSpec;

    @SuppressWarnings("rawtypes")
    @Mock
    private JdbcClient.MappedQuerySpec mappedQuerySpec;

    private CommitPersistenceAdapter adapter;

    private final UUID recipeId = UUID.randomUUID();
    private final UUID authorId = UUID.randomUUID();
    private final Instant createdAt = Instant.parse("2026-10-24T10:00:00Z");
    private RecipeSnapshot snapshot;

    @BeforeEach
    void setUp() {
        adapter = new CommitPersistenceAdapter(jdbc, jsonCodec);

        RecipeIngredient ing = RecipeIngredient.builder()
                .slug(IngredientSlug.of("spaghetti"))
                .name("Spaghetti")
                .quantity(Quantity.of("300", Unit.GRAM))
                .build();
        CookingStep step = CookingStep.builder()
                .id(StepId.of("step-1"))
                .stepNumber(1)
                .instruction("Boil")
                .build();
        CookingMetadata meta = CookingMetadata.builder()
                .servings(2)
                .prepTimeMinutes(5)
                .cookTimeMinutes(10)
                .difficulty(Difficulty.EASY)
                .build();
        snapshot = RecipeSnapshot.builder()
                .ingredients(List.of(ing))
                .steps(List.of(step))
                .metadata(meta)
                .build();
    }

    @Test
    @DisplayName("saveRoot serialises snapshot, builds root tree_path and executes insert")
    void saveRootInsertsWithRootTreePath() {
        UUID rootId = UUID.randomUUID();
        Commit root = Commit.createRoot(rootId, recipeId, authorId, "root", snapshot, createdAt);

        when(jsonCodec.toJson(snapshot)).thenReturn("{\"ingredients\":[]}");
        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.update()).thenReturn(1);

        Commit saved = adapter.saveRoot(root);

        assertThat(saved).isEqualTo(root);
        verify(statementSpec).param("treePath", LtreePathHelper.toLabel(rootId));
        verify(statementSpec).update();
    }

    @Test
    @DisplayName("saveChild fetches parent tree_path, appends child label and executes insert")
    @SuppressWarnings("unchecked")
    void saveChildFetchesParentAndInserts() {
        UUID rootId = UUID.randomUUID();
        Commit root = Commit.createRoot(rootId, recipeId, authorId, "root", snapshot, createdAt);

        RecipeSnapshot s2 = snapshot.toBuilder()
                .metadata(snapshot.getMetadata().toBuilder().servings(3).build())
                .build();
        UUID childId = UUID.randomUUID();
        Commit child = Commit.createChild(childId, recipeId, authorId, root, "child", s2, createdAt.plusSeconds(10));

        when(jsonCodec.toJson(s2)).thenReturn("{\"ingredients\":[]}");
        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.query(eq(String.class))).thenReturn(mappedQuerySpec);
        when(mappedQuerySpec.optional()).thenReturn(Optional.of("c_root"));
        when(statementSpec.update()).thenReturn(1);

        Commit saved = adapter.saveChild(child);

        assertThat(saved).isEqualTo(child);
        verify(statementSpec).param("treePath", "c_root." + LtreePathHelper.toLabel(childId));
        verify(statementSpec).update();
    }

    @Test
    @DisplayName("saveChild throws CommitNotFoundException when parent commit tree_path is missing")
    @SuppressWarnings("unchecked")
    void saveChildFailsWhenParentMissing() {
        UUID rootId = UUID.randomUUID();
        Commit root = Commit.createRoot(rootId, recipeId, authorId, "root", snapshot, createdAt);

        RecipeSnapshot s2 = snapshot.toBuilder()
                .metadata(snapshot.getMetadata().toBuilder().servings(3).build())
                .build();
        UUID childId = UUID.randomUUID();
        Commit child = Commit.createChild(childId, recipeId, authorId, root, "child", s2, createdAt.plusSeconds(10));

        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.query(eq(String.class))).thenReturn(mappedQuerySpec);
        when(mappedQuerySpec.optional()).thenReturn(Optional.empty());

        assertThatThrownBy(() -> adapter.saveChild(child))
                .isInstanceOf(CommitNotFoundException.class)
                .hasMessageContaining(rootId.toString());
    }

    @Test
    @DisplayName("saveMerge fetches parent tree_path, appends merge label and executes insert with mergeParentId")
    @SuppressWarnings("unchecked")
    void saveMergeFetchesParentAndInserts() {
        UUID rootId = UUID.randomUUID();
        Commit root = Commit.createRoot(rootId, recipeId, authorId, "root", snapshot, createdAt);

        RecipeSnapshot s2 = snapshot.toBuilder()
                .metadata(snapshot.getMetadata().toBuilder().servings(3).build())
                .build();
        RecipeSnapshot s3 = snapshot.toBuilder()
                .metadata(snapshot.getMetadata().toBuilder().servings(4).build())
                .build();

        Commit p1 =
                Commit.createChild(UUID.randomUUID(), recipeId, authorId, root, "p1", s2, createdAt.plusSeconds(10));
        Commit p2 =
                Commit.createChild(UUID.randomUUID(), recipeId, authorId, root, "p2", s3, createdAt.plusSeconds(20));

        RecipeSnapshot sMerge = snapshot.toBuilder()
                .metadata(snapshot.getMetadata().toBuilder().servings(5).build())
                .build();
        UUID mergeId = UUID.randomUUID();
        Commit merge =
                Commit.createMerge(mergeId, recipeId, authorId, p1, p2, "merge", sMerge, createdAt.plusSeconds(30));

        when(jsonCodec.toJson(sMerge)).thenReturn("{\"ingredients\":[]}");
        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.query(eq(String.class))).thenReturn(mappedQuerySpec);
        when(mappedQuerySpec.optional()).thenReturn(Optional.of("c_root.c_p1"));
        when(statementSpec.update()).thenReturn(1);

        Commit saved = adapter.saveMerge(merge);

        assertThat(saved).isEqualTo(merge);
        verify(statementSpec).param("treePath", "c_root.c_p1." + LtreePathHelper.toLabel(mergeId));
        verify(statementSpec).param("mergeParentId", p2.getId());
        verify(statementSpec).update();
    }

    @Test
    @DisplayName("findById queries and maps commit")
    @SuppressWarnings("unchecked")
    void findByIdQueries() {
        UUID commitId = UUID.randomUUID();
        Commit commit = Commit.createRoot(commitId, recipeId, authorId, "root", snapshot, createdAt);

        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.query(any(RowMapper.class))).thenReturn(mappedQuerySpec);
        when(mappedQuerySpec.optional()).thenReturn(Optional.of(commit));

        Optional<Commit> result = adapter.findById(commitId);
        assertThat(result).isPresent().contains(commit);
    }

    @Test
    @DisplayName("findByRecipeIdAndHash queries and maps commit")
    @SuppressWarnings("unchecked")
    void findByRecipeIdAndHashQueries() {
        UUID commitId = UUID.randomUUID();
        Commit commit = Commit.createRoot(commitId, recipeId, authorId, "root", snapshot, createdAt);

        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.query(any(RowMapper.class))).thenReturn(mappedQuerySpec);
        when(mappedQuerySpec.optional()).thenReturn(Optional.of(commit));

        Optional<Commit> result = adapter.findByRecipeIdAndHash(recipeId, commit.getHash());
        assertThat(result).isPresent().contains(commit);
    }

    @Test
    @DisplayName("findAllByRecipeId queries and maps commit list")
    @SuppressWarnings("unchecked")
    void findAllByRecipeIdQueries() {
        UUID commitId = UUID.randomUUID();
        Commit commit = Commit.createRoot(commitId, recipeId, authorId, "root", snapshot, createdAt);

        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.query(any(RowMapper.class))).thenReturn(mappedQuerySpec);
        when(mappedQuerySpec.list()).thenReturn(List.of(commit));

        List<Commit> result = adapter.findAllByRecipeId(recipeId);
        assertThat(result).containsExactly(commit);
    }

    @Test
    @DisplayName("findFirstParentHistory queries with offset/limit and maps commit list")
    @SuppressWarnings("unchecked")
    void findFirstParentHistoryQueries() {
        UUID commitId = UUID.randomUUID();
        Commit commit = Commit.createRoot(commitId, recipeId, authorId, "root", snapshot, createdAt);

        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.query(any(RowMapper.class))).thenReturn(mappedQuerySpec);
        when(mappedQuerySpec.list()).thenReturn(List.of(commit));

        List<Commit> result = adapter.findFirstParentHistory(recipeId, commitId, 0, 10);
        assertThat(result).containsExactly(commit);
        verify(statementSpec).param("offset", 0);
        verify(statementSpec).param("limit", 10);
    }

    @Test
    void shouldReturnEmptyMapWhenFindingCoverPhotosForEmptyRecipeIds() {
        Map<UUID, MediaRef> result = adapter.findDefaultBranchHeadCoverPhotos(List.of());

        assertThat(result).isEmpty();
        verifyNoInteractions(jdbc);
    }

    @Test
    @SuppressWarnings("unchecked")
    void shouldBatchFetchDefaultBranchHeadCoverPhotos() throws SQLException {
        UUID mediaId = UUID.randomUUID();
        String coverJson = "{\"mediaId\":\"" + mediaId + "\"}";
        MediaRef coverPhoto = new MediaRef(mediaId, "a".repeat(64), 1200, 800, "Cover");
        List<UUID> recipeIds = List.of(recipeId);
        ArgumentCaptor<String> sqlCaptor = ArgumentCaptor.forClass(String.class);
        ArgumentCaptor<RowMapper<Map.Entry<UUID, MediaRef>>> mapperCaptor = ArgumentCaptor.forClass(RowMapper.class);

        when(jdbc.sql(sqlCaptor.capture())).thenReturn(statementSpec);
        when(statementSpec.param(eq("recipeIds"), eq(recipeIds))).thenReturn(statementSpec);
        when(statementSpec.query(mapperCaptor.capture())).thenReturn(mappedQuerySpec);
        when(mappedQuerySpec.list()).thenReturn(Arrays.asList(Map.entry(recipeId, coverPhoto), null));
        when(jsonCodec.mediaRefFromJson(coverJson)).thenReturn(coverPhoto);

        Map<UUID, MediaRef> result = adapter.findDefaultBranchHeadCoverPhotos(recipeIds);

        assertThat(result).containsOnly(Map.entry(recipeId, coverPhoto));
        String executedSql = sqlCaptor.getValue();
        assertThat(executedSql).doesNotContain("?");
        assertThat(executedSql).contains("jsonb_typeof(c.snapshot -> 'coverPhoto') = 'object'");

        RowMapper<Map.Entry<UUID, MediaRef>> rowMapper = mapperCaptor.getValue();
        ResultSet validRs = mock(ResultSet.class);
        when(validRs.getObject("recipe_id", UUID.class)).thenReturn(recipeId);
        when(validRs.getString("cover_photo_json")).thenReturn(coverJson);
        assertThat(rowMapper.mapRow(validRs, 0)).isEqualTo(Map.entry(recipeId, coverPhoto));

        ResultSet nullJsonRs = mock(ResultSet.class);
        when(nullJsonRs.getObject("recipe_id", UUID.class)).thenReturn(UUID.randomUUID());
        when(nullJsonRs.getString("cover_photo_json")).thenReturn(null);
        assertThat(rowMapper.mapRow(nullJsonRs, 1)).isNull();

        ResultSet blankJsonRs = mock(ResultSet.class);
        when(blankJsonRs.getObject("recipe_id", UUID.class)).thenReturn(UUID.randomUUID());
        when(blankJsonRs.getString("cover_photo_json")).thenReturn("   ");
        assertThat(rowMapper.mapRow(blankJsonRs, 2)).isNull();
    }
}
