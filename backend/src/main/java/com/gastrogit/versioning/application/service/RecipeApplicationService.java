package com.gastrogit.versioning.application.service;

import com.gastrogit.identity.application.port.in.GetUserProfilePort;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.kitchen.domain.model.CookingStep;
import com.gastrogit.kitchen.domain.model.MediaRef;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.media.application.port.in.ManageMediaLifecyclePort;
import com.gastrogit.media.application.port.in.ResolveMediaUrlPort;
import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.media.domain.model.ValidatedMediaMetadata;
import com.gastrogit.versioning.application.port.in.CreateRecipePort;
import com.gastrogit.versioning.application.port.in.DeleteRecipePort;
import com.gastrogit.versioning.application.port.in.GetRecipePort;
import com.gastrogit.versioning.application.port.in.ListRecipesPort;
import com.gastrogit.versioning.application.port.in.UpdateRecipeVisibilityPort;
import com.gastrogit.versioning.application.port.out.BranchRepository;
import com.gastrogit.versioning.application.port.out.CommitRepository;
import com.gastrogit.versioning.application.port.out.RecipeRepository;
import com.gastrogit.versioning.domain.exception.BranchNotFoundException;
import com.gastrogit.versioning.domain.exception.CommitNotFoundException;
import com.gastrogit.versioning.domain.exception.DuplicateRecipeException;
import com.gastrogit.versioning.domain.exception.InvalidRecipeException;
import com.gastrogit.versioning.domain.exception.RecipeAccessDeniedException;
import com.gastrogit.versioning.domain.exception.RecipeNotFoundException;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.BranchName;
import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeCursor;
import com.gastrogit.versioning.domain.model.RecipeSlug;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import java.time.Instant;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class RecipeApplicationService
        implements CreateRecipePort, GetRecipePort, ListRecipesPort, UpdateRecipeVisibilityPort, DeleteRecipePort {

    private final RecipeRepository recipeRepository;
    private final BranchRepository branchRepository;
    private final CommitRepository commitRepository;
    private final GetUserProfilePort getUserProfilePort;
    private final ManageMediaLifecyclePort manageMediaLifecyclePort;
    private final ResolveMediaUrlPort resolveMediaUrlPort;

    public RecipeApplicationService(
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
    public RecipeDetailView createRecipe(CreateRecipeCommand command) {
        Instant now = Instant.now();
        RecipeSlug slug = RecipeSlug.fromName(command.name());

        if (recipeRepository.existsByOwnerIdAndSlug(command.ownerId(), slug)) {
            throw new DuplicateRecipeException(
                    "Recipe with slug '" + slug.getValue() + "' already exists for owner " + command.ownerId());
        }

        Set<UUID> requestedMediaIds =
                command.initialSnapshot() != null ? command.initialSnapshot().referencedMediaIds() : Set.of();
        RecipeSnapshot hydratedSnapshot = command.initialSnapshot();
        if (!requestedMediaIds.isEmpty()) {
            Map<UUID, ValidatedMediaMetadata> validatedMetadata =
                    manageMediaLifecyclePort.validateRecipeMediaRefs(command.ownerId(), requestedMediaIds, Set.of());
            hydratedSnapshot = hydrateSnapshot(command.initialSnapshot(), validatedMetadata);
        }

        UUID recipeId = UUID.randomUUID();
        UUID rootCommitId = UUID.randomUUID();
        UUID mainBranchId = UUID.randomUUID();

        String resolvedMessage = (command.initialCommitMessage() != null
                        && !command.initialCommitMessage().isBlank())
                ? command.initialCommitMessage()
                : "Initial recipe";

        Recipe initialRecipe = Recipe.builder()
                .id(recipeId)
                .ownerId(command.ownerId())
                .name(command.name())
                .slug(slug)
                .description(command.description())
                .visibility(command.visibility())
                .defaultBranchId(null)
                .forkedFromRecipeId(null)
                .createdAt(now)
                .build();
        recipeRepository.save(initialRecipe);

        Commit rootCommit =
                Commit.createRoot(rootCommitId, recipeId, command.ownerId(), resolvedMessage, hydratedSnapshot, now);
        commitRepository.saveRoot(rootCommit);

        if (!requestedMediaIds.isEmpty()) {
            manageMediaLifecyclePort.attachCommitMediaRefs(rootCommitId, requestedMediaIds);
        }

        Branch mainBranch = Branch.create(mainBranchId, recipeId, BranchName.MAIN, rootCommit, now);
        branchRepository.save(mainBranch);

        Recipe boundRecipe = recipeRepository.save(initialRecipe.withDefaultBranchId(mainBranch.getId()));

        User owner;
        try {
            owner = getUserProfilePort.getById(command.ownerId());
        } catch (UserNotFoundException e) {
            throw new RecipeNotFoundException("User not found: " + command.ownerId());
        }

        Set<UUID> mediaIdsToResolve = collectMediaIds(hydratedSnapshot.referencedMediaIds(), owner.getAvatarMediaId());
        Map<UUID, SignedMediaUrl> signedUrls =
                resolveUrls(resolveMediaUrlPort, mediaIdsToResolve, toCacheVisibility(boundRecipe.getVisibility()));

        return new RecipeDetailView(
                boundRecipe,
                owner.getHandle().getValue(),
                mainBranch,
                rootCommit,
                hydratedSnapshot.getCoverPhoto(),
                owner.getAvatarMediaId(),
                signedUrls);
    }

    @Override
    public RecipeDetailView getByOwnerAndSlug(String ownerHandle, String recipeSlug, UUID requesterId) {
        User owner = resolveOwner(ownerHandle, recipeSlug);
        RecipeSlug slug = resolveSlug(ownerHandle, recipeSlug);

        Recipe recipe = recipeRepository
                .findByOwnerIdAndSlug(owner.getId(), slug)
                .orElseThrow(() -> new RecipeNotFoundException("Recipe not found: " + ownerHandle + "/" + recipeSlug));

        if (!recipe.isVisibleTo(requesterId)) {
            throw new RecipeAccessDeniedException("Access denied to private recipe: " + ownerHandle + "/" + recipeSlug);
        }

        return loadDetailView(recipe, owner);
    }

    @Override
    @Transactional
    public RecipeDetailView updateVisibility(
            String ownerHandle, String recipeSlug, UUID requesterId, RecipeVisibility newVisibility) {
        User owner = resolveOwner(ownerHandle, recipeSlug);
        RecipeSlug slug = resolveSlug(ownerHandle, recipeSlug);

        Recipe recipe = recipeRepository
                .findByOwnerIdAndSlug(owner.getId(), slug)
                .orElseThrow(() -> new RecipeNotFoundException("Recipe not found: " + ownerHandle + "/" + recipeSlug));

        if (!recipe.isOwnedBy(requesterId)) {
            throw new RecipeAccessDeniedException("Must be owner to update visibility");
        }

        Recipe updatedRecipe = recipeRepository.save(recipe.withVisibility(newVisibility));
        return loadDetailView(updatedRecipe, owner);
    }

    @Override
    @Transactional
    public void deleteRecipe(String ownerHandle, String recipeSlug, UUID requesterId) {
        User owner = resolveOwner(ownerHandle, recipeSlug);
        RecipeSlug slug = resolveSlug(ownerHandle, recipeSlug);

        Recipe recipe = recipeRepository
                .findByOwnerIdAndSlug(owner.getId(), slug)
                .orElseThrow(() -> new RecipeNotFoundException("Recipe not found: " + ownerHandle + "/" + recipeSlug));

        if (!recipe.isOwnedBy(requesterId)) {
            throw new RecipeAccessDeniedException("Must be owner to delete recipe");
        }

        recipeRepository.deleteById(recipe.getId());
    }

    @Override
    public RecipePage listMyRecipes(UUID ownerId, String cursor, int limit) {
        User owner;
        try {
            owner = getUserProfilePort.getById(ownerId);
        } catch (UserNotFoundException e) {
            throw new RecipeNotFoundException("User not found: " + ownerId);
        }
        RecipeCursor recipeCursor = RecipeCursor.decode(cursor);
        Instant cursorCreatedAt = recipeCursor != null ? recipeCursor.createdAt() : null;
        UUID cursorId = recipeCursor != null ? recipeCursor.id() : null;

        List<Recipe> rawList = recipeRepository.findByOwnerId(ownerId, cursorCreatedAt, cursorId, limit + 1);
        return buildRecipePage(rawList, owner, CacheVisibility.PRIVATE, limit);
    }

    @Override
    public RecipePage listUserRecipes(String ownerHandle, UUID requesterId, String cursor, int limit) {
        User owner;
        try {
            owner = getUserProfilePort.getByHandle(ownerHandle);
        } catch (UserNotFoundException e) {
            throw new RecipeNotFoundException("User not found: " + ownerHandle);
        }

        RecipeCursor recipeCursor = RecipeCursor.decode(cursor);
        Instant cursorCreatedAt = recipeCursor != null ? recipeCursor.createdAt() : null;
        UUID cursorId = recipeCursor != null ? recipeCursor.id() : null;

        boolean isOwner = requesterId != null && requesterId.equals(owner.getId());
        List<Recipe> rawList;
        if (isOwner) {
            rawList = recipeRepository.findByOwnerId(owner.getId(), cursorCreatedAt, cursorId, limit + 1);
        } else {
            rawList = recipeRepository.findPublicByOwnerId(owner.getId(), cursorCreatedAt, cursorId, limit + 1);
        }

        return buildRecipePage(rawList, owner, isOwner ? CacheVisibility.PRIVATE : CacheVisibility.PUBLIC, limit);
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

    private RecipeDetailView loadDetailView(Recipe recipe, User owner) {
        Branch defaultBranch = branchRepository
                .findById(recipe.getDefaultBranchId())
                .orElseThrow(
                        () -> new BranchNotFoundException("Default branch not found for recipe: " + recipe.getId()));
        Commit headCommit = commitRepository
                .findById(defaultBranch.getHeadCommitId())
                .orElseThrow(() ->
                        new CommitNotFoundException("Head commit not found for branch: " + defaultBranch.getId()));
        Set<UUID> snapshotMediaIds =
                headCommit.getSnapshot() != null ? headCommit.getSnapshot().referencedMediaIds() : Set.of();
        MediaRef coverPhoto =
                headCommit.getSnapshot() != null ? headCommit.getSnapshot().getCoverPhoto() : null;
        Set<UUID> mediaIdsToResolve = collectMediaIds(snapshotMediaIds, owner.getAvatarMediaId());
        Map<UUID, SignedMediaUrl> signedUrls =
                resolveUrls(resolveMediaUrlPort, mediaIdsToResolve, toCacheVisibility(recipe.getVisibility()));

        return new RecipeDetailView(
                recipe,
                owner.getHandle().getValue(),
                defaultBranch,
                headCommit,
                coverPhoto,
                owner.getAvatarMediaId(),
                signedUrls);
    }

    private RecipePage buildRecipePage(List<Recipe> rawList, User owner, CacheVisibility visibility, int limit) {
        boolean hasMore = rawList.size() > limit;
        List<Recipe> pageItems = hasMore ? rawList.subList(0, limit) : rawList;

        String nextCursor = null;
        if (hasMore && !pageItems.isEmpty()) {
            Recipe last = pageItems.get(pageItems.size() - 1);
            nextCursor = new RecipeCursor(last.getCreatedAt(), last.getId()).encode();
        }

        if (pageItems.isEmpty()) {
            return new RecipePage(List.of(), nextCursor, hasMore);
        }

        List<UUID> recipeIds = pageItems.stream().map(Recipe::getId).toList();
        Map<UUID, MediaRef> coverPhotosByRecipeId = commitRepository.findDefaultBranchHeadCoverPhotos(recipeIds);

        Set<UUID> mediaIdsToResolve = new LinkedHashSet<>();
        for (MediaRef coverPhoto : coverPhotosByRecipeId.values()) {
            if (coverPhoto != null && coverPhoto.getMediaId() != null) {
                mediaIdsToResolve.add(coverPhoto.getMediaId());
            }
        }
        if (owner.getAvatarMediaId() != null) {
            mediaIdsToResolve.add(owner.getAvatarMediaId());
        }
        Map<UUID, SignedMediaUrl> signedUrls = resolveUrls(resolveMediaUrlPort, mediaIdsToResolve, visibility);

        String ownerHandle = owner.getHandle().getValue();
        List<RecipeSummaryView> views = pageItems.stream()
                .map(r -> new RecipeSummaryView(
                        r, ownerHandle, coverPhotosByRecipeId.get(r.getId()), owner.getAvatarMediaId(), signedUrls))
                .toList();

        return new RecipePage(views, nextCursor, hasMore);
    }

    static RecipeSnapshot hydrateSnapshot(RecipeSnapshot snapshot, Map<UUID, ValidatedMediaMetadata> metadata) {
        if (snapshot == null || metadata == null || metadata.isEmpty()) {
            return snapshot;
        }
        MediaRef hydratedCover = hydrateMediaRef(snapshot.getCoverPhoto(), metadata);
        List<CookingStep> hydratedSteps = snapshot.getSteps().stream()
                .map(step -> {
                    MediaRef hydratedPhoto = hydrateMediaRef(step.getPhoto(), metadata);
                    return hydratedPhoto != null
                            ? step.toBuilder().photo(hydratedPhoto).build()
                            : step;
                })
                .toList();
        return snapshot.toBuilder()
                .coverPhoto(hydratedCover)
                .steps(hydratedSteps)
                .build();
    }

    static CacheVisibility toCacheVisibility(RecipeVisibility visibility) {
        return visibility == RecipeVisibility.PUBLIC ? CacheVisibility.PUBLIC : CacheVisibility.PRIVATE;
    }

    static Map<UUID, SignedMediaUrl> resolveUrls(
            ResolveMediaUrlPort resolveMediaUrlPort, Set<UUID> mediaIds, CacheVisibility visibility) {
        if (mediaIds == null || mediaIds.isEmpty()) {
            return Map.of();
        }
        return resolveMediaUrlPort.resolveReadableUrls(mediaIds, visibility);
    }

    private static MediaRef hydrateMediaRef(MediaRef ref, Map<UUID, ValidatedMediaMetadata> metadata) {
        if (ref == null) {
            return null;
        }
        ValidatedMediaMetadata authoritative = metadata.get(ref.getMediaId());
        if (authoritative == null) {
            throw new IllegalStateException("Missing validated metadata for media id: " + ref.getMediaId());
        }
        return ref.withAuthoritativeMetadata(
                authoritative.getSha256(), authoritative.getWidth(), authoritative.getHeight());
    }

    private static Set<UUID> collectMediaIds(Set<UUID> snapshotMediaIds, UUID avatarMediaId) {
        Set<UUID> ids = new LinkedHashSet<>();
        if (snapshotMediaIds != null) {
            ids.addAll(snapshotMediaIds);
        }
        if (avatarMediaId != null) {
            ids.add(avatarMediaId);
        }
        return ids;
    }
}
