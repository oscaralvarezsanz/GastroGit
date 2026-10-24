package com.gastrogit;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.simple.JdbcClient;

@SpringBootTest
@Import(TestcontainersConfiguration.class)
class MvpSchemaMigrationIT {

    @Autowired
    private JdbcClient jdbc;

    @Test
    @DisplayName("Scenario 1: Flyway applies V1 and V2 cleanly and tables exist")
    void flywayAppliesV1AndV2Cleanly() {
        Integer usersCount =
                jdbc.sql("SELECT COUNT(*) FROM users").query(Integer.class).single();
        Integer tokensCount = jdbc.sql("SELECT COUNT(*) FROM refresh_tokens")
                .query(Integer.class)
                .single();
        Integer reposCount = jdbc.sql("SELECT COUNT(*) FROM repositories")
                .query(Integer.class)
                .single();
        Integer commitsCount =
                jdbc.sql("SELECT COUNT(*) FROM commits").query(Integer.class).single();
        Integer branchesCount =
                jdbc.sql("SELECT COUNT(*) FROM branches").query(Integer.class).single();

        assertThat(usersCount).isNotNull();
        assertThat(tokensCount).isNotNull();
        assertThat(reposCount).isNotNull();
        assertThat(commitsCount).isNotNull();
        assertThat(branchesCount).isNotNull();
    }

    @Test
    @DisplayName("Scenario 2: Atomic recipe + root commit + main branch insertion succeeds")
    void atomicRecipeWithRootCommitAndMainBranchInsertion() {
        UUID userId = UUID.randomUUID();
        UUID repoId = UUID.randomUUID();
        UUID rootCommitId = UUID.randomUUID();
        UUID branchId = UUID.randomUUID();

        insertUser(userId, "chef-alice", "Alice Chef", "alice@example.com");
        insertRepository(repoId, userId, "Alice Carbonara", "alice-carbonara", "PUBLIC");
        insertCommit(
                rootCommitId,
                repoId,
                userId,
                null,
                null,
                "a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90",
                "Root commit",
                "c_1111",
                "{\"title\": \"Alice Carbonara\"}");
        insertBranch(branchId, repoId, "main", rootCommitId);

        jdbc.sql("UPDATE repositories SET default_branch_id = :branchId WHERE id = :repoId")
                .param("branchId", branchId)
                .param("repoId", repoId)
                .update();

        UUID fetchedDefaultBranchId = jdbc.sql("SELECT default_branch_id FROM repositories WHERE id = :repoId")
                .param("repoId", repoId)
                .query(UUID.class)
                .single();

        assertThat(fetchedDefaultBranchId).isEqualTo(branchId);
    }

    @Test
    @DisplayName("Scenario 3: Content-addressed uniqueness (uq_commits_repo_hash)")
    void contentAddressedUniquenessWithinSameRepoAndAcrossRepos() {
        UUID userId = UUID.randomUUID();
        UUID repo1Id = UUID.randomUUID();
        UUID repo2Id = UUID.randomUUID();
        UUID commit1Id = UUID.randomUUID();
        UUID commit2Id = UUID.randomUUID();
        UUID commit3Id = UUID.randomUUID();
        String identicalHash = "1111222233334444555566667777888899990000aaaabbbbccccddddeeeeffff";

        insertUser(userId, "chef-bob", "Bob Chef", "bob@example.com");
        insertRepository(repo1Id, userId, "Bob Recipe 1", "bob-recipe-1", "PUBLIC");
        insertRepository(repo2Id, userId, "Bob Recipe 2", "bob-recipe-2", "PUBLIC");

        // Insert in repo1 succeeds
        insertCommit(
                commit1Id,
                repo1Id,
                userId,
                null,
                null,
                identicalHash,
                "Initial recipe",
                "c_bob1",
                "{\"title\": \"Bob Recipe 1\"}");

        // Duplicate commit_hash in the same repo1 fails with DuplicateKeyException
        assertThatThrownBy(() -> insertCommit(
                        commit2Id,
                        repo1Id,
                        userId,
                        null,
                        null,
                        identicalHash,
                        "Duplicate hash in repo1",
                        "c_bob2",
                        "{\"title\": \"Bob Recipe 1 duplicate\"}"))
                .isInstanceOf(DuplicateKeyException.class);

        // Same commit_hash in a different repo2 succeeds
        insertCommit(
                commit3Id,
                repo2Id,
                userId,
                null,
                null,
                identicalHash,
                "Initial recipe in repo2",
                "c_bob3",
                "{\"title\": \"Bob Recipe 2\"}");

        Integer countRepo2Commits = jdbc.sql(
                        "SELECT COUNT(*) FROM commits WHERE repo_id = :repoId AND commit_hash = :hash")
                .param("repoId", repo2Id)
                .param("hash", identicalHash)
                .query(Integer.class)
                .single();

        assertThat(countRepo2Commits).isEqualTo(1);
    }

    @Test
    @DisplayName("Scenario 4: Parent commit protection (ON DELETE RESTRICT)")
    void parentCommitProtectionPreventsOrphaningAndNullParent() {
        UUID userId = UUID.randomUUID();
        UUID repoId = UUID.randomUUID();
        UUID parentCommitId = UUID.randomUUID();
        UUID childCommitId = UUID.randomUUID();
        UUID branchId = UUID.randomUUID();

        insertUser(userId, "chef-clara", "Clara Chef", "clara@example.com");
        insertRepository(repoId, userId, "Clara Recipe", "clara-recipe", "PUBLIC");
        insertCommit(
                parentCommitId,
                repoId,
                userId,
                null,
                null,
                "aaaa1111222233334444555566667777888899990000aaaabbbbccccddddeeee",
                "Parent commit",
                "c_parent",
                "{\"step\": 1}");
        insertCommit(
                childCommitId,
                repoId,
                userId,
                parentCommitId,
                null,
                "bbbb1111222233334444555566667777888899990000aaaabbbbccccddddeeee",
                "Child commit",
                "c_parent.c_child",
                "{\"step\": 2}");
        insertBranch(branchId, repoId, "main", childCommitId);

        // Attempting to delete parent commit while child references it via parent_id fails
        assertThatThrownBy(() -> jdbc.sql("DELETE FROM commits WHERE id = :id")
                        .param("id", parentCommitId)
                        .update())
                .isInstanceOf(DataIntegrityViolationException.class);

        // Attempting to delete child commit while branch references it via head_commit_id fails
        assertThatThrownBy(() -> jdbc.sql("DELETE FROM commits WHERE id = :id")
                        .param("id", childCommitId)
                        .update())
                .isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    @DisplayName("Scenario 5: Account deletion & cross-recipe lineage safety")
    void accountDeletionPreservesForkedRecipeAndCrossAuthoredCommits() {
        UUID userAId = UUID.randomUUID();
        UUID userBId = UUID.randomUUID();
        UUID repoAId = UUID.randomUUID();
        UUID repoBId = UUID.randomUUID();

        UUID c1Id = UUID.randomUUID();
        UUID c2Id = UUID.randomUUID();
        UUID branchAId = UUID.randomUUID();

        UUID b1Id = UUID.randomUUID();
        UUID b2Id = UUID.randomUUID();
        UUID branchBId = UUID.randomUUID();

        insertUser(userAId, "user-a", "User A", "user-a@example.com");
        insertUser(userBId, "user-b", "User B", "user-b@example.com");

        // Recipe A owned by User A with commits c1 -> c2
        insertRepository(repoAId, userAId, "Recipe A", "recipe-a", "PUBLIC");
        insertCommit(
                c1Id,
                repoAId,
                userAId,
                null,
                null,
                "0001000100010001000100010001000100010001000100010001000100010001",
                "c1",
                "c_a1",
                "{\"step\": 1}");
        insertCommit(
                c2Id,
                repoAId,
                userAId,
                c1Id,
                null,
                "0002000200020002000200020002000200020002000200020002000200020002",
                "c2",
                "c_a1.c_a2",
                "{\"step\": 2}");
        insertBranch(branchAId, repoAId, "main", c2Id);
        jdbc.sql("UPDATE repositories SET default_branch_id = :bId WHERE id = :rId")
                .param("bId", branchAId)
                .param("rId", repoAId)
                .update();

        // Recipe B owned by User B, forked from Recipe A
        insertForkedRepository(repoBId, userBId, "Recipe B", "recipe-b", "PUBLIC", repoAId);
        insertCommit(
                b1Id,
                repoBId,
                userBId,
                null,
                null,
                "0003000300030003000300030003000300030003000300030003000300030003",
                "b1",
                "c_b1",
                "{\"step\": 1}");
        // Commit b2 in Recipe B authored by User A with parent b1
        insertCommit(
                b2Id,
                repoBId,
                userAId,
                b1Id,
                null,
                "0004000400040004000400040004000400040004000400040004000400040004",
                "b2 authored by User A",
                "c_b1.c_b2",
                "{\"step\": 2}");
        insertBranch(branchBId, repoBId, "main", b2Id);
        jdbc.sql("UPDATE repositories SET default_branch_id = :bId WHERE id = :rId")
                .param("bId", branchBId)
                .param("rId", repoBId)
                .update();

        // Delete User A
        jdbc.sql("DELETE FROM users WHERE id = :id").param("id", userAId).update();

        // Verify User A and Recipe A are deleted
        Integer userACount = jdbc.sql("SELECT COUNT(*) FROM users WHERE id = :id")
                .param("id", userAId)
                .query(Integer.class)
                .single();
        Integer repoACount = jdbc.sql("SELECT COUNT(*) FROM repositories WHERE id = :id")
                .param("id", repoAId)
                .query(Integer.class)
                .single();
        Integer repoACommits = jdbc.sql("SELECT COUNT(*) FROM commits WHERE repo_id = :id")
                .param("id", repoAId)
                .query(Integer.class)
                .single();
        Integer repoABranches = jdbc.sql("SELECT COUNT(*) FROM branches WHERE repo_id = :id")
                .param("id", repoAId)
                .query(Integer.class)
                .single();

        assertThat(userACount).isEqualTo(0);
        assertThat(repoACount).isEqualTo(0);
        assertThat(repoACommits).isEqualTo(0);
        assertThat(repoABranches).isEqualTo(0);

        // Verify Recipe B survives with forked_from_repo_id set to NULL
        UUID forkedFromRepoId = jdbc.sql("SELECT forked_from_repo_id FROM repositories WHERE id = :id")
                .param("id", repoBId)
                .query(UUID.class)
                .optional()
                .orElse(null);
        assertThat(forkedFromRepoId).isNull();

        // Verify commit b2 survives with author_id = NULL and parent_id = b1Id intact
        UUID b2AuthorId = jdbc.sql("SELECT author_id FROM commits WHERE id = :id")
                .param("id", b2Id)
                .query(UUID.class)
                .optional()
                .orElse(null);
        UUID b2ParentId = jdbc.sql("SELECT parent_id FROM commits WHERE id = :id")
                .param("id", b2Id)
                .query(UUID.class)
                .single();

        assertThat(b2AuthorId).isNull();
        assertThat(b2ParentId).isEqualTo(b1Id);
    }

    private void insertUser(UUID id, String handle, String displayName, String email) {
        jdbc.sql("""
                INSERT INTO users (id, handle, display_name, email, password_hash)
                VALUES (:id, :handle, :displayName, :email, '$2a$10$hashedpasswordstringforuser')
                """)
                .param("id", id)
                .param("handle", handle)
                .param("displayName", displayName)
                .param("email", email)
                .update();
    }

    private void insertRepository(UUID id, UUID ownerId, String name, String slug, String visibility) {
        jdbc.sql("""
                INSERT INTO repositories (id, owner_id, name, slug, description, visibility)
                VALUES (:id, :ownerId, :name, :slug, 'Description', :visibility)
                """)
                .param("id", id)
                .param("ownerId", ownerId)
                .param("name", name)
                .param("slug", slug)
                .param("visibility", visibility)
                .update();
    }

    private void insertForkedRepository(
            UUID id, UUID ownerId, String name, String slug, String visibility, UUID forkedFromRepoId) {
        jdbc.sql("""
                INSERT INTO repositories (id, owner_id, name, slug, description, visibility, forked_from_repo_id)
                VALUES (:id, :ownerId, :name, :slug, 'Description', :visibility, :forkedFromRepoId)
                """)
                .param("id", id)
                .param("ownerId", ownerId)
                .param("name", name)
                .param("slug", slug)
                .param("visibility", visibility)
                .param("forkedFromRepoId", forkedFromRepoId)
                .update();
    }

    private void insertCommit(
            UUID id,
            UUID repoId,
            UUID authorId,
            UUID parentId,
            UUID mergeParentId,
            String commitHash,
            String message,
            String treePath,
            String snapshotJson) {
        jdbc.sql("""
                INSERT INTO commits (id, repo_id, author_id, parent_id, merge_parent_id, commit_hash, message, tree_path, snapshot)
                VALUES (:id, :repoId, :authorId, :parentId, :mergeParentId, :commitHash, :message, :treePath::ltree, :snapshot::jsonb)
                """)
                .param("id", id)
                .param("repoId", repoId)
                .param("authorId", authorId)
                .param("parentId", parentId)
                .param("mergeParentId", mergeParentId)
                .param("commitHash", commitHash)
                .param("message", message)
                .param("treePath", treePath)
                .param("snapshot", snapshotJson)
                .update();
    }

    private void insertBranch(UUID id, UUID repoId, String name, UUID headCommitId) {
        jdbc.sql("""
                INSERT INTO branches (id, repo_id, name, head_commit_id)
                VALUES (:id, :repoId, :name, :headCommitId)
                """)
                .param("id", id)
                .param("repoId", repoId)
                .param("name", name)
                .param("headCommitId", headCommitId)
                .update();
    }
}
