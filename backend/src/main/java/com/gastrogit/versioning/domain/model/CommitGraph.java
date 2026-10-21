package com.gastrogit.versioning.domain.model;

import com.gastrogit.versioning.domain.exception.InvalidBranchException;
import com.gastrogit.versioning.domain.exception.InvalidCommitGraphException;
import com.gastrogit.versioning.domain.exception.NonFastForwardException;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Queue;
import java.util.Set;
import java.util.UUID;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class CommitGraph {

    UUID recipeId;
    Map<UUID, Commit> commitsById;

    public CommitGraph(UUID recipeId, Map<UUID, Commit> commitsById) {
        if (recipeId == null) {
            throw new InvalidCommitGraphException("Recipe id must not be null");
        }
        if (commitsById == null || commitsById.isEmpty()) {
            throw new InvalidCommitGraphException("Commits map must not be null or empty");
        }
        for (Map.Entry<UUID, Commit> entry : commitsById.entrySet()) {
            if (entry.getKey() == null || entry.getValue() == null) {
                throw new InvalidCommitGraphException("Commits map must not contain null keys or values");
            }
            Commit commit = entry.getValue();
            if (!commit.getId().equals(entry.getKey())) {
                throw new InvalidCommitGraphException("Commit id does not match map key: " + entry.getKey());
            }
            if (!commit.getRecipeId().equals(recipeId)) {
                throw new InvalidCommitGraphException("Commit " + commit.getId() + " belongs to recipe "
                        + commit.getRecipeId() + ", expected " + recipeId);
            }
        }
        for (Commit commit : commitsById.values()) {
            if (commit.getParentId() != null && !commitsById.containsKey(commit.getParentId())) {
                throw new InvalidCommitGraphException(
                        "Missing parent commit " + commit.getParentId() + " for commit " + commit.getId());
            }
            if (commit.getMergeParentId() != null && !commitsById.containsKey(commit.getMergeParentId())) {
                throw new InvalidCommitGraphException(
                        "Missing merge parent commit " + commit.getMergeParentId() + " for commit " + commit.getId());
            }
        }
        validateAcyclic(commitsById);

        this.recipeId = recipeId;
        this.commitsById = Map.copyOf(commitsById);
    }

    public static CommitGraph of(Collection<Commit> commits) {
        if (commits == null || commits.isEmpty()) {
            throw new InvalidCommitGraphException("Commits collection must not be null or empty");
        }
        Map<UUID, Commit> map = new LinkedHashMap<>();
        UUID extractedRecipeId = null;
        for (Commit commit : commits) {
            if (commit == null) {
                throw new InvalidCommitGraphException("Commit collection must not contain null elements");
            }
            if (extractedRecipeId == null) {
                extractedRecipeId = commit.getRecipeId();
            }
            if (map.put(commit.getId(), commit) != null) {
                throw new InvalidCommitGraphException("Duplicate commit id found: " + commit.getId());
            }
        }
        return new CommitGraph(extractedRecipeId, map);
    }

    public Commit getCommit(UUID commitId) {
        if (commitId == null) {
            throw new InvalidCommitGraphException("Commit id must not be null");
        }
        Commit commit = commitsById.get(commitId);
        if (commit == null) {
            throw new InvalidCommitGraphException("Commit not found in graph: " + commitId);
        }
        return commit;
    }

    public List<Commit> firstParentHistory(UUID headCommitId) {
        Commit current = getCommit(headCommitId);
        List<Commit> result = new ArrayList<>();
        while (current != null) {
            result.add(current);
            current = current.getParentId() != null ? commitsById.get(current.getParentId()) : null;
        }
        return List.copyOf(result);
    }

    public List<Commit> fullHistory(UUID headCommitId) {
        Commit head = getCommit(headCommitId);
        Queue<Commit> queue = new ArrayDeque<>();
        Set<UUID> visited = new HashSet<>();
        List<Commit> result = new ArrayList<>();

        queue.add(head);
        visited.add(head.getId());

        while (!queue.isEmpty()) {
            Commit current = queue.poll();
            result.add(current);
            if (current.getParentId() != null && visited.add(current.getParentId())) {
                queue.add(commitsById.get(current.getParentId()));
            }
            if (current.getMergeParentId() != null && visited.add(current.getMergeParentId())) {
                queue.add(commitsById.get(current.getMergeParentId()));
            }
        }
        return List.copyOf(result);
    }

    public boolean isAncestor(UUID ancestorId, UUID descendantId) {
        getCommit(ancestorId);
        getCommit(descendantId);
        if (ancestorId.equals(descendantId)) {
            return true;
        }
        return fullHistory(descendantId).stream().anyMatch(c -> c.getId().equals(ancestorId));
    }

    public Optional<Commit> findLowestCommonAncestor(UUID commitAId, UUID commitBId) {
        getCommit(commitAId);
        getCommit(commitBId);

        Map<UUID, Integer> distA = computeAncestorDistances(commitAId);
        Map<UUID, Integer> distB = computeAncestorDistances(commitBId);

        Set<UUID> common = new HashSet<>(distA.keySet());
        common.retainAll(distB.keySet());

        if (common.isEmpty()) {
            return Optional.empty();
        }

        Set<UUID> maximalCommon = new HashSet<>();
        for (UUID candidate : common) {
            boolean hasDescendantInCommon = false;
            for (UUID other : common) {
                if (!other.equals(candidate) && isAncestor(candidate, other)) {
                    hasDescendantInCommon = true;
                    break;
                }
            }
            if (!hasDescendantInCommon) {
                maximalCommon.add(candidate);
            }
        }

        Comparator<UUID> comparator = Comparator.<UUID, Integer>comparing(id -> distA.get(id) + distB.get(id))
                .thenComparing(distA::get)
                .thenComparing(id -> commitsById.get(id).getCreatedAt(), Comparator.reverseOrder())
                .thenComparing(Comparator.naturalOrder());

        UUID bestId = maximalCommon.stream().min(comparator).orElseThrow();
        return Optional.of(commitsById.get(bestId));
    }

    public Branch fastForward(Branch branch, UUID expectedHeadCommitId, UUID targetCommitId) {
        if (branch == null) {
            throw new InvalidBranchException("Branch must not be null");
        }
        if (!branch.getRecipeId().equals(this.recipeId)) {
            throw new InvalidBranchException("Branch belongs to a different recipe");
        }
        if (expectedHeadCommitId == null) {
            throw new InvalidBranchException("Expected head commit id must not be null");
        }
        getCommit(branch.getHeadCommitId());
        getCommit(targetCommitId);

        if (!branch.getHeadCommitId().equals(expectedHeadCommitId)) {
            throw new NonFastForwardException(
                    "Branch head has moved: expected " + expectedHeadCommitId + " but was " + branch.getHeadCommitId());
        }
        if (branch.getHeadCommitId().equals(targetCommitId) || !isAncestor(branch.getHeadCommitId(), targetCommitId)) {
            throw new NonFastForwardException("Target commit " + targetCommitId
                    + " is not a strict descendant of current head " + branch.getHeadCommitId());
        }
        return branch.toBuilder().headCommitId(targetCommitId).build();
    }

    private Map<UUID, Integer> computeAncestorDistances(UUID startId) {
        Map<UUID, Integer> distances = new HashMap<>();
        Queue<UUID> queue = new ArrayDeque<>();
        distances.put(startId, 0);
        queue.add(startId);

        while (!queue.isEmpty()) {
            UUID currentId = queue.poll();
            int currentDist = distances.get(currentId);
            Commit current = commitsById.get(currentId);

            UUID parentId = current.getParentId();
            if (parentId != null && !distances.containsKey(parentId)) {
                distances.put(parentId, currentDist + 1);
                queue.add(parentId);
            }

            UUID mergeParentId = current.getMergeParentId();
            if (mergeParentId != null && !distances.containsKey(mergeParentId)) {
                distances.put(mergeParentId, currentDist + 1);
                queue.add(mergeParentId);
            }
        }
        return distances;
    }

    private static void validateAcyclic(Map<UUID, Commit> commitsById) {
        Map<UUID, NodeColor> colors = new HashMap<>();
        for (UUID id : commitsById.keySet()) {
            if (!colors.containsKey(id)) {
                dfsCheckCycle(id, commitsById, colors);
            }
        }
    }

    private static void dfsCheckCycle(UUID currentId, Map<UUID, Commit> commitsById, Map<UUID, NodeColor> colors) {
        colors.put(currentId, NodeColor.GRAY);
        Commit commit = commitsById.get(currentId);

        UUID parentId = commit.getParentId();
        if (parentId != null) {
            NodeColor pColor = colors.get(parentId);
            if (pColor == NodeColor.GRAY) {
                throw new InvalidCommitGraphException("Cycle detected in commit graph");
            }
            if (pColor == null) {
                dfsCheckCycle(parentId, commitsById, colors);
            }
        }

        UUID mergeParentId = commit.getMergeParentId();
        if (mergeParentId != null) {
            NodeColor mpColor = colors.get(mergeParentId);
            if (mpColor == NodeColor.GRAY) {
                throw new InvalidCommitGraphException("Cycle detected in commit graph");
            }
            if (mpColor == null) {
                dfsCheckCycle(mergeParentId, commitsById, colors);
            }
        }

        colors.put(currentId, NodeColor.BLACK);
    }

    private enum NodeColor {
        GRAY,
        BLACK
    }
}
