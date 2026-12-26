package com.gastrogit.versioning.infrastructure.out.persistence;

import com.gastrogit.kitchen.domain.model.MediaRef;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.versioning.application.port.out.CommitRepository;
import com.gastrogit.versioning.domain.exception.CommitNotFoundException;
import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.domain.model.CommitHash;
import com.gastrogit.versioning.infrastructure.out.persistence.json.RecipeSnapshotJsonCodec;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class CommitPersistenceAdapter implements CommitRepository {

    private static final Logger log = LoggerFactory.getLogger(CommitPersistenceAdapter.class);

    private final JdbcClient jdbc;
    private final RecipeSnapshotJsonCodec jsonCodec;

    public CommitPersistenceAdapter(JdbcClient jdbc, RecipeSnapshotJsonCodec jsonCodec) {
        this.jdbc = jdbc;
        this.jsonCodec = jsonCodec;
    }

    @Override
    public Commit saveRoot(Commit rootCommit) {
        String treePath = LtreePathHelper.toLabel(rootCommit.getId());
        String snapshotJson = jsonCodec.toJson(rootCommit.getSnapshot());

        try {
            jdbc.sql("""
                    INSERT INTO commits (id, repo_id, author_id, parent_id, merge_parent_id, commit_hash, message, tree_path, snapshot, created_at)
                    VALUES (:id, :repoId, :authorId, NULL, NULL, :commitHash, :message, :treePath::ltree, :snapshot::jsonb, :createdAt)
                    """)
                    .param("id", rootCommit.getId())
                    .param("repoId", rootCommit.getRecipeId())
                    .param("authorId", rootCommit.getAuthorId())
                    .param("commitHash", rootCommit.getHash().getValue())
                    .param("message", rootCommit.getMessage())
                    .param("treePath", treePath)
                    .param("snapshot", snapshotJson)
                    .param("createdAt", OffsetDateTime.ofInstant(rootCommit.getCreatedAt(), ZoneOffset.UTC))
                    .update();

            return rootCommit;
        } catch (DataIntegrityViolationException ex) {
            log.error(
                    "Failed to save root commit due to data integrity violation (commitId={}, recipeId={}, hash='{}')",
                    rootCommit.getId(),
                    rootCommit.getRecipeId(),
                    rootCommit.getHash().getValue(),
                    ex);
            throw ex;
        }
    }

    @Override
    public Commit saveChild(Commit childCommit) {
        String parentTreePath = jdbc.sql(
                        "SELECT tree_path::text FROM commits WHERE id = :parentId AND repo_id = :repoId")
                .param("parentId", childCommit.getParentId())
                .param("repoId", childCommit.getRecipeId())
                .query(String.class)
                .optional()
                .orElseThrow(() -> {
                    log.error(
                            "Parent commit {} not found in recipe {} when saving child commit {}",
                            childCommit.getParentId(),
                            childCommit.getRecipeId(),
                            childCommit.getId());
                    return new CommitNotFoundException("Parent commit " + childCommit.getParentId() + " not found");
                });

        String childTreePath = LtreePathHelper.childPath(parentTreePath, childCommit.getId());
        String snapshotJson = jsonCodec.toJson(childCommit.getSnapshot());

        try {
            jdbc.sql("""
                    INSERT INTO commits (id, repo_id, author_id, parent_id, merge_parent_id, commit_hash, message, tree_path, snapshot, created_at)
                    VALUES (:id, :repoId, :authorId, :parentId, NULL, :commitHash, :message, :treePath::ltree, :snapshot::jsonb, :createdAt)
                    """)
                    .param("id", childCommit.getId())
                    .param("repoId", childCommit.getRecipeId())
                    .param("authorId", childCommit.getAuthorId())
                    .param("parentId", childCommit.getParentId())
                    .param("commitHash", childCommit.getHash().getValue())
                    .param("message", childCommit.getMessage())
                    .param("treePath", childTreePath)
                    .param("snapshot", snapshotJson)
                    .param("createdAt", OffsetDateTime.ofInstant(childCommit.getCreatedAt(), ZoneOffset.UTC))
                    .update();

            return childCommit;
        } catch (DataIntegrityViolationException ex) {
            log.error(
                    "Failed to save child commit due to data integrity violation (commitId={}, recipeId={}, parentId={}, hash='{}')",
                    childCommit.getId(),
                    childCommit.getRecipeId(),
                    childCommit.getParentId(),
                    childCommit.getHash().getValue(),
                    ex);
            throw ex;
        }
    }

    @Override
    public Commit saveMerge(Commit mergeCommit) {
        String parentTreePath = jdbc.sql(
                        "SELECT tree_path::text FROM commits WHERE id = :parentId AND repo_id = :repoId")
                .param("parentId", mergeCommit.getParentId())
                .param("repoId", mergeCommit.getRecipeId())
                .query(String.class)
                .optional()
                .orElseThrow(() -> {
                    log.error(
                            "Parent commit {} not found in recipe {} when saving merge commit {}",
                            mergeCommit.getParentId(),
                            mergeCommit.getRecipeId(),
                            mergeCommit.getId());
                    return new CommitNotFoundException("Parent commit " + mergeCommit.getParentId() + " not found");
                });

        String childTreePath = LtreePathHelper.childPath(parentTreePath, mergeCommit.getId());
        String snapshotJson = jsonCodec.toJson(mergeCommit.getSnapshot());

        try {
            jdbc.sql("""
                    INSERT INTO commits (id, repo_id, author_id, parent_id, merge_parent_id, commit_hash, message, tree_path, snapshot, created_at)
                    VALUES (:id, :repoId, :authorId, :parentId, :mergeParentId, :commitHash, :message, :treePath::ltree, :snapshot::jsonb, :createdAt)
                    """)
                    .param("id", mergeCommit.getId())
                    .param("repoId", mergeCommit.getRecipeId())
                    .param("authorId", mergeCommit.getAuthorId())
                    .param("parentId", mergeCommit.getParentId())
                    .param("mergeParentId", mergeCommit.getMergeParentId())
                    .param("commitHash", mergeCommit.getHash().getValue())
                    .param("message", mergeCommit.getMessage())
                    .param("treePath", childTreePath)
                    .param("snapshot", snapshotJson)
                    .param("createdAt", OffsetDateTime.ofInstant(mergeCommit.getCreatedAt(), ZoneOffset.UTC))
                    .update();

            return mergeCommit;
        } catch (DataIntegrityViolationException ex) {
            log.error(
                    "Failed to save merge commit due to data integrity violation (commitId={}, recipeId={}, parentId={}, mergeParentId={}, hash='{}')",
                    mergeCommit.getId(),
                    mergeCommit.getRecipeId(),
                    mergeCommit.getParentId(),
                    mergeCommit.getMergeParentId(),
                    mergeCommit.getHash().getValue(),
                    ex);
            throw ex;
        }
    }

    @Override
    public Optional<Commit> findById(UUID id) {
        return jdbc.sql("""
                SELECT id, repo_id, author_id, parent_id, merge_parent_id, commit_hash, message, snapshot::text AS snapshot_json, created_at
                FROM commits
                WHERE id = :id
                """).param("id", id).query(this::mapCommit).optional();
    }

    @Override
    public Optional<Commit> findByRecipeIdAndHash(UUID recipeId, CommitHash hash) {
        return jdbc.sql("""
                SELECT id, repo_id, author_id, parent_id, merge_parent_id, commit_hash, message, snapshot::text AS snapshot_json, created_at
                FROM commits
                WHERE repo_id = :recipeId AND commit_hash = :hash
                """)
                .param("recipeId", recipeId)
                .param("hash", hash.getValue())
                .query(this::mapCommit)
                .optional();
    }

    @Override
    public List<Commit> findAllByRecipeId(UUID recipeId) {
        return jdbc.sql("""
                SELECT id, repo_id, author_id, parent_id, merge_parent_id, commit_hash, message, snapshot::text AS snapshot_json, created_at
                FROM commits
                WHERE repo_id = :recipeId
                ORDER BY created_at ASC
                """).param("recipeId", recipeId).query(this::mapCommit).list();
    }

    @Override
    public List<Commit> findFirstParentHistory(UUID recipeId, UUID headCommitId, int offset, int limit) {
        return jdbc.sql("""
                SELECT id, repo_id, author_id, parent_id, merge_parent_id, commit_hash, message, snapshot::text AS snapshot_json, created_at
                FROM commits
                WHERE repo_id = :recipeId
                  AND tree_path @> (SELECT tree_path FROM commits WHERE id = :headCommitId AND repo_id = :recipeId)
                ORDER BY nlevel(tree_path) DESC
                OFFSET :offset LIMIT :limit
                """)
                .param("recipeId", recipeId)
                .param("headCommitId", headCommitId)
                .param("offset", offset)
                .param("limit", limit)
                .query(this::mapCommit)
                .list();
    }

    @Override
    public Map<UUID, MediaRef> findDefaultBranchHeadCoverPhotos(Collection<UUID> recipeIds) {
        if (recipeIds == null || recipeIds.isEmpty()) {
            return Map.of();
        }
        List<Map.Entry<UUID, MediaRef>> rows = jdbc.sql("""
                SELECT r.id AS recipe_id, (c.snapshot -> 'coverPhoto')::text AS cover_photo_json
                FROM repositories r
                JOIN branches b ON b.id = r.default_branch_id
                JOIN commits c ON c.id = b.head_commit_id
                WHERE r.id IN (:recipeIds)
                  AND c.snapshot ? 'coverPhoto'
                  AND c.snapshot -> 'coverPhoto' IS NOT NULL
                  AND jsonb_typeof(c.snapshot -> 'coverPhoto') = 'object'
                """)
                .param("recipeIds", recipeIds)
                .query((rs, rowNum) -> {
                    UUID recipeId = rs.getObject("recipe_id", UUID.class);
                    String coverPhotoJson = rs.getString("cover_photo_json");
                    MediaRef coverPhoto = coverPhotoJson != null && !coverPhotoJson.isBlank()
                            ? jsonCodec.mediaRefFromJson(coverPhotoJson)
                            : null;
                    return coverPhoto != null ? Map.entry(recipeId, coverPhoto) : null;
                })
                .list();

        Map<UUID, MediaRef> coverPhotos = new HashMap<>();
        for (Map.Entry<UUID, MediaRef> row : rows) {
            if (row != null && row.getKey() != null && row.getValue() != null) {
                coverPhotos.put(row.getKey(), row.getValue());
            }
        }
        return coverPhotos;
    }

    private Commit mapCommit(ResultSet rs, int rowNum) throws SQLException {
        UUID id = rs.getObject("id", UUID.class);
        UUID repoId = rs.getObject("repo_id", UUID.class);
        UUID authorId = rs.getObject("author_id", UUID.class);
        UUID parentId = rs.getObject("parent_id", UUID.class);
        UUID mergeParentId = rs.getObject("merge_parent_id", UUID.class);
        String commitHash = rs.getString("commit_hash");
        String message = rs.getString("message");
        String snapshotJson = rs.getString("snapshot_json");
        Instant createdAt = rs.getTimestamp("created_at").toInstant();

        RecipeSnapshot snapshot = jsonCodec.fromJson(snapshotJson);
        CommitHash hash = CommitHash.of(commitHash);

        return Commit.builder()
                .id(id)
                .recipeId(repoId)
                .authorId(authorId)
                .parentId(parentId)
                .mergeParentId(mergeParentId)
                .hash(hash)
                .message(message)
                .snapshot(snapshot)
                .createdAt(createdAt)
                .build();
    }
}
