package com.gastrogit.versioning.infrastructure.in.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.api.generated.model.WebCommitDetailResponse;
import com.gastrogit.api.generated.model.WebCommitHistoryResponse;
import com.gastrogit.api.generated.model.WebCreateCommitRequest;
import com.gastrogit.api.generated.model.WebRecipeSnapshot;
import com.gastrogit.identity.domain.exception.AuthenticationFailedException;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.versioning.application.port.in.CreateCommitPort;
import com.gastrogit.versioning.application.port.in.CreateCommitPort.CommitResult;
import com.gastrogit.versioning.application.port.in.CreateCommitPort.CreateCommitCommand;
import com.gastrogit.versioning.application.port.in.GetCommitHistoryPort;
import com.gastrogit.versioning.application.port.in.GetCommitHistoryPort.CommitHistoryPage;
import com.gastrogit.versioning.application.port.in.GetCommitHistoryPort.HistoryQuery;
import com.gastrogit.versioning.application.port.in.GetCommitPort;
import com.gastrogit.versioning.application.port.in.GetCommitPort.CommitView;
import com.gastrogit.versioning.domain.model.Branch;
import com.gastrogit.versioning.domain.model.BranchName;
import com.gastrogit.versioning.domain.model.Commit;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.jwt.Jwt;

class CommitControllerTest {

    private final CreateCommitPort createCommitPort = mock(CreateCommitPort.class);
    private final GetCommitPort getCommitPort = mock(GetCommitPort.class);
    private final GetCommitHistoryPort getCommitHistoryPort = mock(GetCommitHistoryPort.class);
    private final RecipeWebMapper recipeWebMapper = mock(RecipeWebMapper.class);

    private final CommitController controller =
            new CommitController(createCommitPort, getCommitPort, getCommitHistoryPort, recipeWebMapper);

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
    @DisplayName("Should create commit successfully on branch specified in body")
    void shouldCreateCommitSuccessfully() {
        authenticateWith(userId);

        UUID expectedHeadId = UUID.randomUUID();
        WebRecipeSnapshot webSnapshot = new WebRecipeSnapshot();
        WebCreateCommitRequest request =
                new WebCreateCommitRequest(expectedHeadId, "New commit", webSnapshot).branchName("main");

        Commit commit = mock(Commit.class);
        Branch branch = mock(Branch.class);
        Map<UUID, SignedMediaUrl> signedUrls = Map.of(
                UUID.randomUUID(),
                new SignedMediaUrl("https://cdn.example.com/1.webp", Instant.parse("2026-12-26T22:00:00Z")));
        CommitResult commitResult = new CommitResult(commit, "oscar", branch, false, signedUrls);
        WebCommitDetailResponse responseDto = new WebCommitDetailResponse();

        when(createCommitPort.createCommit(any())).thenReturn(commitResult);
        when(recipeWebMapper.toCommitDetailResponse(commit, signedUrls)).thenReturn(responseDto);

        ResponseEntity<WebCommitDetailResponse> response = controller.createCommit("oscar", "carbonara", request);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.CREATED);
        assertThat(response.getBody()).isSameAs(responseDto);

        ArgumentCaptor<CreateCommitCommand> captor = ArgumentCaptor.forClass(CreateCommitCommand.class);
        verify(createCommitPort).createCommit(captor.capture());
        assertThat(captor.getValue().ownerHandle()).isEqualTo("oscar");
        assertThat(captor.getValue().recipeSlug()).isEqualTo("carbonara");
        assertThat(captor.getValue().authorId()).isEqualTo(userId);
        assertThat(captor.getValue().branchName()).isEqualTo("main");
        assertThat(captor.getValue().expectedHeadCommitId()).isEqualTo(expectedHeadId);
    }

    @Test
    @DisplayName("Should create commit on branch path parameter")
    void shouldCreateCommitOnBranchPath() {
        authenticateWith(userId);

        UUID expectedHeadId = UUID.randomUUID();
        WebRecipeSnapshot webSnapshot = new WebRecipeSnapshot();
        WebCreateCommitRequest request = new WebCreateCommitRequest(expectedHeadId, "Branch commit", webSnapshot);

        Commit commit = mock(Commit.class);
        Branch branch = mock(Branch.class);
        Map<UUID, SignedMediaUrl> signedUrls = Map.of(
                UUID.randomUUID(),
                new SignedMediaUrl("https://cdn.example.com/2.webp", Instant.parse("2026-12-26T22:00:00Z")));
        CommitResult commitResult = new CommitResult(commit, "oscar", branch, false, signedUrls);
        WebCommitDetailResponse responseDto = new WebCommitDetailResponse();

        when(createCommitPort.createCommit(any())).thenReturn(commitResult);
        when(recipeWebMapper.toCommitDetailResponse(commit, signedUrls)).thenReturn(responseDto);

        ResponseEntity<WebCommitDetailResponse> response =
                controller.createCommitOnBranch("oscar", "carbonara", "exp/more-pepper", request);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.CREATED);
        assertThat(response.getBody()).isSameAs(responseDto);

        ArgumentCaptor<CreateCommitCommand> captor = ArgumentCaptor.forClass(CreateCommitCommand.class);
        verify(createCommitPort).createCommit(captor.capture());
        assertThat(captor.getValue().branchName()).isEqualTo("exp/more-pepper");
    }

    @Test
    @DisplayName("Should throw AuthenticationFailedException when creating commit unauthenticated")
    void shouldThrowAuthenticationFailedExceptionWhenUnauthenticated() {
        WebCreateCommitRequest request = new WebCreateCommitRequest(UUID.randomUUID(), "Msg", new WebRecipeSnapshot());

        assertThatThrownBy(() -> controller.createCommit("oscar", "carbonara", request))
                .isInstanceOf(AuthenticationFailedException.class);
    }

    @Test
    @DisplayName("Should get commit by reference successfully")
    void shouldGetCommitSuccessfully() {
        Commit commit = mock(Commit.class);
        Map<UUID, SignedMediaUrl> signedUrls = Map.of(
                UUID.randomUUID(),
                new SignedMediaUrl("https://cdn.example.com/3.webp", Instant.parse("2026-12-26T22:00:00Z")));
        CommitView view = new CommitView(commit, "oscar", signedUrls);
        WebCommitDetailResponse responseDto = new WebCommitDetailResponse();

        when(getCommitPort.getCommit("oscar", "carbonara", "commit-ref-123", null))
                .thenReturn(view);
        when(recipeWebMapper.toCommitDetailResponse(commit, signedUrls)).thenReturn(responseDto);

        ResponseEntity<WebCommitDetailResponse> response = controller.getCommit("oscar", "carbonara", "commit-ref-123");

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getBody()).isSameAs(responseDto);
    }

    @Test
    @DisplayName("Should get recipe history successfully")
    void shouldGetRecipeHistorySuccessfully() {
        Branch branch = Branch.builder()
                .id(UUID.randomUUID())
                .recipeId(UUID.randomUUID())
                .name(BranchName.MAIN)
                .headCommitId(UUID.randomUUID())
                .createdAt(Instant.now())
                .build();
        Commit commit = mock(Commit.class);
        GetCommitHistoryPort.CommitSummaryView item = new GetCommitHistoryPort.CommitSummaryView(commit, "oscar");
        CommitHistoryPage page = new CommitHistoryPage(List.of(item), List.of(branch), "cursor-next", true);

        when(getCommitHistoryPort.getHistory(any(HistoryQuery.class))).thenReturn(page);

        ResponseEntity<WebCommitHistoryResponse> response =
                controller.getRecipeHistory("oscar", "carbonara", "main", true, "cur", 10);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getBody()).isNotNull();
        assertThat(response.getBody().getNextCursor()).isEqualTo("cursor-next");
        assertThat(response.getBody().getHasMore()).isTrue();
    }
}
