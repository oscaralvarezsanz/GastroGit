package com.gastrogit.versioning.domain.model;

import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.versioning.domain.exception.InvalidCommitException;
import java.time.Instant;
import java.util.UUID;
import java.util.regex.Pattern;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class Commit {

    public static final int MAX_MESSAGE_LENGTH = 500;

    private static final Pattern WHITESPACE = Pattern.compile("\\s+");

    UUID id;
    UUID recipeId;
    UUID authorId;
    UUID parentId;
    UUID mergeParentId;
    CommitHash hash;
    String message;
    RecipeSnapshot snapshot;
    Instant createdAt;

    public Commit(
            UUID id,
            UUID recipeId,
            UUID authorId,
            UUID parentId,
            UUID mergeParentId,
            CommitHash hash,
            String message,
            RecipeSnapshot snapshot,
            Instant createdAt) {
        if (id == null) {
            throw new InvalidCommitException("Commit id must not be null");
        }
        if (recipeId == null) {
            throw new InvalidCommitException("Commit recipeId must not be null");
        }
        if (authorId == null) {
            throw new InvalidCommitException("Commit authorId must not be null");
        }
        if (hash == null) {
            throw new InvalidCommitException("Commit hash must not be null");
        }
        if (snapshot == null) {
            throw new InvalidCommitException("Commit snapshot must not be null");
        }
        if (createdAt == null) {
            throw new InvalidCommitException("Commit createdAt must not be null");
        }
        if (message == null || message.isBlank()) {
            throw new InvalidCommitException("Commit message must not be null or blank");
        }

        String normMessage = WHITESPACE.matcher(message.trim()).replaceAll(" ");
        if (normMessage.length() > MAX_MESSAGE_LENGTH) {
            throw new InvalidCommitException("Commit message must not exceed 500 characters");
        }

        if (parentId == null && mergeParentId != null) {
            throw new InvalidCommitException("Root commit cannot have a mergeParentId");
        }
        if (parentId != null && parentId.equals(id)) {
            throw new InvalidCommitException("Commit cannot be its own parent");
        }
        if (mergeParentId != null && mergeParentId.equals(id)) {
            throw new InvalidCommitException("Commit cannot be its own merge parent");
        }
        if (parentId != null && mergeParentId != null && parentId.equals(mergeParentId)) {
            throw new InvalidCommitException("Commit parentId and mergeParentId must be distinct");
        }

        this.id = id;
        this.recipeId = recipeId;
        this.authorId = authorId;
        this.parentId = parentId;
        this.mergeParentId = mergeParentId;
        this.hash = hash;
        this.message = normMessage;
        this.snapshot = snapshot;
        this.createdAt = createdAt;
    }

    public boolean isRoot() {
        return parentId == null;
    }

    public boolean isMergeCommit() {
        return mergeParentId != null;
    }

    public static Commit createRoot(
            UUID id, UUID recipeId, UUID authorId, String message, RecipeSnapshot snapshot, Instant createdAt) {
        if (snapshot == null) {
            throw new InvalidCommitException("Commit snapshot must not be null");
        }
        CommitHash hash = CommitHash.calculate(snapshot, null, null);
        return Commit.builder()
                .id(id)
                .recipeId(recipeId)
                .authorId(authorId)
                .parentId(null)
                .mergeParentId(null)
                .hash(hash)
                .message(message)
                .snapshot(snapshot)
                .createdAt(createdAt)
                .build();
    }

    public static Commit createChild(
            UUID id,
            UUID recipeId,
            UUID authorId,
            Commit parentCommit,
            String message,
            RecipeSnapshot snapshot,
            Instant createdAt) {
        if (parentCommit == null) {
            throw new InvalidCommitException("Parent commit must not be null for child commit");
        }
        if (snapshot == null) {
            throw new InvalidCommitException("Commit snapshot must not be null");
        }
        if (!parentCommit.getRecipeId().equals(recipeId)) {
            throw new InvalidCommitException("Parent commit belongs to a different recipe");
        }
        if (parentCommit.getSnapshot().calculateHash().equals(snapshot.calculateHash())) {
            throw new InvalidCommitException("Cannot create a child commit with an unchanged recipe snapshot");
        }
        CommitHash hash = CommitHash.calculate(snapshot, parentCommit.getHash(), null);
        return Commit.builder()
                .id(id)
                .recipeId(recipeId)
                .authorId(authorId)
                .parentId(parentCommit.getId())
                .mergeParentId(null)
                .hash(hash)
                .message(message)
                .snapshot(snapshot)
                .createdAt(createdAt)
                .build();
    }

    public static Commit createMerge(
            UUID id,
            UUID recipeId,
            UUID authorId,
            Commit parentCommit,
            Commit mergeParentCommit,
            String message,
            RecipeSnapshot snapshot,
            Instant createdAt) {
        if (parentCommit == null || mergeParentCommit == null) {
            throw new InvalidCommitException("Both parentCommit and mergeParentCommit are required for a merge commit");
        }
        if (snapshot == null) {
            throw new InvalidCommitException("Commit snapshot must not be null");
        }
        if (!parentCommit.getRecipeId().equals(recipeId)
                || !mergeParentCommit.getRecipeId().equals(recipeId)) {
            throw new InvalidCommitException("Both parent commits must belong to the same recipe");
        }
        if (parentCommit.getId().equals(mergeParentCommit.getId())) {
            throw new InvalidCommitException("Commit parentId and mergeParentId must be distinct");
        }
        CommitHash hash = CommitHash.calculate(snapshot, parentCommit.getHash(), mergeParentCommit.getHash());
        return Commit.builder()
                .id(id)
                .recipeId(recipeId)
                .authorId(authorId)
                .parentId(parentCommit.getId())
                .mergeParentId(mergeParentCommit.getId())
                .hash(hash)
                .message(message)
                .snapshot(snapshot)
                .createdAt(createdAt)
                .build();
    }
}
