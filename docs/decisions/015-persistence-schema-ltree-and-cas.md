# ADR-015: PostgreSQL persistence schema, `ltree` path materialisation, and content-addressed commit reuse

- **Status:** Accepted
- **Date:** 2026-10-22
- **Gate:** G1 / G2 / Technical
- **Feature / Phase:** Phase 2 – Feature 3 & 4 (PostgreSQL Schema & Versioning Persistence)

## Context

Phase 1 implemented the pure domain models (`Recipe`, `Commit`, `Branch`, `CommitGraph`, `RecipeSnapshot`). In Phase 2 we map these aggregates to PostgreSQL 17 using Flyway migrations, `ltree`, `JSONB` (GIN), and optimistic concurrency control (Compare-And-Swap on branch heads), while resolving what happens when two commits in the same recipe produce the same content-addressed `CommitHash`.

## Decision

### 1. Relational & Graph Schema (`V2__mvp_schema.sql`)

- **`users` table:**
  - `id UUID PRIMARY KEY`, `handle VARCHAR(30) NOT NULL UNIQUE`, `display_name VARCHAR(80) NOT NULL`, `email VARCHAR(255) UNIQUE`, `password_hash VARCHAR(255) NOT NULL`, `created_at TIMESTAMPTZ NOT NULL`.
- **`refresh_tokens` table:**
  - `id UUID PRIMARY KEY`, `user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE`, `family_id UUID NOT NULL`, `token_hash CHAR(64) NOT NULL UNIQUE`, `expires_at TIMESTAMPTZ NOT NULL`, `created_at TIMESTAMPTZ NOT NULL`, `revoked_at TIMESTAMPTZ`, `replaced_by_token_id UUID`.
- **`repositories` table (maps `Recipe`):**
  - `id UUID PRIMARY KEY`, `owner_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE`, `name VARCHAR(120) NOT NULL`, `slug VARCHAR(100) NOT NULL`, `description VARCHAR(500)`, `visibility VARCHAR(16) NOT NULL`, `default_branch_id UUID`, `forked_from_repo_id UUID REFERENCES repositories(id) ON DELETE SET NULL`, `created_at TIMESTAMPTZ NOT NULL`, `UNIQUE (owner_id, slug)`.
- **`commits` table (maps `Commit`):**
  - `id UUID PRIMARY KEY`, `repo_id UUID NOT NULL REFERENCES repositories(id) ON DELETE CASCADE`, `author_id UUID REFERENCES users(id) ON DELETE SET NULL`, `parent_id UUID REFERENCES commits(id) ON DELETE RESTRICT`, `merge_parent_id UUID REFERENCES commits(id) ON DELETE RESTRICT`, `commit_hash CHAR(64) NOT NULL`, `message VARCHAR(500) NOT NULL`, `tree_path ltree NOT NULL`, `snapshot JSONB NOT NULL`, `created_at TIMESTAMPTZ NOT NULL`, `UNIQUE (repo_id, commit_hash)`.
  - Indexes: `USING GIST (tree_path)`, `USING GIN (snapshot jsonb_path_ops)`, `(repo_id, created_at DESC)`.
- **`branches` table (maps `Branch`):**
  - `id UUID PRIMARY KEY`, `repo_id UUID NOT NULL REFERENCES repositories(id) ON DELETE CASCADE`, `name VARCHAR(50) NOT NULL`, `head_commit_id UUID NOT NULL REFERENCES commits(id) ON DELETE RESTRICT`, `created_at TIMESTAMPTZ NOT NULL`, `UNIQUE (repo_id, name)`.
  - Deferred or post-insert foreign key `repositories.default_branch_id REFERENCES branches(id) ON DELETE SET NULL DEFERRABLE INITIALLY DEFERRED`.

### 2. `ltree` Materialised Path Strategy

- `ltree` labels allow only `[A-Za-z0-9_]` and cannot start with a digit in older Postgres versions unless prefixed.
- Each commit's `ltree` segment is `"c_" + commit.getId().toString().replace("-", "")` (34 alphanumeric/underscore characters, guaranteed unique and `ltree`-safe).
- Root commit `tree_path`: `c_<rootIdNoHyphens>`.
- Child commit `tree_path`: `<parent.tree_path>.c_<childIdNoHyphens>`.
- First-parent ancestry checks and linear history queries use `tree_path @> :descendantPath` backed by the GiST index; full DAG traversal (including `merge_parent_id`) uses `WITH RECURSIVE`.

### 3. Content-Addressed Commit Reuse (`UNIQUE (repo_id, commit_hash)`)

- Because `CommitHash` is computed deterministically from `(parentHash, mergeParentHash, snapshot.calculateHash())` ([ADR-011](011-commit-model-and-merkle-hashing.md)), creating the exact same snapshot change from the same parent commit on another branch yields the identical `commit_hash`.
- When committing on a branch:
  1. Compute the candidate `Commit` (`Commit.createChild(...)`) and its `CommitHash`.
  2. Check `commitRepository.findByRecipeIdAndHash(recipeId, candidate.getHash())`.
  3. If a commit with that hash **already exists** in the recipe, **reuse the existing `Commit` row** (do not insert a duplicate row) and advance the target branch head to the existing commit via Compare-And-Swap (`advanceHead`).
  4. If it does not exist, insert the new `Commit` row and advance the branch head via Compare-And-Swap.

### 4. Compare-And-Swap (CAS) Branch Pointer Updates

- Moving a branch head executes:
  ```sql
  UPDATE branches
  SET head_commit_id = :newHeadCommitId
  WHERE id = :branchId AND head_commit_id = :expectedHeadCommitId
  ```
- If `0` rows are updated, the persistence adapter throws `NonFastForwardException`, which maps to `HTTP 409 Conflict` (`errorCode: "NON_FAST_FORWARD"`).

## Alternatives considered

- **Rejecting duplicate commit hashes with `409 DUPLICATE_COMMIT`:** rejected because in Git, making the identical change on a second branch pointing to the same parent naturally converges to the same commit object.
- **Using `commit_hash` prefix for `ltree` labels:** work-able, but `"c_" + uuidWithoutHyphens` is collision-free and directly maps back to `commits.id`.

## Consequences

- Atomic recipe creation (`Recipe` + root `Commit` + `main` `Branch` in one transaction) satisfies all non-null invariants from Phase 1.
- Parent commits can never be orphaned (`ON DELETE RESTRICT` on `parent_id` and `merge_parent_id`), while deleting an entire recipe cleanly cascades within that recipe.
