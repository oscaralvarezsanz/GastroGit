package com.gastrogit.versioning.infrastructure.in.web;

import com.gastrogit.api.generated.BranchesApi;
import com.gastrogit.api.generated.model.WebBranchResponse;
import com.gastrogit.api.generated.model.WebCreateBranchRequest;
import com.gastrogit.identity.domain.exception.AuthenticationFailedException;
import com.gastrogit.versioning.application.port.in.CreateBranchPort;
import com.gastrogit.versioning.application.port.in.DeleteBranchPort;
import com.gastrogit.versioning.application.port.in.ListBranchesPort;
import com.gastrogit.versioning.domain.model.Branch;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class BranchController implements BranchesApi {

    private final CreateBranchPort createBranchPort;
    private final ListBranchesPort listBranchesPort;
    private final DeleteBranchPort deleteBranchPort;
    private final RecipeWebMapper recipeWebMapper;

    public BranchController(
            CreateBranchPort createBranchPort,
            ListBranchesPort listBranchesPort,
            DeleteBranchPort deleteBranchPort,
            RecipeWebMapper recipeWebMapper) {
        this.createBranchPort = createBranchPort;
        this.listBranchesPort = listBranchesPort;
        this.deleteBranchPort = deleteBranchPort;
        this.recipeWebMapper = recipeWebMapper;
    }

    @Override
    public ResponseEntity<WebBranchResponse> createBranch(
            String ownerHandle, String recipeSlug, WebCreateBranchRequest request) {
        UUID requesterId = extractAuthenticatedUserId();
        Branch branch = createBranchPort.createBranch(
                ownerHandle, recipeSlug, requesterId, request.getName(), request.getSourceCommitId());
        return ResponseEntity.status(HttpStatus.CREATED).body(recipeWebMapper.toBranchResponse(branch));
    }

    @Override
    public ResponseEntity<List<WebBranchResponse>> listBranches(String ownerHandle, String recipeSlug) {
        UUID requesterId = extractOptionalUserId();
        List<Branch> branches = listBranchesPort.listBranches(ownerHandle, recipeSlug, requesterId);
        List<WebBranchResponse> response = branches.stream()
                .map(recipeWebMapper::toBranchResponse)
                .toList();
        return ResponseEntity.ok(response);
    }

    @Override
    public ResponseEntity<Void> deleteBranch(String ownerHandle, String recipeSlug, String name) {
        UUID requesterId = extractAuthenticatedUserId();
        deleteBranchPort.deleteBranch(ownerHandle, recipeSlug, requesterId, name);
        return ResponseEntity.noContent().build();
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
