package com.gastrogit.versioning.infrastructure.in.web;

import com.gastrogit.api.generated.model.WebCommitSummaryResponse;
import com.gastrogit.api.generated.model.WebCookingMetadata;
import com.gastrogit.api.generated.model.WebCookingStep;
import com.gastrogit.api.generated.model.WebCreateRecipeRequest;
import com.gastrogit.api.generated.model.WebRecipeDetailResponse;
import com.gastrogit.api.generated.model.WebRecipeIngredient;
import com.gastrogit.api.generated.model.WebRecipePageResponse;
import com.gastrogit.api.generated.model.WebRecipeSnapshot;
import com.gastrogit.api.generated.model.WebRecipeSummaryResponse;
import com.gastrogit.api.generated.model.WebRecipeVisibility;
import com.gastrogit.kitchen.domain.exception.InvalidRecipeSnapshotException;
import com.gastrogit.kitchen.domain.model.CookingMetadata;
import com.gastrogit.kitchen.domain.model.CookingStep;
import com.gastrogit.kitchen.domain.model.Difficulty;
import com.gastrogit.kitchen.domain.model.IngredientSlug;
import com.gastrogit.kitchen.domain.model.MeasuredQuantity;
import com.gastrogit.kitchen.domain.model.Quantity;
import com.gastrogit.kitchen.domain.model.RecipeIngredient;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.kitchen.domain.model.StepId;
import com.gastrogit.kitchen.domain.model.Temperature;
import com.gastrogit.kitchen.domain.model.TemperatureUnit;
import com.gastrogit.kitchen.domain.model.Unit;
import com.gastrogit.kitchen.domain.model.UnmeasuredQuantity;
import com.gastrogit.versioning.application.port.in.CreateRecipePort.CreateRecipeCommand;
import com.gastrogit.versioning.application.port.in.CreateRecipePort.RecipeDetailView;
import com.gastrogit.versioning.application.port.in.ListRecipesPort.RecipePage;
import com.gastrogit.versioning.application.port.in.ListRecipesPort.RecipeSummaryView;
import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Component;

@Component
public class RecipeWebMapper {

    public RecipeSnapshot toDomain(WebRecipeSnapshot web) {
        if (web == null) {
            throw new InvalidRecipeSnapshotException("Recipe snapshot must not be null");
        }

        List<RecipeIngredient> ingredients = web.getIngredients() != null
                ? web.getIngredients().stream().map(this::toIngredientDomain).toList()
                : null;

        List<CookingStep> steps = web.getSteps() != null
                ? web.getSteps().stream().map(this::toStepDomain).toList()
                : null;

        CookingMetadata metadata = web.getMetadata() != null ? toMetadataDomain(web.getMetadata()) : null;

        return new RecipeSnapshot(ingredients, steps, metadata);
    }

    public CreateRecipeCommand toCommand(UUID ownerId, WebCreateRecipeRequest request) {
        if (request == null) {
            return null;
        }

        RecipeVisibility visibility = request.getVisibility() != null
                ? RecipeVisibility.valueOf(request.getVisibility().getValue())
                : null;

        return new CreateRecipeCommand(
                ownerId,
                request.getName(),
                request.getDescription(),
                visibility,
                request.getInitialCommitMessage(),
                toDomain(request.getInitialSnapshot()));
    }

    public WebRecipeDetailResponse toRecipeDetailResponse(RecipeDetailView view) {
        if (view == null) {
            return null;
        }

        Recipe recipe = view.recipe();
        WebRecipeDetailResponse response = new WebRecipeDetailResponse();
        response.setId(recipe.getId());
        response.setOwnerId(recipe.getOwnerId());
        response.setOwnerHandle(view.ownerHandle());
        response.setName(recipe.getName());
        response.setSlug(recipe.getSlug().getValue());
        response.setDescription(recipe.getDescription());
        response.setVisibility(
                WebRecipeVisibility.fromValue(recipe.getVisibility().name()));
        response.setDefaultBranchId(
                recipe.getDefaultBranchId() != null
                        ? recipe.getDefaultBranchId()
                        : (view.defaultBranch() != null ? view.defaultBranch().getId() : null));

        if (view.defaultBranch() != null && view.defaultBranch().getName() != null) {
            response.setDefaultBranchName(view.defaultBranch().getName().getValue());
        }

        if (view.headCommit() != null) {
            response.setHeadCommit(toCommitSummaryResponse(view.headCommit()));
        }

        if (recipe.getCreatedAt() != null) {
            response.setCreatedAt(recipe.getCreatedAt().atOffset(ZoneOffset.UTC));
        }

        return response;
    }

    public WebCommitSummaryResponse toCommitSummaryResponse(Commit commit) {
        if (commit == null) {
            return null;
        }

        WebCommitSummaryResponse response = new WebCommitSummaryResponse();
        response.setId(commit.getId());
        response.setRecipeId(commit.getRecipeId());
        response.setAuthorId(commit.getAuthorId());
        response.setParentId(commit.getParentId());
        response.setMergeParentId(commit.getMergeParentId());
        response.setCommitHash(commit.getHash().getValue());
        response.setMessage(commit.getMessage());

        if (commit.getCreatedAt() != null) {
            response.setCreatedAt(commit.getCreatedAt().atOffset(ZoneOffset.UTC));
        }

        return response;
    }

    public WebRecipeSummaryResponse toRecipeSummaryResponse(RecipeSummaryView view) {
        if (view == null) {
            return null;
        }

        Recipe recipe = view.recipe();
        WebRecipeSummaryResponse response = new WebRecipeSummaryResponse();
        response.setId(recipe.getId());
        response.setOwnerId(recipe.getOwnerId());
        response.setOwnerHandle(view.ownerHandle());
        response.setName(recipe.getName());
        response.setSlug(recipe.getSlug().getValue());
        response.setDescription(recipe.getDescription());
        response.setVisibility(
                WebRecipeVisibility.fromValue(recipe.getVisibility().name()));
        response.setDefaultBranchId(recipe.getDefaultBranchId());

        if (recipe.getCreatedAt() != null) {
            response.setCreatedAt(recipe.getCreatedAt().atOffset(ZoneOffset.UTC));
        }

        return response;
    }

    public WebRecipePageResponse toRecipePageResponse(RecipePage page) {
        if (page == null) {
            return null;
        }

        WebRecipePageResponse response = new WebRecipePageResponse();
        List<WebRecipeSummaryResponse> items = page.items() != null
                ? page.items().stream().map(this::toRecipeSummaryResponse).toList()
                : List.of();
        response.setItems(items);
        response.setNextCursor(page.nextCursor());
        response.setHasMore(page.hasMore());

        return response;
    }

    public RecipeVisibility toDomain(WebRecipeVisibility visibility) {
        return visibility != null ? RecipeVisibility.valueOf(visibility.getValue()) : null;
    }

    private RecipeIngredient toIngredientDomain(WebRecipeIngredient i) {
        if (i == null) {
            return null;
        }

        if (i.getQuantity() == null
                || i.getQuantity().getUnit() == null
                || i.getQuantity().getUnit().isBlank()) {
            throw new InvalidRecipeSnapshotException("Ingredient quantity and unit must not be null or blank");
        }

        IngredientSlug slug = (i.getSlug() != null && !i.getSlug().isBlank())
                ? IngredientSlug.of(i.getSlug())
                : IngredientSlug.fromName(i.getName());

        Unit unit = Unit.fromCode(i.getQuantity().getUnit());
        Quantity quantity = (unit == Unit.TO_TASTE || i.getQuantity().getAmount() == null)
                ? UnmeasuredQuantity.builder().unit(unit).build()
                : MeasuredQuantity.builder()
                        .amount(i.getQuantity().getAmount())
                        .unit(unit)
                        .build();

        return RecipeIngredient.builder()
                .slug(slug)
                .name(i.getName())
                .quantity(quantity)
                .preparation(i.getPreparation())
                .optional(Boolean.TRUE.equals(i.getOptional()))
                .anchor(Boolean.TRUE.equals(i.getAnchor()))
                .build();
    }

    private CookingStep toStepDomain(WebCookingStep s) {
        if (s == null) {
            return null;
        }

        StepId id = StepId.of(s.getId());
        Temperature temp = null;
        if (s.getTemperature() != null
                && s.getTemperature().getDegrees() != null
                && s.getTemperature().getUnit() != null) {
            temp = Temperature.of(
                    s.getTemperature().getDegrees(),
                    TemperatureUnit.fromCode(s.getTemperature().getUnit().getValue()));
        }

        return CookingStep.builder()
                .id(id)
                .stepNumber(s.getStepNumber() != null ? s.getStepNumber() : 0)
                .instruction(s.getInstruction())
                .durationSeconds(s.getDurationSeconds())
                .temperature(temp)
                .build();
    }

    private CookingMetadata toMetadataDomain(WebCookingMetadata m) {
        if (m == null) {
            return null;
        }

        Difficulty diff =
                m.getDifficulty() != null ? Difficulty.valueOf(m.getDifficulty().getValue()) : null;

        return CookingMetadata.builder()
                .servings(m.getServings() != null ? m.getServings() : 0)
                .prepTimeMinutes(m.getPrepTimeMinutes() != null ? m.getPrepTimeMinutes() : 0)
                .cookTimeMinutes(m.getCookTimeMinutes() != null ? m.getCookTimeMinutes() : 0)
                .difficulty(diff)
                .notes(m.getNotes())
                .build();
    }
}
