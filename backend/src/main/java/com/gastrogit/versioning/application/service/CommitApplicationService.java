package com.gastrogit.versioning.application.service;

import com.gastrogit.identity.application.port.in.GetUserProfilePort;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.media.application.port.in.ManageMediaLifecyclePort;
import com.gastrogit.media.application.port.in.ResolveMediaUrlPort;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.media.domain.model.ValidatedMediaMetadata;
import com.gastrogit.versioning.application.port.in.CreateCommitPort;
import com.gastrogit.versioning.application.port.in.GetCommitHistoryPort;
import com.gastrogit.versioning.application.port.in.GetCommitPort;
import com.gastrogit.versioning.application.port.out.BranchRepository;
import com.gastrogit.versioning.application.port.out.CommitRepository;
import com.gastrogit.versioning.application.port.out.RecipeRepository;
import com.gastrogit.versioning.domain.exception.BranchNotFoundException;
import com.gastrogit.versioning.domain.exception.CommitNotFoundException;
import com.gastrogit.versioning.domain.exception.InvalidRecipeException;
import com.gastrogit.versioning.domain.exception.NonFastForwardException;
import com.gastrogit.versioning.domain.exception.RecipeAccessDeniedException;
import com.gastrogit.versioning.domain.exception.RecipeNotFoundException;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.BranchName;
import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.domain.model.CommitGraph;
import com.gastrogit.versioning.domain.model.CommitHash;
import com.gastrogit.versioning.domain.model.HistoryCursor;
import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeSlug;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.regex.Pattern;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class CommitApplicationService implements CreateCommitPort, GetCommitPort, GetCommitHistoryPort {

    private static final Pattern HEX_64 = Pattern.compile("^[a-fA-F0-9]{64}$");

    private final RecipeRepository recipeRepository;
    private final BranchRepository branchRepository;
    private final CommitRepository commitRepository;
    private final GetUserProfilePort getUserProfilePort;
    private final ManageMediaLifecyclePort manageMediaLifecyclePort;
    private final ResolveMediaUrlPort resolveMediaUrlPort;

    public CommitApplicationService(
            RecipeRepository recipeRepository,
            BranchRepository branchRepository,
            CommitRepository commitRepository,
            GetUserProfilePort getUserProfilePort,
            ManageMediaLifecyclePort manageMediaLifecyclePort,
            ResolveMediaUrlPort resolveMediaUrlPort) {
        this.recipeRepository = recipeRepository;
        this.branchRepository = branchRepository;
        this.commitRepository = commitRepository;
        this.getUserProfilePort = getUserProfilePort;
        this.manageMediaLifecyclePort = manageMediaLifecyclePort;
        this.resolveMediaUrlPort = resolveMediaUrlPort;
    }

    @Override
    @Transactional
    public CommitResult createCommit(CreateCommitCommand command) {
        User owner = resolveOwner(command.ownerHandle(), command.recipeSlug());
        RecipeSlug slug = resolveSlug(command.ownerHandle(), command.recipeSlug());

        Recipe recipe = recipeRepository
                .findByOwnerIdAndSlug(owner.getId(), slug)
                .orElseThrow(() -> new RecipeNotFoundException(
                        "Recipe not found: " + command.ownerHandle() + "/" + command.recipeSlug()));

        if (!recipe.isOwnedBy(command.authorId())) {
            throw new RecipeAccessDeniedException("Must be recipe owner to commit");
        }

        BranchName branchName = BranchName.of(command.branchName());
        Branch branch = branchRepository
                .findByRecipeIdAndName(recipe.getId(), branchName)
                .orElseThrow(() -> new BranchNotFoundException("Branch not found: " + command.branchName()));

        if (!branch.getHeadCommitId().equals(command.expectedHeadCommitId())) {
            throw new NonFastForwardException("Branch head has moved: expected " + command.expectedHeadCommitId()
                    + " but current head is " + branch.getHeadCommitId());
        }

        Commit headCommit = commitRepository
                .findById(branch.getHeadCommitId())
                .orElseThrow(() -> new CommitNotFoundException("Head commit not found: " + branch.getHeadCommitId()));

        Set<UUID> requestedMediaIds =
                command.snapshot() != null ? command.snapshot().referencedMediaIds() : Set.of();
        Set<UUID> inheritedParentMediaIds = headCommit.getSnapshot().referencedMediaIds();
        RecipeSnapshot hydratedSnapshot = command.snapshot();
        if (!requestedMediaIds.isEmpty()) {
            Map<UUID, ValidatedMediaMetadata> validatedMetadata = manageMediaLifecyclePort.validateRecipeMediaRefs(
                    command.authorId(), requestedMediaIds, inheritedParentMediaIds);
            hydratedSnapshot = RecipeApplicationService.hydrateSnapshot(command.snapshot(), validatedMetadata);
        }

        UUID newCommitId = UUID.randomUUID();
        Instant now = Instant.now();
        Commit candidate = Commit.createChild(
                newCommitId, recipe.getId(), command.authorId(), headCommit, command.message(), hydratedSnapshot, now);

        Optional<Commit> existingCommitOpt =
                commitRepository.findByRecipeIdAndHash(recipe.getId(), candidate.getHash());
        boolean reusedExistingCommit = existingCommitOpt.isPresent();
        Commit resolvedCommit = existingCommitOpt.orElseGet(() -> commitRepository.saveChild(candidate));

        if (!reusedExistingCommit && !requestedMediaIds.isEmpty()) {
            manageMediaLifecyclePort.attachCommitMediaRefs(resolvedCommit.getId(), requestedMediaIds);
        }

        Branch updatedBranch =
                branchRepository.updateHeadCas(branch, command.expectedHeadCommitId(), resolvedCommit.getId());

        Map<UUID, SignedMediaUrl> signedUrls = RecipeApplicationService.resolveUrls(
                resolveMediaUrlPort,
                resolvedCommit.getSnapshot().referencedMediaIds(),
                RecipeApplicationService.toCacheVisibility(recipe.getVisibility()));

        return new CommitResult(
                resolvedCommit, owner.getHandle().getValue(), updatedBranch, reusedExistingCommit, signedUrls);
    }

    @Override
    public CommitView getCommit(String ownerHandle, String recipeSlug, String commitRef, UUID requesterId) {
        User owner = resolveOwner(ownerHandle, recipeSlug);
        RecipeSlug slug = resolveSlug(ownerHandle, recipeSlug);

        Recipe recipe = recipeRepository
                .findByOwnerIdAndSlug(owner.getId(), slug)
                .orElseThrow(() -> new RecipeNotFoundException("Recipe not found: " + ownerHandle + "/" + recipeSlug));

        if (!recipe.isVisibleTo(requesterId)) {
            throw new RecipeAccessDeniedException("Access denied to private recipe: " + ownerHandle + "/" + recipeSlug);
        }

        if (commitRef == null || commitRef.isBlank()) {
            throw new CommitNotFoundException("Commit reference must not be null or blank");
        }

        Commit commit;
        if (HEX_64.matcher(commitRef).matches()) {
            commit = commitRepository
                    .findByRecipeIdAndHash(recipe.getId(), CommitHash.of(commitRef))
                    .orElseThrow(() -> new CommitNotFoundException("Commit not found: " + commitRef));
        } else {
            Optional<UUID> commitIdOpt = tryParseUuid(commitRef);
            if (commitIdOpt.isPresent()) {
                commit = commitRepository
                        .findById(commitIdOpt.get())
                        .filter(c -> c.getRecipeId().equals(recipe.getId()))
                        .orElseThrow(() -> new CommitNotFoundException("Commit not found: " + commitRef));
            } else {
                commit = resolveBranchHeadCommit(recipe.getId(), commitRef)
                        .orElseThrow(() -> new CommitNotFoundException("Commit not found: " + commitRef));
            }
        }

        Map<UUID, SignedMediaUrl> signedUrls = RecipeApplicationService.resolveUrls(
                resolveMediaUrlPort,
                commit.getSnapshot().referencedMediaIds(),
                RecipeApplicationService.toCacheVisibility(recipe.getVisibility()));

        return new CommitView(commit, owner.getHandle().getValue(), signedUrls);
    }

    private Optional<UUID> tryParseUuid(String value) {
        try {
            return Optional.of(UUID.fromString(value));
        } catch (IllegalArgumentException e) {
            return Optional.empty();
        }
    }

    private Optional<Commit> resolveBranchHeadCommit(UUID recipeId, String ref) {
        try {
            BranchName branchName = BranchName.of(ref);
            return branchRepository
                    .findByRecipeIdAndName(recipeId, branchName)
                    .flatMap(b -> commitRepository.findById(b.getHeadCommitId()))
                    .filter(c -> c.getRecipeId().equals(recipeId));
        } catch (Exception e) {
            return Optional.empty();
        }
    }

    @Override
    public CommitHistoryPage getHistory(HistoryQuery query) {
        User owner = resolveOwner(query.ownerHandle(), query.recipeSlug());
        RecipeSlug slug = resolveSlug(query.ownerHandle(), query.recipeSlug());

        Recipe recipe = recipeRepository
                .findByOwnerIdAndSlug(owner.getId(), slug)
                .orElseThrow(() -> new RecipeNotFoundException(
                        "Recipe not found: " + query.ownerHandle() + "/" + query.recipeSlug()));

        if (!recipe.isVisibleTo(query.requesterId())) {
            throw new RecipeAccessDeniedException(
                    "Access denied to private recipe: " + query.ownerHandle() + "/" + query.recipeSlug());
        }

        Branch branch;
        if (query.branchName() != null && !query.branchName().isBlank()) {
            BranchName bName = BranchName.of(query.branchName());
            branch = branchRepository
                    .findByRecipeIdAndName(recipe.getId(), bName)
                    .orElseThrow(() -> new BranchNotFoundException("Branch not found: " + query.branchName()));
        } else {
            branch = branchRepository
                    .findById(recipe.getDefaultBranchId())
                    .orElseThrow(() ->
                            new BranchNotFoundException("Default branch not found for recipe: " + recipe.getId()));
        }

        HistoryCursor historyCursor = HistoryCursor.decode(query.cursor());
        int offset = historyCursor != null ? historyCursor.offset() : 0;
        int limit = query.limit() > 0 ? query.limit() : 20;

        List<Commit> rawList;
        if (query.firstParentOnly()) {
            rawList = commitRepository.findFirstParentHistory(
                    recipe.getId(), branch.getHeadCommitId(), offset, limit + 1);
        } else {
            List<Commit> allCommits = commitRepository.findAllByRecipeId(recipe.getId());
            CommitGraph graph = CommitGraph.of(allCommits);
            List<Commit> fullHistory = graph.fullHistory(branch.getHeadCommitId());
            int fromIndex = Math.min(offset, fullHistory.size());
            int toIndex = Math.min(offset + limit + 1, fullHistory.size());
            rawList = fullHistory.subList(fromIndex, toIndex);
        }

        boolean hasMore = rawList.size() > limit;
        List<Commit> pageItems = hasMore ? rawList.subList(0, limit) : rawList;
        String nextCursor = hasMore ? new HistoryCursor(offset + limit).encode() : null;

        List<Branch> branches = branchRepository.findAllByRecipeId(recipe.getId());
        List<CommitSummaryView> summaryViews = pageItems.stream()
                .map(c -> new CommitSummaryView(c, owner.getHandle().getValue()))
                .toList();

        return new CommitHistoryPage(summaryViews, branches, nextCursor, hasMore);
    }

    private User resolveOwner(String ownerHandle, String recipeSlug) {
        try {
            return getUserProfilePort.getByHandle(ownerHandle);
        } catch (UserNotFoundException e) {
            throw new RecipeNotFoundException("Recipe not found: " + ownerHandle + "/" + recipeSlug);
        }
    }

    private RecipeSlug resolveSlug(String ownerHandle, String recipeSlug) {
        try {
            return RecipeSlug.of(recipeSlug);
        } catch (InvalidRecipeException e) {
            throw new RecipeNotFoundException("Recipe not found: " + ownerHandle + "/" + recipeSlug);
        }
    }
}
