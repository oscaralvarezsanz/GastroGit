package com.gastrogit.versioning.infrastructure.in.web;

import com.gastrogit.api.generated.RecipesApi;
import com.gastrogit.api.generated.model.WebCreateRecipeRequest;
import com.gastrogit.api.generated.model.WebRecipeDetailResponse;
import com.gastrogit.api.generated.model.WebRecipePageResponse;
import com.gastrogit.api.generated.model.WebUpdateVisibilityRequest;
import com.gastrogit.identity.domain.exception.AuthenticationFailedException;
import com.gastrogit.versioning.application.port.in.CreateRecipePort;
import com.gastrogit.versioning.application.port.in.CreateRecipePort.CreateRecipeCommand;
import com.gastrogit.versioning.application.port.in.CreateRecipePort.RecipeDetailView;
import com.gastrogit.versioning.application.port.in.DeleteRecipePort;
import com.gastrogit.versioning.application.port.in.GetRecipePort;
import com.gastrogit.versioning.application.port.in.ListRecipesPort;
import com.gastrogit.versioning.application.port.in.ListRecipesPort.RecipePage;
import com.gastrogit.versioning.application.port.in.UpdateRecipeVisibilityPort;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.simple.SimpleMeterRegistry;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class RecipeController implements RecipesApi {

    private final CreateRecipePort createRecipePort;
    private final GetRecipePort getRecipePort;
    private final ListRecipesPort listRecipesPort;
    private final UpdateRecipeVisibilityPort updateRecipeVisibilityPort;
    private final DeleteRecipePort deleteRecipePort;
    private final RecipeWebMapper recipeWebMapper;
    private final MeterRegistry meterRegistry;

    public RecipeController(
            CreateRecipePort createRecipePort,
            GetRecipePort getRecipePort,
            ListRecipesPort listRecipesPort,
            UpdateRecipeVisibilityPort updateRecipeVisibilityPort,
            DeleteRecipePort deleteRecipePort,
            RecipeWebMapper recipeWebMapper) {
        this(
                createRecipePort,
                getRecipePort,
                listRecipesPort,
                updateRecipeVisibilityPort,
                deleteRecipePort,
                recipeWebMapper,
                new SimpleMeterRegistry());
    }

    @Autowired
    public RecipeController(
            CreateRecipePort createRecipePort,
            GetRecipePort getRecipePort,
            ListRecipesPort listRecipesPort,
            UpdateRecipeVisibilityPort updateRecipeVisibilityPort,
            DeleteRecipePort deleteRecipePort,
            RecipeWebMapper recipeWebMapper,
            MeterRegistry meterRegistry) {
        this.createRecipePort = createRecipePort;
        this.getRecipePort = getRecipePort;
        this.listRecipesPort = listRecipesPort;
        this.updateRecipeVisibilityPort = updateRecipeVisibilityPort;
        this.deleteRecipePort = deleteRecipePort;
        this.recipeWebMapper = recipeWebMapper;
        this.meterRegistry = meterRegistry;
    }

    @Override
    public ResponseEntity<WebRecipeDetailResponse> createRecipe(WebCreateRecipeRequest request) {
        UUID ownerId = extractAuthenticatedUserId();
        CreateRecipeCommand command = recipeWebMapper.toCommand(ownerId, request);
        RecipeDetailView view = createRecipePort.createRecipe(command);
        String visibilityTag = command.visibility() != null
                ? command.visibility().name()
                : (view.recipe() != null && view.recipe().getVisibility() != null
                        ? view.recipe().getVisibility().name()
                        : RecipeVisibility.PUBLIC.name());
        meterRegistry
                .counter("gastrogit.recipes.created", "visibility", visibilityTag)
                .increment();
        return ResponseEntity.status(HttpStatus.CREATED).body(recipeWebMapper.toRecipeDetailResponse(view));
    }

    @Override
    public ResponseEntity<WebRecipeDetailResponse> getRecipe(String ownerHandle, String recipeSlug) {
        UUID requesterId = extractOptionalUserId();
        RecipeDetailView view = getRecipePort.getByOwnerAndSlug(ownerHandle, recipeSlug, requesterId);
        return ResponseEntity.ok(recipeWebMapper.toRecipeDetailResponse(view));
    }

    @Override
    public ResponseEntity<WebRecipeDetailResponse> updateRecipeVisibility(
            String ownerHandle, String recipeSlug, WebUpdateVisibilityRequest request) {
        UUID requesterId = extractAuthenticatedUserId();
        RecipeVisibility visibility = recipeWebMapper.toDomain(request.getVisibility());
        RecipeDetailView view =
                updateRecipeVisibilityPort.updateVisibility(ownerHandle, recipeSlug, requesterId, visibility);
        return ResponseEntity.ok(recipeWebMapper.toRecipeDetailResponse(view));
    }

    @Override
    public ResponseEntity<Void> deleteRecipe(String ownerHandle, String recipeSlug) {
        UUID requesterId = extractAuthenticatedUserId();
        deleteRecipePort.deleteRecipe(ownerHandle, recipeSlug, requesterId);
        return ResponseEntity.noContent().build();
    }

    @Override
    public ResponseEntity<WebRecipePageResponse> listMyRecipes(String cursor, Integer limit) {
        UUID ownerId = extractAuthenticatedUserId();
        int resolvedLimit = (limit != null) ? limit : 20;
        RecipePage page = listRecipesPort.listMyRecipes(ownerId, cursor, resolvedLimit);
        return ResponseEntity.ok(recipeWebMapper.toRecipePageResponse(page));
    }

    @Override
    public ResponseEntity<WebRecipePageResponse> listUserRecipes(String ownerHandle, String cursor, Integer limit) {
        UUID requesterId = extractOptionalUserId();
        int resolvedLimit = (limit != null) ? limit : 20;
        RecipePage page = listRecipesPort.listUserRecipes(ownerHandle, requesterId, cursor, resolvedLimit);
        return ResponseEntity.ok(recipeWebMapper.toRecipePageResponse(page));
    }

    private UUID extractAuthenticatedUserId() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !(authentication.getPrincipal() instanceof Jwt jwt)) {
            throw new AuthenticationFailedException("Authentication required");
        }
        try {
            return UUID.fromString(jwt.getSubject());
        } catch (IllegalArgumentException e) {
            throw new AuthenticationFailedException("Invalid subject claim in access token");
        }
    }

    private UUID extractOptionalUserId() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication != null && authentication.getPrincipal() instanceof Jwt jwt) {
            try {
                return UUID.fromString(jwt.getSubject());
            } catch (IllegalArgumentException e) {
                return null;
            }
        }
        return null;
    }
}
