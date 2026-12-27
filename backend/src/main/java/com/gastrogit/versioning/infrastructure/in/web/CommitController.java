package com.gastrogit.versioning.infrastructure.in.web;

import com.gastrogit.api.generated.CommitsApi;
import com.gastrogit.api.generated.model.WebCommitDetailResponse;
import com.gastrogit.api.generated.model.WebCommitHistoryResponse;
import com.gastrogit.api.generated.model.WebCreateCommitRequest;
import com.gastrogit.identity.domain.exception.AuthenticationFailedException;
import com.gastrogit.kitchen.domain.model.RecipeSnapshot;
import com.gastrogit.versioning.application.port.in.CreateCommitPort;
import com.gastrogit.versioning.application.port.in.CreateCommitPort.CommitResult;
import com.gastrogit.versioning.application.port.in.CreateCommitPort.CreateCommitCommand;
import com.gastrogit.versioning.application.port.in.GetCommitHistoryPort;
import com.gastrogit.versioning.application.port.in.GetCommitHistoryPort.CommitHistoryPage;
import com.gastrogit.versioning.application.port.in.GetCommitHistoryPort.HistoryQuery;
import com.gastrogit.versioning.application.port.in.GetCommitPort;
import com.gastrogit.versioning.application.port.in.GetCommitPort.CommitView;
import com.gastrogit.versioning.domain.model.BranchName;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.Timer;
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
public class CommitController implements CommitsApi {

    private final CreateCommitPort createCommitPort;
    private final GetCommitPort getCommitPort;
    private final GetCommitHistoryPort getCommitHistoryPort;
    private final RecipeWebMapper recipeWebMapper;
    private final MeterRegistry meterRegistry;

    public CommitController(
            CreateCommitPort createCommitPort,
            GetCommitPort getCommitPort,
            GetCommitHistoryPort getCommitHistoryPort,
            RecipeWebMapper recipeWebMapper) {
        this(createCommitPort, getCommitPort, getCommitHistoryPort, recipeWebMapper, new SimpleMeterRegistry());
    }

    @Autowired
    public CommitController(
            CreateCommitPort createCommitPort,
            GetCommitPort getCommitPort,
            GetCommitHistoryPort getCommitHistoryPort,
            RecipeWebMapper recipeWebMapper,
            MeterRegistry meterRegistry) {
        this.createCommitPort = createCommitPort;
        this.getCommitPort = getCommitPort;
        this.getCommitHistoryPort = getCommitHistoryPort;
        this.recipeWebMapper = recipeWebMapper;
        this.meterRegistry = meterRegistry;
    }

    @Override
    public ResponseEntity<WebCommitDetailResponse> createCommit(
            String ownerHandle, String recipeSlug, WebCreateCommitRequest request) {
        UUID authorId = extractAuthenticatedUserId();
        String targetBranch = request.getBranchName() != null ? request.getBranchName() : BranchName.MAIN.getValue();
        RecipeSnapshot snapshot = recipeWebMapper.toDomain(request.getSnapshot());

        CreateCommitCommand command = new CreateCommitCommand(
                ownerHandle,
                recipeSlug,
                authorId,
                targetBranch,
                request.getExpectedHeadCommitId(),
                request.getMessage(),
                snapshot);

        CommitResult result = createCommitPort.createCommit(command);
        meterRegistry.counter("gastrogit.commits.created").increment();
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(recipeWebMapper.toCommitDetailResponse(result.commit(), result.signedMediaUrls()));
    }

    @Override
    public ResponseEntity<WebCommitDetailResponse> createCommitOnBranch(
            String ownerHandle, String recipeSlug, String branchName, WebCreateCommitRequest request) {
        UUID authorId = extractAuthenticatedUserId();
        RecipeSnapshot snapshot = recipeWebMapper.toDomain(request.getSnapshot());

        CreateCommitCommand command = new CreateCommitCommand(
                ownerHandle,
                recipeSlug,
                authorId,
                branchName,
                request.getExpectedHeadCommitId(),
                request.getMessage(),
                snapshot);

        CommitResult result = createCommitPort.createCommit(command);
        meterRegistry.counter("gastrogit.commits.created").increment();
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(recipeWebMapper.toCommitDetailResponse(result.commit(), result.signedMediaUrls()));
    }

    @Override
    public ResponseEntity<WebCommitDetailResponse> getCommit(String ownerHandle, String recipeSlug, String commitRef) {
        UUID requesterId = extractOptionalUserId();
        CommitView view = getCommitPort.getCommit(ownerHandle, recipeSlug, commitRef, requesterId);
        return ResponseEntity.ok(recipeWebMapper.toCommitDetailResponse(view.commit(), view.signedMediaUrls()));
    }

    @Override
    public ResponseEntity<WebCommitHistoryResponse> getRecipeHistory(
            String ownerHandle,
            String recipeSlug,
            String branch,
            Boolean firstParentOnly,
            String cursor,
            Integer limit) {
        UUID requesterId = extractOptionalUserId();
        int resolvedLimit = (limit != null) ? limit : 20;
        boolean resolvedFirstParent = Boolean.TRUE.equals(firstParentOnly);

        HistoryQuery query = new HistoryQuery(
                ownerHandle, recipeSlug, requesterId, branch, resolvedFirstParent, cursor, resolvedLimit);
        Timer.Sample sample = Timer.start(meterRegistry);
        CommitHistoryPage page;
        try {
            page = getCommitHistoryPort.getHistory(query);
        } finally {
            sample.stop(meterRegistry.timer(
                    "gastrogit.history.traversal.duration", "firstParentOnly", String.valueOf(resolvedFirstParent)));
        }

        WebCommitHistoryResponse response = new WebCommitHistoryResponse();
        if (page.items() != null) {
            response.setCommits(page.items().stream()
                    .map(item -> recipeWebMapper.toCommitSummaryResponse(item.commit()))
                    .toList());
        }
        if (page.branches() != null) {
            response.setBranches(page.branches().stream()
                    .map(recipeWebMapper::toBranchResponse)
                    .toList());
        }
        response.setNextCursor(page.nextCursor());
        response.setHasMore(page.hasMore());

        return ResponseEntity.ok(response);
    }

    private UUID extractAuthenticatedUserId() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !(authentication.getPrincipal() instanceof Jwt jwt)) {
            throw new AuthenticationFailedException("User is not authenticated");
        }
        return UUID.fromString(jwt.getSubject());
    }

    private UUID extractOptionalUserId() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !(authentication.getPrincipal() instanceof Jwt jwt)) {
            return null;
        }
        try {
            return UUID.fromString(jwt.getSubject());
        } catch (IllegalArgumentException e) {
            return null;
        }
    }
}
