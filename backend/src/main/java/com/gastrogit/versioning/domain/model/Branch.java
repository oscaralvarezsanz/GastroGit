package com.gastrogit.versioning.domain.model;

import com.gastrogit.versioning.domain.exception.InvalidBranchException;
import com.gastrogit.versioning.domain.exception.NonFastForwardException;
import java.time.Instant;
import java.util.UUID;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class Branch {

    UUID id;
    UUID recipeId;
    BranchName name;
    UUID headCommitId;
    Instant createdAt;

    public Branch(UUID id, UUID recipeId, BranchName name, UUID headCommitId, Instant createdAt) {
        if (id == null) {
            throw new InvalidBranchException("Branch id must not be null");
        }
        if (recipeId == null) {
            throw new InvalidBranchException("Branch recipeId must not be null");
        }
        if (name == null) {
            throw new InvalidBranchException("Branch name must not be null");
        }
        if (headCommitId == null) {
            throw new InvalidBranchException("Branch headCommitId must not be null");
        }
        if (createdAt == null) {
            throw new InvalidBranchException("Branch createdAt must not be null");
        }

        this.id = id;
        this.recipeId = recipeId;
        this.name = name;
        this.headCommitId = headCommitId;
        this.createdAt = createdAt;
    }

    public static Branch create(UUID id, UUID recipeId, BranchName name, Commit startCommit, Instant createdAt) {
        if (startCommit == null) {
            throw new InvalidBranchException("Start commit must not be null");
        }
        if (!startCommit.getRecipeId().equals(recipeId)) {
            throw new InvalidBranchException("Start commit belongs to a different recipe");
        }
        return Branch.builder()
                .id(id)
                .recipeId(recipeId)
                .name(name)
                .headCommitId(startCommit.getId())
                .createdAt(createdAt)
                .build();
    }

    public Branch advanceHead(UUID expectedHeadCommitId, Commit newHeadCommit) {
        if (expectedHeadCommitId == null) {
            throw new InvalidBranchException("Expected head commit id must not be null");
        }
        if (newHeadCommit == null) {
            throw new InvalidBranchException("New head commit must not be null");
        }
        if (!newHeadCommit.getRecipeId().equals(this.recipeId)) {
            throw new InvalidBranchException("New head commit belongs to a different recipe");
        }
        if (!this.headCommitId.equals(expectedHeadCommitId)) {
            throw new NonFastForwardException("Branch head has moved: expected " + expectedHeadCommitId
                    + " but current head is " + this.headCommitId);
        }
        if (!this.headCommitId.equals(newHeadCommit.getParentId())) {
            throw new NonFastForwardException("Commit " + newHeadCommit.getId()
                    + " is not a direct fast-forward child of current head " + this.headCommitId);
        }
        return this.toBuilder().headCommitId(newHeadCommit.getId()).build();
    }

    public void ensureCanBeDeleted(Recipe recipe) {
        if (recipe == null) {
            throw new InvalidBranchException("Recipe must not be null");
        }
        if (!recipe.getId().equals(this.recipeId)) {
            throw new InvalidBranchException("Branch does not belong to the given recipe");
        }
        if (this.id.equals(recipe.getDefaultBranchId())) {
            throw new InvalidBranchException("Cannot delete the default branch of a recipe");
        }
    }
}
