package com.gastrogit.versioning.application.service;

import com.gastrogit.identity.application.port.in.GetUserProfilePort;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.identity.domain.model.User;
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
import java.util.List;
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

    public RecipeApplicationService(
            RecipeRepository recipeRepository,
            BranchRepository branchRepository,
            CommitRepository commitRepository,
            GetUserProfilePort getUserProfilePort) {
        this.recipeRepository = recipeRepository;
        this.branchRepository = branchRepository;
        this.commitRepository = commitRepository;
        this.getUserProfilePort = getUserProfilePort;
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

        Commit rootCommit = Commit.createRoot(
                rootCommitId, recipeId, command.ownerId(), resolvedMessage, command.initialSnapshot(), now);
        commitRepository.saveRoot(rootCommit);

        Branch mainBranch = Branch.create(mainBranchId, recipeId, BranchName.MAIN, rootCommit, now);
        branchRepository.save(mainBranch);

        Recipe boundRecipe = recipeRepository.save(initialRecipe.withDefaultBranchId(mainBranch.getId()));

        String ownerHandle;
        try {
            ownerHandle =
                    getUserProfilePort.getById(command.ownerId()).getHandle().getValue();
        } catch (UserNotFoundException e) {
            throw new RecipeNotFoundException("User not found: " + command.ownerId());
        }

        return new RecipeDetailView(boundRecipe, ownerHandle, mainBranch, rootCommit);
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

        return loadDetailView(recipe, owner.getHandle().getValue());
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
        return loadDetailView(updatedRecipe, owner.getHandle().getValue());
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
        String ownerHandle;
        try {
            ownerHandle = getUserProfilePort.getById(ownerId).getHandle().getValue();
        } catch (UserNotFoundException e) {
            throw new RecipeNotFoundException("User not found: " + ownerId);
        }
        RecipeCursor recipeCursor = RecipeCursor.decode(cursor);
        Instant cursorCreatedAt = recipeCursor != null ? recipeCursor.createdAt() : null;
        UUID cursorId = recipeCursor != null ? recipeCursor.id() : null;

        List<Recipe> rawList = recipeRepository.findByOwnerId(ownerId, cursorCreatedAt, cursorId, limit + 1);
        return buildRecipePage(rawList, ownerHandle, limit);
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

        List<Recipe> rawList;
        if (requesterId != null && requesterId.equals(owner.getId())) {
            rawList = recipeRepository.findByOwnerId(owner.getId(), cursorCreatedAt, cursorId, limit + 1);
        } else {
            rawList = recipeRepository.findPublicByOwnerId(owner.getId(), cursorCreatedAt, cursorId, limit + 1);
        }

        return buildRecipePage(rawList, owner.getHandle().getValue(), limit);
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

    private RecipeDetailView loadDetailView(Recipe recipe, String ownerHandle) {
        Branch defaultBranch = branchRepository
                .findById(recipe.getDefaultBranchId())
                .orElseThrow(
                        () -> new BranchNotFoundException("Default branch not found for recipe: " + recipe.getId()));
        Commit headCommit = commitRepository
                .findById(defaultBranch.getHeadCommitId())
                .orElseThrow(() ->
                        new CommitNotFoundException("Head commit not found for branch: " + defaultBranch.getId()));
        return new RecipeDetailView(recipe, ownerHandle, defaultBranch, headCommit);
    }

    private RecipePage buildRecipePage(List<Recipe> rawList, String ownerHandle, int limit) {
        boolean hasMore = rawList.size() > limit;
        List<Recipe> pageItems = hasMore ? rawList.subList(0, limit) : rawList;

        String nextCursor = null;
        if (hasMore && !pageItems.isEmpty()) {
            Recipe last = pageItems.get(pageItems.size() - 1);
            nextCursor = new RecipeCursor(last.getCreatedAt(), last.getId()).encode();
        }

        List<RecipeSummaryView> views = pageItems.stream()
                .map(r -> new RecipeSummaryView(r, ownerHandle))
                .toList();

        return new RecipePage(views, nextCursor, hasMore);
    }
}
