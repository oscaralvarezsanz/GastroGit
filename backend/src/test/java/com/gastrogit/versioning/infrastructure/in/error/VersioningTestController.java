package com.gastrogit.versioning.infrastructure.in.error;

import com.gastrogit.kitchen.domain.exception.InvalidCookingStepException;
import com.gastrogit.kitchen.domain.exception.InvalidIngredientException;
import com.gastrogit.kitchen.domain.exception.InvalidMediaRefException;
import com.gastrogit.kitchen.domain.exception.InvalidQuantityException;
import com.gastrogit.kitchen.domain.exception.InvalidRecipeSnapshotException;
import com.gastrogit.versioning.domain.exception.BranchNotFoundException;
import com.gastrogit.versioning.domain.exception.CommitNotFoundException;
import com.gastrogit.versioning.domain.exception.DuplicateBranchException;
import com.gastrogit.versioning.domain.exception.DuplicateRecipeException;
import com.gastrogit.versioning.domain.exception.InvalidBranchException;
import com.gastrogit.versioning.domain.exception.InvalidCommitException;
import com.gastrogit.versioning.domain.exception.InvalidCommitGraphException;
import com.gastrogit.versioning.domain.exception.InvalidRecipeException;
import com.gastrogit.versioning.domain.exception.NonFastForwardException;
import com.gastrogit.versioning.domain.exception.RecipeAccessDeniedException;
import com.gastrogit.versioning.domain.exception.RecipeNotFoundException;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/test/versioning")
public class VersioningTestController {

    public record TestPayload(@NotBlank String handle) {}

    @GetMapping("/throw")
    public void throwError(@RequestParam String type) {
        switch (type) {
            case "invalid-quantity" -> throw new InvalidQuantityException("Amount cannot be negative");
            case "invalid-ingredient" -> throw new InvalidIngredientException("Ingredient name must not be blank");
            case "invalid-cooking-step" -> throw new InvalidCookingStepException("Instruction must not be blank");
            case "invalid-media-ref" -> throw new InvalidMediaRefException("Photo alt text must not contain '|'");
            case "invalid-recipe-snapshot" ->
                throw new InvalidRecipeSnapshotException("Snapshot must contain at least one ingredient");
            case "invalid-recipe" -> throw new InvalidRecipeException("Recipe name must not be blank");
            case "invalid-commit" -> throw new InvalidCommitException("Commit message must not be blank");
            case "invalid-branch" -> throw new InvalidBranchException("Branch name must not be blank");
            case "invalid-commit-graph" -> throw new InvalidCommitGraphException("Cycle detected in graph");
            case "illegal-argument" -> throw new IllegalArgumentException("Invalid pagination cursor format");
            case "access-denied" -> throw new RecipeAccessDeniedException("Private recipe access denied");
            case "recipe-not-found" -> throw new RecipeNotFoundException("Recipe 'carbonara' not found");
            case "branch-not-found" -> throw new BranchNotFoundException("Branch 'feature' not found");
            case "commit-not-found" -> throw new CommitNotFoundException("Commit 'abc123' not found");
            case "non-fast-forward" ->
                throw new NonFastForwardException("Branch head has moved concurrently; push rejected");
            case "duplicate-recipe" -> throw new DuplicateRecipeException("Recipe with slug already exists");
            case "duplicate-branch" -> throw new DuplicateBranchException("Branch 'main' already exists");
            default -> throw new IllegalArgumentException("Unknown type: " + type);
        }
    }

    @PostMapping("/validate")
    public void validate(@Valid @RequestBody TestPayload payload) {}
}
