package com.gastrogit.versioning.infrastructure.out.persistence;

import com.gastrogit.versioning.application.port.out.BranchRepository;
import com.gastrogit.versioning.domain.exception.DuplicateBranchException;
import com.gastrogit.versioning.domain.exception.NonFastForwardException;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.BranchName;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class BranchPersistenceAdapter implements BranchRepository {

    private final JdbcClient jdbc;

    public BranchPersistenceAdapter(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Branch save(Branch branch) {
        try {
            jdbc.sql("""
                    INSERT INTO branches (id, repo_id, name, head_commit_id, created_at)
                    VALUES (:id, :repoId, :name, :headCommitId, :createdAt)
                    """)
                    .param("id", branch.getId())
                    .param("repoId", branch.getRecipeId())
                    .param("name", branch.getName().getValue())
                    .param("headCommitId", branch.getHeadCommitId())
                    .param("createdAt", OffsetDateTime.ofInstant(branch.getCreatedAt(), ZoneOffset.UTC))
                    .update();
            return branch;
        } catch (DataIntegrityViolationException ex) {
            String msg = ex.getMessage();
            if (msg != null && (msg.contains("uq_branches_repo_name") || msg.contains("branches_repo_id_name_key"))) {
                throw new DuplicateBranchException(
                        "Branch with name '" + branch.getName().getValue() + "' already exists in recipe "
                                + branch.getRecipeId(),
                        ex);
            }
            throw ex;
        }
    }

    @Override
    public Optional<Branch> findById(UUID id) {
        return jdbc.sql("""
                SELECT id, repo_id, name, head_commit_id, created_at
                FROM branches
                WHERE id = :id
                """).param("id", id).query(this::mapBranch).optional();
    }

    @Override
    public Optional<Branch> findByRecipeIdAndName(UUID recipeId, BranchName name) {
        return jdbc.sql("""
                SELECT id, repo_id, name, head_commit_id, created_at
                FROM branches
                WHERE repo_id = :recipeId AND name = :name
                """)
                .param("recipeId", recipeId)
                .param("name", name.getValue())
                .query(this::mapBranch)
                .optional();
    }

    @Override
    public List<Branch> findAllByRecipeId(UUID recipeId) {
        return jdbc.sql("""
                SELECT id, repo_id, name, head_commit_id, created_at
                FROM branches
                WHERE repo_id = :recipeId
                ORDER BY name ASC
                """).param("recipeId", recipeId).query(this::mapBranch).list();
    }

    @Override
    public Branch updateHeadCas(Branch branch, UUID expectedHeadCommitId, UUID newHeadCommitId) {
        int rows = jdbc.sql("""
                UPDATE branches
                SET head_commit_id = :newHeadCommitId
                WHERE id = :branchId AND head_commit_id = :expectedHeadCommitId
                """)
                .param("newHeadCommitId", newHeadCommitId)
                .param("branchId", branch.getId())
                .param("expectedHeadCommitId", expectedHeadCommitId)
                .update();

        if (rows == 0) {
            throw new NonFastForwardException("Branch head has moved: expected " + expectedHeadCommitId
                    + " but current head does not match on branch " + branch.getId());
        }

        return branch.toBuilder().headCommitId(newHeadCommitId).build();
    }

    @Override
    public void deleteById(UUID id) {
        jdbc.sql("DELETE FROM branches WHERE id = :id").param("id", id).update();
    }

    private Branch mapBranch(ResultSet rs, int rowNum) throws SQLException {
        UUID id = rs.getObject("id", UUID.class);
        UUID repoId = rs.getObject("repo_id", UUID.class);
        String name = rs.getString("name");
        UUID headCommitId = rs.getObject("head_commit_id", UUID.class);
        Instant createdAt = rs.getTimestamp("created_at").toInstant();

        return Branch.builder()
                .id(id)
                .recipeId(repoId)
                .name(BranchName.of(name))
                .headCommitId(headCommitId)
                .createdAt(createdAt)
                .build();
    }
}
