# Task 06 — Commit (`versioning` domain)

- **Phase:** Phase 1 — Pure Domain Core
- **Module:** `com.gastrogit.versioning.domain`
- **Decision Record:** [ADR-011](../../decisions/011-commit-model-and-merkle-hashing.md), [ADR-009](../../decisions/009-recipe-snapshot-and-metadata.md), [ADR-004](../../decisions/004-domain-model-style-lombok.md)
- **Depends On:** [Task 04 — Recipe Snapshot & Metadata](04-recipe-snapshot-and-metadata.md), [Task 05 — Recipe (Repository)](05-recipe-repository.md)
- **Suggested Branch:** `feat/versioning-commit`

---

## 1. Objective

Implement `CommitHash` and `Commit` in `com.gastrogit.versioning.domain`, providing Merkle DAG SHA-256 hash computation (`snapshot + parentHash + mergeParentHash`), parent lineage invariants, no-op child commit rejection, and unit tests.

---

## 2. Architectural Constraints

1. **Pure Java + Lombok only:** Only `java..`, `lombok..`, and `com.gastrogit..domain..` imports are permitted (`HexagonalArchitectureTest`).
2. **Domain model style ([ADR-004](../../decisions/004-domain-model-style-lombok.md)):** Use Lombok `@Value` and `@Builder(toBuilder = true)` with explicit constructor validation.
3. **Formatting & static analysis:** Must pass `Spotless` (`palantir-java-format`) and `Error Prone`.

---

## 3. Package & File Structure to Create

```text
backend/src/main/java/com/gastrogit/versioning/domain/
├── exception/
│   └── InvalidCommitException.java
└── model/
    ├── CommitHash.java
    └── Commit.java

backend/src/test/java/com/gastrogit/versioning/domain/model/
├── CommitHashTest.java
└── CommitTest.java
```

---

## 4. Detailed Component Specifications

### 4.1 `InvalidCommitException` (`com.gastrogit.versioning.domain.exception`)

- Extends `RuntimeException`.
- Constructors: `public InvalidCommitException(String message)` and `public InvalidCommitException(String message, Throwable cause)`.
- Thrown whenever any invariant of `CommitHash` or `Commit` is violated.

---

### 4.2 `CommitHash` (`com.gastrogit.versioning.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Field:**
  - `String value`
- **Constants:**
  - `public static final int HASH_LENGTH = 64;`
  - `public static final int SHORT_HASH_LENGTH = 8;`
  - Regex pattern: `^[0-9a-f]{64}$`
- **Constructor invariants (custom `@Builder` constructor):**
  1. `value` must not be `null` or blank; otherwise throw `InvalidCommitException("CommitHash must not be null or blank")`.
  2. Trim and lowercase (`Locale.ROOT`): `String normalized = value.trim().toLowerCase(Locale.ROOT);`
  3. Validate `normalized` matches `^[0-9a-f]{64}$`; otherwise throw `InvalidCommitException("CommitHash must be a 64-character hexadecimal SHA-256 string, got: " + value)`.
  4. Assign `this.value = normalized`.
- **Methods:**
  - `public String shortHash()` → returns `value.substring(0, SHORT_HASH_LENGTH)` (8 chars).
  - `public static CommitHash of(String value)` → `new CommitHash(value)`.
  - `public static CommitHash calculate(RecipeSnapshot snapshot, CommitHash parentHash, CommitHash mergeParentHash)`:
    - If `snapshot == null`, throw `InvalidCommitException("Snapshot must not be null when calculating CommitHash")`.
    - If `parentHash == null && mergeParentHash != null`, throw `InvalidCommitException("Cannot calculate CommitHash with mergeParentHash when parentHash is null")`.
    - Build canonical hash input:
      ```java
      String payload = "v1\n"
              + "PARENT|" + (parentHash != null ? parentHash.getValue() : "") + "\n"
              + "MERGE_PARENT|" + (mergeParentHash != null ? mergeParentHash.getValue() : "") + "\n"
              + "SNAPSHOT|" + snapshot.calculateHash();
      ```
    - Compute SHA-256 of `payload.getBytes(StandardCharsets.UTF_8)` using `MessageDigest.getInstance("SHA-256")` and return `CommitHash.of(HexFormat.of().formatHex(digest))`.

---

### 4.3 `Commit` (`com.gastrogit.versioning.domain.model`)

- Annotated with `@Value` and `@Builder(toBuilder = true)`.
- **Fields:**
  - `UUID id`
  - `UUID recipeId`
  - `UUID authorId`
  - `UUID parentId` (nullable)
  - `UUID mergeParentId` (nullable)
  - `CommitHash hash`
  - `String message`
  - `RecipeSnapshot snapshot`
  - `Instant createdAt`
- **Constants:**
  - `public static final int MAX_MESSAGE_LENGTH = 500;`
- **Constructor invariants (custom `@Builder` constructor):**
  1. `id` must not be `null`; otherwise throw `InvalidCommitException("Commit id must not be null")`.
  2. `recipeId` must not be `null`; otherwise throw `InvalidCommitException("Commit recipeId must not be null")`.
  3. `authorId` must not be `null`; otherwise throw `InvalidCommitException("Commit authorId must not be null")`.
  4. `hash` must not be `null`; otherwise throw `InvalidCommitException("Commit hash must not be null")`.
  5. `snapshot` must not be `null`; otherwise throw `InvalidCommitException("Commit snapshot must not be null")`.
  6. `createdAt` must not be `null`; otherwise throw `InvalidCommitException("Commit createdAt must not be null")`.
  7. **`message` validation & normalisation:**
     - `message` must not be `null` or blank; otherwise throw `InvalidCommitException("Commit message must not be null or blank")`.
     - Trim and collapse internal whitespace: `String normMessage = message.trim().replaceAll("\\s+", " ");`
     - If `normMessage.length() > MAX_MESSAGE_LENGTH`, throw `InvalidCommitException("Commit message must not exceed 500 characters")`.
  8. **Parent lineage validation:**
     - If `parentId == null && mergeParentId != null`, throw `InvalidCommitException("Root commit cannot have a mergeParentId")`.
     - If `parentId != null && parentId.equals(id)`, throw `InvalidCommitException("Commit cannot be its own parent")`.
     - If `mergeParentId != null && mergeParentId.equals(id)`, throw `InvalidCommitException("Commit cannot be its own merge parent")`.
     - If `parentId != null && mergeParentId != null && parentId.equals(mergeParentId)`, throw `InvalidCommitException("Commit parentId and mergeParentId must be distinct")`.
- **Instance methods:**
  - `public boolean isRoot()` → returns `parentId == null`.
  - `public boolean isMergeCommit()` → returns `mergeParentId != null`.
- **Static factory methods:**
  1. `public static Commit createRoot(UUID id, UUID recipeId, UUID authorId, String message, RecipeSnapshot snapshot, Instant createdAt)`:
     - Validates `snapshot != null` (or lets `CommitHash.calculate` validate it) and computes `CommitHash hash = CommitHash.calculate(snapshot, null, null)`.
     - Returns `Commit.builder().id(id).recipeId(recipeId).authorId(authorId).parentId(null).mergeParentId(null).hash(hash).message(message).snapshot(snapshot).createdAt(createdAt).build()`.
  2. `public static Commit createChild(UUID id, UUID recipeId, UUID authorId, Commit parentCommit, String message, RecipeSnapshot snapshot, Instant createdAt)`:
     - If `parentCommit == null`, throw `InvalidCommitException("Parent commit must not be null for child commit")`.
     - If `snapshot == null`, throw `InvalidCommitException("Commit snapshot must not be null")`.
     - If `!parentCommit.getRecipeId().equals(recipeId)`, throw `InvalidCommitException("Parent commit belongs to a different recipe")`.
     - **No-op guard:** If `parentCommit.getSnapshot().calculateHash().equals(snapshot.calculateHash())`, throw `InvalidCommitException("Cannot create a child commit with an unchanged recipe snapshot")`.
     - Computes `CommitHash hash = CommitHash.calculate(snapshot, parentCommit.getHash(), null)`.
     - Returns `Commit.builder().id(id).recipeId(recipeId).authorId(authorId).parentId(parentCommit.getId()).mergeParentId(null).hash(hash).message(message).snapshot(snapshot).createdAt(createdAt).build()`.
  3. `public static Commit createMerge(UUID id, UUID recipeId, UUID authorId, Commit parentCommit, Commit mergeParentCommit, String message, RecipeSnapshot snapshot, Instant createdAt)`:
     - If `parentCommit == null || mergeParentCommit == null`, throw `InvalidCommitException("Both parentCommit and mergeParentCommit are required for a merge commit")`.
     - If `snapshot == null`, throw `InvalidCommitException("Commit snapshot must not be null")`.
     - If `!parentCommit.getRecipeId().equals(recipeId) || !mergeParentCommit.getRecipeId().equals(recipeId)`, throw `InvalidCommitException("Both parent commits must belong to the same recipe")`.
     - Computes `CommitHash hash = CommitHash.calculate(snapshot, parentCommit.getHash(), mergeParentCommit.getHash())`.
     - Returns `Commit.builder().id(id).recipeId(recipeId).authorId(authorId).parentId(parentCommit.getId()).mergeParentId(mergeParentCommit.getId()).hash(hash).message(message).snapshot(snapshot).createdAt(createdAt).build()`.

---

## 5. Required Unit Test Scenarios

### `CommitHashTest`
1. Accepts valid 64-char hex strings (normalising uppercase hex to lowercase) and returns the first 8 chars via `shortHash()`.
2. Rejects `null`, blank, 63-char, 65-char, or non-hex strings (`"g..."`) with `InvalidCommitException`.
3. `CommitHash.calculate` produces distinct hashes for root vs child vs merge commits even with the same snapshot, and throws `InvalidCommitException` if `snapshot == null` or if `parentHash == null && mergeParentHash != null`.

### `CommitTest`
1. **Carbonara root & child commits:**
   - Root commit `c1` (`100 g` Guanciale): `isRoot() == true`, `isMergeCommit() == false`, `parentId == null`.
   - Child commit `c2` (`150 g` Guanciale, parent `c1`): `isRoot() == false`, `isMergeCommit() == false`, `parentId.equals(c1.getId())`, and `c2.getHash()` differs from `c1.getHash()`.
2. **Merge commit creation:**
   - Merge commit `c3` from `c2` (`main`) and `cExp` (`exp/more-pepper`): `isRoot() == false`, `isMergeCommit() == true`, `parentId.equals(c2.getId())`, `mergeParentId.equals(cExp.getId())`.
   - Merge commit is allowed to have a snapshot equal to one of its parents (e.g. "ours" resolution).
3. **No-op child commit rejection:**
   - Calling `Commit.createChild(..., c1, "Same recipe", c1.getSnapshot(), ...)` throws `InvalidCommitException`.
4. **Lineage & invariant violations (must throw `InvalidCommitException`):**
   - `parentCommit` from a different `recipeId` in `createChild` or `createMerge`.
   - Root commit built with `parentId = null` and `mergeParentId != null`.
   - Self-parent (`parentId.equals(id)` or `mergeParentId.equals(id)`).
   - Duplicate parents (`parentId.equals(mergeParentId)`).
   - Missing required fields (`id`, `recipeId`, `authorId`, `hash`, `snapshot`, `createdAt`, `message`) or `message` > 500 chars.

---

## 6. Verification Checklist

Run from the repository root:

```powershell
mvn -f backend/pom.xml spotless:apply test
```

- [ ] All unit tests in `CommitHashTest` and `CommitTest` pass.
- [ ] `HexagonalArchitectureTest` passes.
- [ ] Zero Error Prone warnings and Spotless check is clean.
