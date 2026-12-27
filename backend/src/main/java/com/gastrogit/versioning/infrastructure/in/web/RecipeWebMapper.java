package com.gastrogit.versioning.infrastructure.in.web;

import com.gastrogit.api.generated.model.WebBranchResponse;
import com.gastrogit.api.generated.model.WebCommitDetailResponse;
import com.gastrogit.api.generated.model.WebCommitSummaryResponse;
import com.gastrogit.api.generated.model.WebCookingMetadata;
import com.gastrogit.api.generated.model.WebCookingStep;
import com.gastrogit.api.generated.model.WebCreateRecipeRequest;
import com.gastrogit.api.generated.model.WebDifficulty;
import com.gastrogit.api.generated.model.WebMediaRef;
import com.gastrogit.api.generated.model.WebQuantity;
import com.gastrogit.api.generated.model.WebRecipeDetailResponse;
import com.gastrogit.api.generated.model.WebRecipeIngredient;
import com.gastrogit.api.generated.model.WebRecipePageResponse;
import com.gastrogit.api.generated.model.WebRecipeSnapshot;
import com.gastrogit.api.generated.model.WebRecipeSummaryResponse;
import com.gastrogit.api.generated.model.WebRecipeVisibility;
import com.gastrogit.api.generated.model.WebTemperature;
import com.gastrogit.api.generated.model.WebTemperatureUnit;
import com.gastrogit.kitchen.domain.exception.InvalidRecipeSnapshotException;
import com.gastrogit.kitchen.domain.model.CookingMetadata;
import com.gastrogit.kitchen.domain.model.CookingStep;
import com.gastrogit.kitchen.domain.model.Difficulty;
import com.gastrogit.kitchen.domain.model.IngredientSlug;
import com.gastrogit.kitchen.domain.model.MeasuredQuantity;
import com.gastrogit.kitchen.domain.model.MediaRef;
import com.gastrogit.kitchen.domain.model.Quantity;
import com.gastrogit.kitchen.domain.model.RecipeIngredient;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.kitchen.domain.model.StepId;
import com.gastrogit.kitchen.domain.model.Temperature;
import com.gastrogit.kitchen.domain.model.TemperatureUnit;
import com.gastrogit.kitchen.domain.model.Unit;
import com.gastrogit.kitchen.domain.model.UnmeasuredQuantity;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.versioning.application.port.in.CreateRecipePort.CreateRecipeCommand;
import com.gastrogit.versioning.application.port.in.CreateRecipePort.RecipeDetailView;
import com.gastrogit.versioning.application.port.in.ListRecipesPort.RecipePage;
import com.gastrogit.versioning.application.port.in.ListRecipesPort.RecipeSummaryView;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.Commit;
import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import java.net.URI;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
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
        MediaRef coverPhoto = toMediaRefDomain(web.getCoverPhoto());

        return new RecipeSnapshot(ingredients, steps, metadata, coverPhoto);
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
        response.setOwnerAvatar(toAvatarMediaRef(view.ownerAvatarMediaId(), view.signedMediaUrls()));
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
        response.setCoverPhoto(toMediaRefResponse(view.coverPhoto(), view.signedMediaUrls()));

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
        response.setOwnerAvatar(toAvatarMediaRef(view.ownerAvatarMediaId(), view.signedMediaUrls()));
        response.setName(recipe.getName());
        response.setSlug(recipe.getSlug().getValue());
        response.setDescription(recipe.getDescription());
        response.setVisibility(
                WebRecipeVisibility.fromValue(recipe.getVisibility().name()));
        response.setDefaultBranchId(recipe.getDefaultBranchId());
        response.setCoverPhoto(toMediaRefResponse(view.coverPhoto(), view.signedMediaUrls()));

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

    public WebRecipeSnapshot toSnapshotResponse(RecipeSnapshot snapshot) {
        return toSnapshotResponse(snapshot, Map.of());
    }

    public WebRecipeSnapshot toSnapshotResponse(RecipeSnapshot snapshot, Map<UUID, SignedMediaUrl> signedMediaUrls) {
        if (snapshot == null) {
            return null;
        }

        List<WebRecipeIngredient> ingredients = snapshot.getIngredients() != null
                ? snapshot.getIngredients().stream()
                        .map(this::toIngredientResponse)
                        .toList()
                : List.of();

        List<WebCookingStep> steps = snapshot.getSteps() != null
                ? snapshot.getSteps().stream()
                        .map(step -> toStepResponse(step, signedMediaUrls))
                        .toList()
                : List.of();

        WebCookingMetadata metadata =
                snapshot.getMetadata() != null ? toMetadataResponse(snapshot.getMetadata()) : null;

        WebRecipeSnapshot web = new WebRecipeSnapshot(ingredients, steps, metadata);
        web.setCoverPhoto(toMediaRefResponse(snapshot.getCoverPhoto(), signedMediaUrls));
        return web;
    }

    public WebCommitDetailResponse toCommitDetailResponse(Commit commit) {
        return toCommitDetailResponse(commit, Map.of());
    }

    public WebCommitDetailResponse toCommitDetailResponse(Commit commit, Map<UUID, SignedMediaUrl> signedMediaUrls) {
        if (commit == null) {
            return null;
        }

        WebCommitDetailResponse response = new WebCommitDetailResponse();
        response.setId(commit.getId());
        response.setRecipeId(commit.getRecipeId());
        response.setAuthorId(commit.getAuthorId());
        response.setParentId(commit.getParentId());
        response.setMergeParentId(commit.getMergeParentId());
        if (commit.getHash() != null) {
            response.setCommitHash(commit.getHash().getValue());
        }
        response.setMessage(commit.getMessage());
        if (commit.getSnapshot() != null) {
            response.setSnapshot(toSnapshotResponse(commit.getSnapshot(), signedMediaUrls));
        }
        if (commit.getCreatedAt() != null) {
            response.setCreatedAt(commit.getCreatedAt().atOffset(ZoneOffset.UTC));
        }
        return response;
    }

    public WebBranchResponse toBranchResponse(Branch branch) {
        if (branch == null) {
            return null;
        }

        WebBranchResponse response = new WebBranchResponse();
        response.setId(branch.getId());
        response.setRecipeId(branch.getRecipeId());
        if (branch.getName() != null) {
            response.setName(branch.getName().getValue());
        }
        response.setHeadCommitId(branch.getHeadCommitId());
        if (branch.getCreatedAt() != null) {
            response.setCreatedAt(branch.getCreatedAt().atOffset(ZoneOffset.UTC));
        }
        return response;
    }

    private WebRecipeIngredient toIngredientResponse(RecipeIngredient ingredient) {
        if (ingredient == null) {
            return null;
        }

        WebQuantity quantity = null;
        if (ingredient.getQuantity() instanceof MeasuredQuantity measured) {
            quantity = new WebQuantity(measured.getUnit().getCode()).amount(measured.getAmount());
        } else if (ingredient.getQuantity() instanceof UnmeasuredQuantity unmeasured) {
            quantity = new WebQuantity(unmeasured.getUnit().getCode());
        }

        WebRecipeIngredient web = new WebRecipeIngredient(ingredient.getName(), quantity);
        if (ingredient.getSlug() != null) {
            web.setSlug(ingredient.getSlug().getValue());
        }
        web.setPreparation(ingredient.getPreparation());
        web.setOptional(ingredient.isOptional());
        web.setAnchor(ingredient.isAnchor());
        return web;
    }

    private WebCookingStep toStepResponse(CookingStep step, Map<UUID, SignedMediaUrl> signedMediaUrls) {
        if (step == null) {
            return null;
        }

        WebCookingStep web = new WebCookingStep(
                step.getId() != null ? step.getId().getValue() : null, step.getStepNumber(), step.getInstruction());
        web.setDurationSeconds(step.getDurationSeconds());
        if (step.getTemperature() != null) {
            WebTemperatureUnit unit =
                    WebTemperatureUnit.fromValue(step.getTemperature().getUnit().getCode());
            web.setTemperature(new WebTemperature(step.getTemperature().getDegrees(), unit));
        }
        web.setPhoto(toMediaRefResponse(step.getPhoto(), signedMediaUrls));
        return web;
    }

    private WebMediaRef toMediaRefResponse(MediaRef ref, Map<UUID, SignedMediaUrl> signedMediaUrls) {
        if (ref == null) {
            return null;
        }
        WebMediaRef web = new WebMediaRef(ref.getMediaId())
                .sha256(ref.getSha256())
                .width(ref.getWidth())
                .height(ref.getHeight())
                .altText(ref.getAltText());
        SignedMediaUrl signed = signedMediaUrls != null ? signedMediaUrls.get(ref.getMediaId()) : null;
        if (signed != null && signed.getUrl() != null) {
            web.setUrl(URI.create(signed.getUrl()));
            if (signed.getExpiresAt() != null) {
                web.setExpiresAt(signed.getExpiresAt().atOffset(ZoneOffset.UTC));
            }
        }
        return web;
    }

    private WebMediaRef toAvatarMediaRef(UUID avatarMediaId, Map<UUID, SignedMediaUrl> signedMediaUrls) {
        if (avatarMediaId == null || signedMediaUrls == null) {
            return null;
        }
        SignedMediaUrl signed = signedMediaUrls.get(avatarMediaId);
        if (signed == null || signed.getUrl() == null) {
            return null;
        }
        WebMediaRef web = new WebMediaRef(avatarMediaId).url(URI.create(signed.getUrl()));
        if (signed.getExpiresAt() != null) {
            web.setExpiresAt(signed.getExpiresAt().atOffset(ZoneOffset.UTC));
        }
        return web;
    }

    private MediaRef toMediaRefDomain(WebMediaRef web) {
        if (web == null) {
            return null;
        }
        return MediaRef.forReference(web.getMediaId(), web.getAltText());
    }

    private WebCookingMetadata toMetadataResponse(CookingMetadata metadata) {
        if (metadata == null) {
            return null;
        }

        WebDifficulty difficulty = metadata.getDifficulty() != null
                ? WebDifficulty.fromValue(metadata.getDifficulty().name())
                : null;

        WebCookingMetadata web = new WebCookingMetadata(
                metadata.getServings(), metadata.getPrepTimeMinutes(), metadata.getCookTimeMinutes(), difficulty);
        web.setNotes(metadata.getNotes());
        return web;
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
                .photo(toMediaRefDomain(s.getPhoto()))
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
