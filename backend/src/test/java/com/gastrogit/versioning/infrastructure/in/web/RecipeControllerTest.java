package com.gastrogit.versioning.infrastructure.in.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.api.generated.model.WebCreateRecipeRequest;
import com.gastrogit.api.generated.model.WebRecipeDetailResponse;
import com.gastrogit.api.generated.model.WebRecipePageResponse;
import com.gastrogit.api.generated.model.WebRecipeSnapshot;
import com.gastrogit.api.generated.model.WebRecipeVisibility;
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
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.jwt.Jwt;

class RecipeControllerTest {

    private final CreateRecipePort createRecipePort = mock(CreateRecipePort.class);
    private final GetRecipePort getRecipePort = mock(GetRecipePort.class);
    private final ListRecipesPort listRecipesPort = mock(ListRecipesPort.class);
    private final UpdateRecipeVisibilityPort updateRecipeVisibilityPort = mock(UpdateRecipeVisibilityPort.class);
    private final DeleteRecipePort deleteRecipePort = mock(DeleteRecipePort.class);
    private final RecipeWebMapper recipeWebMapper = mock(RecipeWebMapper.class);

    private final RecipeController controller = new RecipeController(
            createRecipePort,
            getRecipePort,
            listRecipesPort,
            updateRecipeVisibilityPort,
            deleteRecipePort,
            recipeWebMapper);

    private UUID userId;

    @BeforeEach
    void setUp() {
        userId = UUID.randomUUID();
    }

    @AfterEach
    void tearDown() {
        SecurityContextHolder.clearContext();
    }

    private void authenticateWith(UUID id) {
        Jwt jwt = mock(Jwt.class);
        when(jwt.getSubject()).thenReturn(id.toString());
        Authentication auth = mock(Authentication.class);
        when(auth.getPrincipal()).thenReturn(jwt);
        SecurityContext context = mock(SecurityContext.class);
        when(context.getAuthentication()).thenReturn(auth);
        SecurityContextHolder.setContext(context);
    }

    @Test
    @DisplayName("Should create recipe successfully and return 201 Created")
    void shouldCreateRecipeSuccessfully() {
        authenticateWith(userId);

        WebCreateRecipeRequest request =
                new WebCreateRecipeRequest("Carbonara", WebRecipeVisibility.PUBLIC, new WebRecipeSnapshot());
        CreateRecipeCommand command = mock(CreateRecipeCommand.class);
        RecipeDetailView view = mock(RecipeDetailView.class);
        WebRecipeDetailResponse responseBody = new WebRecipeDetailResponse();

        when(recipeWebMapper.toCommand(userId, request)).thenReturn(command);
        when(createRecipePort.createRecipe(command)).thenReturn(view);
        when(recipeWebMapper.toRecipeDetailResponse(view)).thenReturn(responseBody);

        ResponseEntity<WebRecipeDetailResponse> response = controller.createRecipe(request);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.CREATED);
        assertThat(response.getBody()).isSameAs(responseBody);
        verify(createRecipePort).createRecipe(command);
    }

    @Test
    @DisplayName("Should throw AuthenticationFailedException when user is not authenticated")
    void shouldThrowAuthenticationFailedWhenUnauthenticated() {
        SecurityContextHolder.clearContext();
        WebCreateRecipeRequest request =
                new WebCreateRecipeRequest("Carbonara", WebRecipeVisibility.PUBLIC, new WebRecipeSnapshot());

        assertThatThrownBy(() -> controller.createRecipe(request))
                .isInstanceOf(AuthenticationFailedException.class)
                .hasMessageContaining("Authentication required");
    }

    @Test
    @DisplayName("Should throw AuthenticationFailedException when JWT subject is invalid UUID")
    void shouldThrowAuthenticationFailedWhenSubjectIsInvalidUuid() {
        Jwt jwt = mock(Jwt.class);
        when(jwt.getSubject()).thenReturn("not-a-uuid");
        Authentication auth = mock(Authentication.class);
        when(auth.getPrincipal()).thenReturn(jwt);
        SecurityContext context = mock(SecurityContext.class);
        when(context.getAuthentication()).thenReturn(auth);
        SecurityContextHolder.setContext(context);

        WebCreateRecipeRequest request =
                new WebCreateRecipeRequest("Carbonara", WebRecipeVisibility.PUBLIC, new WebRecipeSnapshot());

        assertThatThrownBy(() -> controller.createRecipe(request))
                .isInstanceOf(AuthenticationFailedException.class)
                .hasMessageContaining("Invalid subject claim in access token");
    }

    @Test
    @DisplayName("Should get recipe for authenticated user and return 200 OK")
    void shouldGetRecipeForAuthenticatedUser() {
        authenticateWith(userId);

        RecipeDetailView view = mock(RecipeDetailView.class);
        WebRecipeDetailResponse responseBody = new WebRecipeDetailResponse();
        when(getRecipePort.getByOwnerAndSlug("oscar", "carbonara", userId)).thenReturn(view);
        when(recipeWebMapper.toRecipeDetailResponse(view)).thenReturn(responseBody);

        ResponseEntity<WebRecipeDetailResponse> response = controller.getRecipe("oscar", "carbonara");

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getBody()).isSameAs(responseBody);
        verify(getRecipePort).getByOwnerAndSlug("oscar", "carbonara", userId);
    }

    @Test
    @DisplayName("Should get recipe for anonymous user with null requesterId")
    void shouldGetRecipeForAnonymousUser() {
        SecurityContextHolder.clearContext();

        RecipeDetailView view = mock(RecipeDetailView.class);
        WebRecipeDetailResponse responseBody = new WebRecipeDetailResponse();
        when(getRecipePort.getByOwnerAndSlug("oscar", "carbonara", null)).thenReturn(view);
        when(recipeWebMapper.toRecipeDetailResponse(view)).thenReturn(responseBody);

        ResponseEntity<WebRecipeDetailResponse> response = controller.getRecipe("oscar", "carbonara");

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getBody()).isSameAs(responseBody);
        verify(getRecipePort).getByOwnerAndSlug("oscar", "carbonara", null);
    }

    @Test
    @DisplayName("Should update recipe visibility and return 200 OK")
    void shouldUpdateRecipeVisibility() {
        authenticateWith(userId);

        WebUpdateVisibilityRequest request = new WebUpdateVisibilityRequest(WebRecipeVisibility.PRIVATE);
        RecipeDetailView view = mock(RecipeDetailView.class);
        WebRecipeDetailResponse responseBody = new WebRecipeDetailResponse();

        when(recipeWebMapper.toDomain(WebRecipeVisibility.PRIVATE)).thenReturn(RecipeVisibility.PRIVATE);
        when(updateRecipeVisibilityPort.updateVisibility("oscar", "carbonara", userId, RecipeVisibility.PRIVATE))
                .thenReturn(view);
        when(recipeWebMapper.toRecipeDetailResponse(view)).thenReturn(responseBody);

        ResponseEntity<WebRecipeDetailResponse> response =
                controller.updateRecipeVisibility("oscar", "carbonara", request);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getBody()).isSameAs(responseBody);
        verify(updateRecipeVisibilityPort).updateVisibility("oscar", "carbonara", userId, RecipeVisibility.PRIVATE);
    }

    @Test
    @DisplayName("Should delete recipe and return 204 No Content")
    void shouldDeleteRecipe() {
        authenticateWith(userId);

        ResponseEntity<Void> response = controller.deleteRecipe("oscar", "carbonara");

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.NO_CONTENT);
        verify(deleteRecipePort).deleteRecipe("oscar", "carbonara", userId);
    }

    @Test
    @DisplayName("Should list my recipes with default limit 20 when limit is null")
    void shouldListMyRecipesWithDefaultLimit() {
        authenticateWith(userId);

        RecipePage page = new RecipePage(List.of(), null, false);
        WebRecipePageResponse responseBody = new WebRecipePageResponse();
        when(listRecipesPort.listMyRecipes(userId, "cursor123", 20)).thenReturn(page);
        when(recipeWebMapper.toRecipePageResponse(page)).thenReturn(responseBody);

        ResponseEntity<WebRecipePageResponse> response = controller.listMyRecipes("cursor123", null);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getBody()).isSameAs(responseBody);
        verify(listRecipesPort).listMyRecipes(userId, "cursor123", 20);
    }

    @Test
    @DisplayName("Should list user recipes with explicit limit and optional requester")
    void shouldListUserRecipesWithExplicitLimit() {
        authenticateWith(userId);

        RecipePage page = new RecipePage(List.of(), "nextCursor", true);
        WebRecipePageResponse responseBody = new WebRecipePageResponse();
        when(listRecipesPort.listUserRecipes("alice", userId, "start", 10)).thenReturn(page);
        when(recipeWebMapper.toRecipePageResponse(page)).thenReturn(responseBody);

        ResponseEntity<WebRecipePageResponse> response = controller.listUserRecipes("alice", "start", 10);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getBody()).isSameAs(responseBody);
        verify(listRecipesPort).listUserRecipes("alice", userId, "start", 10);
    }
}
