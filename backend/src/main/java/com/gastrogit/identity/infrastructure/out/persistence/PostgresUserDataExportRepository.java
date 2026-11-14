package com.gastrogit.identity.infrastructure.out.persistence;

import com.gastrogit.identity.application.port.out.UserDataExportRepository;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedBranchData;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedCommitData;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedRecipeData;
import java.util.List;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class PostgresUserDataExportRepository implements UserDataExportRepository {

    private final JdbcClient jdbcClient;

    public PostgresUserDataExportRepository(JdbcClient jdbcClient) {
        this.jdbcClient = jdbcClient;
    }

    @Override
    public List<ExportedRecipeData> findExportedRecipesByOwnerId(UUID ownerId) {
        String recipesSql = """
                SELECT id, name, slug, description, visibility, created_at
                FROM repositories
                WHERE owner_id = :ownerId
                ORDER BY created_at ASC, id ASC
                """;

        return jdbcClient
                .sql(recipesSql)
                .param("ownerId", ownerId)
                .query((rs, rowNum) -> {
                    UUID repoId = rs.getObject("id", UUID.class);
                    List<ExportedBranchData> branches = findBranches(repoId);
                    List<ExportedCommitData> commits = findCommits(repoId);
                    return new ExportedRecipeData(
                            repoId,
                            rs.getString("name"),
                            rs.getString("slug"),
                            rs.getString("description"),
                            rs.getString("visibility"),
                            rs.getTimestamp("created_at").toInstant(),
                            branches,
                            commits);
                })
                .list();
    }

    private List<ExportedBranchData> findBranches(UUID repoId) {
        String branchesSql = """
                SELECT name, head_commit_id, created_at
                FROM branches
                WHERE repo_id = :repoId
                ORDER BY created_at ASC, name ASC
                """;
        return jdbcClient
                .sql(branchesSql)
                .param("repoId", repoId)
                .query((rs, rowNum) -> new ExportedBranchData(
                        rs.getString("name"),
                        rs.getObject("head_commit_id", UUID.class),
                        rs.getTimestamp("created_at").toInstant()))
                .list();
    }

    private List<ExportedCommitData> findCommits(UUID repoId) {
        String commitsSql = """
                SELECT id, commit_hash, parent_id, merge_parent_id, message, snapshot::text AS snapshot_json, created_at
                FROM commits
                WHERE repo_id = :repoId
                ORDER BY created_at ASC, id ASC
                """;
        return jdbcClient
                .sql(commitsSql)
                .param("repoId", repoId)
                .query((rs, rowNum) -> new ExportedCommitData(
                        rs.getObject("id", UUID.class),
                        rs.getString("commit_hash"),
                        rs.getObject("parent_id", UUID.class),
                        rs.getObject("merge_parent_id", UUID.class),
                        rs.getString("message"),
                        rs.getString("snapshot_json"),
                        rs.getTimestamp("created_at").toInstant()))
                .list();
    }
}
