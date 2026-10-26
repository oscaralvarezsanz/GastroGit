package com.gastrogit.versioning.infrastructure.out.persistence;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.versioning.domain.exception.DuplicateBranchException;
import com.gastrogit.versioning.domain.exception.NonFastForwardException;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.BranchName;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.simple.JdbcClient;

@ExtendWith(MockitoExtension.class)
class BranchPersistenceAdapterTest {

    @Mock
    private JdbcClient jdbc;

    @Mock
    private JdbcClient.StatementSpec statementSpec;

    @SuppressWarnings("rawtypes")
    @Mock
    private JdbcClient.MappedQuerySpec mappedQuerySpec;

    private BranchPersistenceAdapter adapter;

    private final UUID branchId = UUID.randomUUID();
    private final UUID recipeId = UUID.randomUUID();
    private final UUID commitId = UUID.randomUUID();
    private final Instant createdAt = Instant.parse("2026-10-24T10:00:00Z");

    @BeforeEach
    void setUp() {
        adapter = new BranchPersistenceAdapter(jdbc);
    }

    @Test
    @DisplayName("save executes insert SQL and returns branch")
    void saveExecutesInsertSql() {
        Branch branch = Branch.builder()
                .id(branchId)
                .recipeId(recipeId)
                .name(BranchName.MAIN)
                .headCommitId(commitId)
                .createdAt(createdAt)
                .build();

        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.update()).thenReturn(1);

        Branch saved = adapter.save(branch);

        assertThat(saved).isEqualTo(branch);
        verify(statementSpec).update();
    }

    @Test
    @DisplayName("save translates unique branch name constraint to DuplicateBranchException")
    void saveTranslatesDuplicateBranchException() {
        Branch branch = Branch.builder()
                .id(branchId)
                .recipeId(recipeId)
                .name(BranchName.MAIN)
                .headCommitId(commitId)
                .createdAt(createdAt)
                .build();

        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.update())
                .thenThrow(new DataIntegrityViolationException(
                        "duplicate key value violates unique constraint uq_branches_repo_name"));

        assertThatThrownBy(() -> adapter.save(branch))
                .isInstanceOf(DuplicateBranchException.class)
                .hasMessageContaining("main");
    }

    @Test
    @DisplayName("save rethrows unrelated DataIntegrityViolationException")
    void saveRethrowsUnrelatedDataIntegrityViolation() {
        Branch branch = Branch.builder()
                .id(branchId)
                .recipeId(recipeId)
                .name(BranchName.MAIN)
                .headCommitId(commitId)
                .createdAt(createdAt)
                .build();

        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.update()).thenThrow(new DataIntegrityViolationException("foreign key error"));

        assertThatThrownBy(() -> adapter.save(branch))
                .isInstanceOf(DataIntegrityViolationException.class)
                .hasMessageContaining("foreign key error");
    }

    @Test
    @DisplayName("updateHeadCas returns updated branch when update count is 1")
    void updateHeadCasSucceedsWhenMatch() {
        Branch branch = Branch.builder()
                .id(branchId)
                .recipeId(recipeId)
                .name(BranchName.MAIN)
                .headCommitId(commitId)
                .createdAt(createdAt)
                .build();

        UUID newHeadId = UUID.randomUUID();

        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.update()).thenReturn(1);

        Branch updated = adapter.updateHeadCas(branch, commitId, newHeadId);

        assertThat(updated.getHeadCommitId()).isEqualTo(newHeadId);
    }

    @Test
    @DisplayName("updateHeadCas throws NonFastForwardException when update count is 0")
    void updateHeadCasFailsWhenStale() {
        Branch branch = Branch.builder()
                .id(branchId)
                .recipeId(recipeId)
                .name(BranchName.MAIN)
                .headCommitId(commitId)
                .createdAt(createdAt)
                .build();

        UUID staleHeadId = UUID.randomUUID();
        UUID newHeadId = UUID.randomUUID();

        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.update()).thenReturn(0);

        assertThatThrownBy(() -> adapter.updateHeadCas(branch, staleHeadId, newHeadId))
                .isInstanceOf(NonFastForwardException.class)
                .hasMessageContaining("Branch head has moved");
    }

    @Test
    @DisplayName("deleteById executes delete SQL")
    void deleteByIdExecutesDeleteSql() {
        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.update()).thenReturn(1);

        adapter.deleteById(branchId);

        verify(statementSpec).update();
    }

    @Test
    @DisplayName("findById queries and returns mapped branch")
    @SuppressWarnings("unchecked")
    void findByIdQueries() {
        Branch branch = Branch.builder()
                .id(branchId)
                .recipeId(recipeId)
                .name(BranchName.MAIN)
                .headCommitId(commitId)
                .createdAt(createdAt)
                .build();

        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.query(any(RowMapper.class))).thenReturn(mappedQuerySpec);
        when(mappedQuerySpec.optional()).thenReturn(Optional.of(branch));

        Optional<Branch> result = adapter.findById(branchId);
        assertThat(result).isPresent().contains(branch);
    }

    @Test
    @DisplayName("findByRecipeIdAndName queries and returns mapped branch")
    @SuppressWarnings("unchecked")
    void findByRecipeIdAndNameQueries() {
        Branch branch = Branch.builder()
                .id(branchId)
                .recipeId(recipeId)
                .name(BranchName.MAIN)
                .headCommitId(commitId)
                .createdAt(createdAt)
                .build();

        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.query(any(RowMapper.class))).thenReturn(mappedQuerySpec);
        when(mappedQuerySpec.optional()).thenReturn(Optional.of(branch));

        Optional<Branch> result = adapter.findByRecipeIdAndName(recipeId, BranchName.MAIN);
        assertThat(result).isPresent().contains(branch);
    }

    @Test
    @DisplayName("findAllByRecipeId queries and returns mapped list")
    @SuppressWarnings("unchecked")
    void findAllByRecipeIdQueries() {
        Branch branch = Branch.builder()
                .id(branchId)
                .recipeId(recipeId)
                .name(BranchName.MAIN)
                .headCommitId(commitId)
                .createdAt(createdAt)
                .build();

        when(jdbc.sql(anyString())).thenReturn(statementSpec);
        when(statementSpec.param(anyString(), any())).thenReturn(statementSpec);
        when(statementSpec.query(any(RowMapper.class))).thenReturn(mappedQuerySpec);
        when(mappedQuerySpec.list()).thenReturn(List.of(branch));

        List<Branch> result = adapter.findAllByRecipeId(recipeId);
        assertThat(result).containsExactly(branch);
    }
}
