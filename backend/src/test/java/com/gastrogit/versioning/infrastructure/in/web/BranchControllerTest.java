package com.gastrogit.versioning.infrastructure.in.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.api.generated.model.WebBranchResponse;
import com.gastrogit.api.generated.model.WebCreateBranchRequest;
import com.gastrogit.identity.domain.exception.AuthenticationFailedException;
import com.gastrogit.versioning.application.port.in.CreateBranchPort;
import com.gastrogit.versioning.application.port.in.DeleteBranchPort;
import com.gastrogit.versioning.application.port.in.ListBranchesPort;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.BranchName;
import java.time.Instant;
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

class BranchControllerTest {

    private final CreateBranchPort createBranchPort = mock(CreateBranchPort.class);
    private final ListBranchesPort listBranchesPort = mock(ListBranchesPort.class);
    private final DeleteBranchPort deleteBranchPort = mock(DeleteBranchPort.class);
    private final RecipeWebMapper recipeWebMapper = mock(RecipeWebMapper.class);

    private final BranchController controller = new BranchController(
            createBranchPort, listBranchesPort, deleteBranchPort, recipeWebMapper);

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
    @DisplayName("Should create branch successfully and return 201 Created")
    void shouldCreateBranchSuccessfully() {
        authenticateWith(userId);

        UUID sourceCommitId = UUID.randomUUID();
        WebCreateBranchRequest request = new WebCreateBranchRequest("exp/more-pepper", sourceCommitId);

        Branch branch = Branch.builder()
                .id(UUID.randomUUID())
                .recipeId(UUID.randomUUID())
                .name(BranchName.of("exp/more-pepper"))
                .headCommitId(sourceCommitId)
                .createdAt(Instant.now())
                .build();
        WebBranchResponse responseDto = new WebBranchResponse();

        when(createBranchPort.createBranch("oscar", "carbonara", userId, "exp/more-pepper", sourceCommitId))
                .thenReturn(branch);
        when(recipeWebMapper.toBranchResponse(branch)).thenReturn(responseDto);

        ResponseEntity<WebBranchResponse> response = controller.createBranch("oscar", "carbonara", request);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.CREATED);
        assertThat(response.getBody()).isSameAs(responseDto);
        verify(createBranchPort).createBranch("oscar", "carbonara", userId, "exp/more-pepper", sourceCommitId);
    }

    @Test
    @DisplayName("Should throw AuthenticationFailedException when creating branch unauthenticated")
    void shouldThrowAuthenticationFailedExceptionWhenCreatingBranchUnauthenticated() {
        WebCreateBranchRequest request = new WebCreateBranchRequest("exp/more-pepper", UUID.randomUUID());

        assertThatThrownBy(() -> controller.createBranch("oscar", "carbonara", request))
                .isInstanceOf(AuthenticationFailedException.class);
    }

    @Test
    @DisplayName("Should list branches successfully and return 200 OK")
    void shouldListBranchesSuccessfully() {
        Branch branch = Branch.builder()
                .id(UUID.randomUUID())
                .recipeId(UUID.randomUUID())
                .name(BranchName.MAIN)
                .headCommitId(UUID.randomUUID())
                .createdAt(Instant.now())
                .build();
        WebBranchResponse responseDto = new WebBranchResponse();

        when(listBranchesPort.listBranches("oscar", "carbonara", null)).thenReturn(List.of(branch));
        when(recipeWebMapper.toBranchResponse(branch)).thenReturn(responseDto);

        ResponseEntity<List<WebBranchResponse>> response = controller.listBranches("oscar", "carbonara");

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getBody()).containsExactly(responseDto);
    }

    @Test
    @DisplayName("Should delete branch successfully and return 204 No Content")
    void shouldDeleteBranchSuccessfully() {
        authenticateWith(userId);

        ResponseEntity<Void> response = controller.deleteBranch("oscar", "carbonara", "exp/more-pepper");

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.NO_CONTENT);
        verify(deleteBranchPort).deleteBranch("oscar", "carbonara", userId, "exp/more-pepper");
    }

    @Test
    @DisplayName("Should throw AuthenticationFailedException when deleting branch unauthenticated")
    void shouldThrowAuthenticationFailedExceptionWhenDeletingBranchUnauthenticated() {
        assertThatThrownBy(() -> controller.deleteBranch("oscar", "carbonara", "exp/more-pepper"))
                .isInstanceOf(AuthenticationFailedException.class);
    }
}
