package com.gastrogit.identity.domain.model;

import com.gastrogit.identity.domain.exception.InvalidUserException;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class UserDataExport {

    Instant exportedAt;
    User user;
    List<String> blockedHandles;
    List<ExportedRecipeData> recipes;

    public UserDataExport(
            Instant exportedAt, User user, List<String> blockedHandles, List<ExportedRecipeData> recipes) {
        if (exportedAt == null) {
            throw new InvalidUserException("exportedAt must not be null");
        }
        if (user == null) {
            throw new InvalidUserException("user must not be null");
        }
        this.exportedAt = exportedAt;
        this.user = user;
        this.blockedHandles = blockedHandles == null ? List.of() : List.copyOf(blockedHandles);
        this.recipes = recipes == null ? List.of() : List.copyOf(recipes);
    }

    public record ExportedRecipeData(
            UUID id,
            String name,
            String slug,
            String description,
            String visibility,
            Instant createdAt,
            List<ExportedBranchData> branches,
            List<ExportedCommitData> commits) {

        public ExportedRecipeData {
            branches = branches == null ? List.of() : List.copyOf(branches);
            commits = commits == null ? List.of() : List.copyOf(commits);
        }
    }

    public record ExportedBranchData(String name, UUID headCommitId, Instant createdAt) {}

    public record ExportedCommitData(
            UUID id,
            String commitHash,
            UUID parentId,
            UUID mergeParentId,
            String message,
            String snapshotJson,
            Instant createdAt) {}
}
