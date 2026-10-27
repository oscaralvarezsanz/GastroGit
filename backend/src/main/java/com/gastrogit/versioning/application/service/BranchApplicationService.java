package com.gastrogit.versioning.application.service;

import com.gastrogit.identity.application.port.in.GetUserProfilePort;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.versioning.application.port.in.CreateBranchPort;
import com.gastrogit.versioning.application.port.in.DeleteBranchPort;
import com.gastrogit.versioning.application.port.in.ListBranchesPort;
import com.gastrogit.versioning.application.port.out.BranchRepository;
import com.gastrogit.versioning.application.port.out.CommitRepository;
import com.gastrogit.versioning.application.port.out.RecipeRepository;
import com.gastrogit.versioning.domain.exception.BranchNotFoundException;
import com.gastrogit.versioning.domain.exception.CommitNotFoundException;
import com.gastrogit.versioning.domain.exception.DuplicateBranchException;
import com.gastrogit.versioning.domain.exception.InvalidRecipeException;
import com.gastrogit.versioning.domain.exception.RecipeAccessDeniedException;
import com.gastrogit.versioning.domain.exception.RecipeNotFoundException;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.BranchName;
import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeSlug;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class BranchApplicationService implements CreateBranchPort, ListBranchesPort, DeleteBranchPort {

    private final RecipeRepository recipeRepository;
    private final BranchRepository branchRepository;
    private final CommitRepository commitRepository;
    private final GetUserProfilePort getUserProfilePort;

    public BranchApplicationService(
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
    public Branch createBranch(
            String ownerHandle, String recipeSlug, UUID requesterId, String branchName, UUID sourceCommitId) {
        User owner = resolveOwner(ownerHandle, recipeSlug);
        RecipeSlug slug = resolveSlug(ownerHandle, recipeSlug);

        Recipe recipe = recipeRepository
                .findByOwnerIdAndSlug(owner.getId(), slug)
                .orElseThrow(() -> new RecipeNotFoundException("Recipe not found: " + ownerHandle + "/" + recipeSlug));

        if (!recipe.isOwnedBy(requesterId)) {
            throw new RecipeAccessDeniedException("Must be recipe owner to create a branch");
        }

        BranchName name = BranchName.of(branchName);
        if (branchRepository.findByRecipeIdAndName(recipe.getId(), name).isPresent()) {
            throw new DuplicateBranchException("Branch with name '" + name.getValue() + "' already exists");
        }

        Commit sourceCommit = commitRepository
                .findById(sourceCommitId)
                .filter(c -> c.getRecipeId().equals(recipe.getId()))
                .orElseThrow(() -> new CommitNotFoundException("Source commit not found: " + sourceCommitId));

        Branch branch = Branch.create(UUID.randomUUID(), recipe.getId(), name, sourceCommit, Instant.now());
        return branchRepository.save(branch);
    }

    @Override
    public List<Branch> listBranches(String ownerHandle, String recipeSlug, UUID requesterId) {
        User owner = resolveOwner(ownerHandle, recipeSlug);
        RecipeSlug slug = resolveSlug(ownerHandle, recipeSlug);

        Recipe recipe = recipeRepository
                .findByOwnerIdAndSlug(owner.getId(), slug)
                .orElseThrow(() -> new RecipeNotFoundException("Recipe not found: " + ownerHandle + "/" + recipeSlug));

        if (!recipe.isVisibleTo(requesterId)) {
            throw new RecipeAccessDeniedException("Access denied to private recipe: " + ownerHandle + "/" + recipeSlug);
        }

        return branchRepository.findAllByRecipeId(recipe.getId());
    }

    @Override
    @Transactional
    public void deleteBranch(String ownerHandle, String recipeSlug, UUID requesterId, String branchName) {
        User owner = resolveOwner(ownerHandle, recipeSlug);
        RecipeSlug slug = resolveSlug(ownerHandle, recipeSlug);

        Recipe recipe = recipeRepository
                .findByOwnerIdAndSlug(owner.getId(), slug)
                .orElseThrow(() -> new RecipeNotFoundException("Recipe not found: " + ownerHandle + "/" + recipeSlug));

        if (!recipe.isOwnedBy(requesterId)) {
            throw new RecipeAccessDeniedException("Must be recipe owner to delete a branch");
        }

        BranchName name = BranchName.of(branchName);
        Branch branch = branchRepository
                .findByRecipeIdAndName(recipe.getId(), name)
                .orElseThrow(() -> new BranchNotFoundException("Branch not found: " + branchName));

        branch.ensureCanBeDeleted(recipe);

        branchRepository.deleteById(branch.getId());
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
