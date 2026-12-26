package com.gastrogit.identity.infrastructure.in.web;

import com.gastrogit.api.generated.IdentityApi;
import com.gastrogit.api.generated.model.WebAuthResponse;
import com.gastrogit.api.generated.model.WebClientPolicyResponse;
import com.gastrogit.api.generated.model.WebContentReportResponse;
import com.gastrogit.api.generated.model.WebCreateContentReportRequest;
import com.gastrogit.api.generated.model.WebLoginRequest;
import com.gastrogit.api.generated.model.WebPublicUserProfileResponse;
import com.gastrogit.api.generated.model.WebRefreshRequest;
import com.gastrogit.api.generated.model.WebRegisterRequest;
import com.gastrogit.api.generated.model.WebUpdateAvatarRequest;
import com.gastrogit.api.generated.model.WebUserDataExportResponse;
import com.gastrogit.api.generated.model.WebUserProfileResponse;
import com.gastrogit.identity.application.port.in.AuthenticateUserPort;
import com.gastrogit.identity.application.port.in.AuthenticateUserPort.LoginCommand;
import com.gastrogit.identity.application.port.in.DeleteAccountPort;
import com.gastrogit.identity.application.port.in.ExportUserDataPort;
import com.gastrogit.identity.application.port.in.GetClientPolicyPort;
import com.gastrogit.identity.application.port.in.GetUserProfilePort;
import com.gastrogit.identity.application.port.in.ManageUserBlockPort;
import com.gastrogit.identity.application.port.in.RefreshAccessTokenPort;
import com.gastrogit.identity.application.port.in.RegisterUserPort;
import com.gastrogit.identity.application.port.in.RegisterUserPort.RegisterCommand;
import com.gastrogit.identity.application.port.in.ReportContentPort;
import com.gastrogit.identity.application.port.in.ReportContentPort.ReportRecipeCommand;
import com.gastrogit.identity.application.port.in.RevokeRefreshTokenPort;
import com.gastrogit.identity.application.port.in.UpdateAvatarPort;
import com.gastrogit.identity.domain.exception.AuthenticationFailedException;
import com.gastrogit.identity.domain.exception.InvalidUserException;
import com.gastrogit.identity.domain.model.AuthTokens;
import com.gastrogit.identity.domain.model.ContentReport;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserDataExport;
import com.gastrogit.identity.infrastructure.config.JwtProperties;
import com.gastrogit.media.application.port.in.ResolveMediaUrlPort;
import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import io.micrometer.core.instrument.MeterRegistry;
import jakarta.servlet.http.HttpServletRequest;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseCookie;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class IdentityController implements IdentityApi {

    private final RegisterUserPort registerUserPort;
    private final AuthenticateUserPort authenticateUserPort;
    private final RefreshAccessTokenPort refreshAccessTokenPort;
    private final RevokeRefreshTokenPort revokeRefreshTokenPort;
    private final GetUserProfilePort getUserProfilePort;
    private final DeleteAccountPort deleteAccountPort;
    private final GetClientPolicyPort getClientPolicyPort;
    private final ManageUserBlockPort manageUserBlockPort;
    private final ReportContentPort reportContentPort;
    private final ExportUserDataPort exportUserDataPort;
    private final UpdateAvatarPort updateAvatarPort;
    private final ResolveMediaUrlPort resolveMediaUrlPort;
    private final IdentityWebMapper identityWebMapper;
    private final RefreshTokenCookieHelper cookieHelper;
    private final JwtProperties jwtProperties;
    private final HttpServletRequest httpServletRequest;
    private final MeterRegistry meterRegistry;

    public IdentityController(
            RegisterUserPort registerUserPort,
            AuthenticateUserPort authenticateUserPort,
            RefreshAccessTokenPort refreshAccessTokenPort,
            RevokeRefreshTokenPort revokeRefreshTokenPort,
            GetUserProfilePort getUserProfilePort,
            DeleteAccountPort deleteAccountPort,
            GetClientPolicyPort getClientPolicyPort,
            ManageUserBlockPort manageUserBlockPort,
            ReportContentPort reportContentPort,
            ExportUserDataPort exportUserDataPort,
            UpdateAvatarPort updateAvatarPort,
            ResolveMediaUrlPort resolveMediaUrlPort,
            IdentityWebMapper identityWebMapper,
            RefreshTokenCookieHelper cookieHelper,
            JwtProperties jwtProperties,
            HttpServletRequest httpServletRequest,
            MeterRegistry meterRegistry) {
        this.registerUserPort = registerUserPort;
        this.authenticateUserPort = authenticateUserPort;
        this.refreshAccessTokenPort = refreshAccessTokenPort;
        this.revokeRefreshTokenPort = revokeRefreshTokenPort;
        this.getUserProfilePort = getUserProfilePort;
        this.deleteAccountPort = deleteAccountPort;
        this.getClientPolicyPort = getClientPolicyPort;
        this.manageUserBlockPort = manageUserBlockPort;
        this.reportContentPort = reportContentPort;
        this.exportUserDataPort = exportUserDataPort;
        this.updateAvatarPort = updateAvatarPort;
        this.resolveMediaUrlPort = resolveMediaUrlPort;
        this.identityWebMapper = identityWebMapper;
        this.cookieHelper = cookieHelper;
        this.jwtProperties = jwtProperties;
        this.httpServletRequest = httpServletRequest;
        this.meterRegistry = meterRegistry;
    }

    @Override
    public ResponseEntity<WebAuthResponse> register(WebRegisterRequest webRegisterRequest) {
        RegisterCommand command = new RegisterCommand(
                webRegisterRequest.getHandle(), webRegisterRequest.getDisplayName(), webRegisterRequest.getPassword());
        AuthTokens tokens = registerUserPort.register(command);
        meterRegistry.counter("gastrogit.auth.registrations").increment();

        ResponseCookie cookie =
                cookieHelper.createCookie(tokens.getRefreshToken(), isSecureCookie(), jwtProperties.cookieSameSite());
        WebAuthResponse response = toAuthResponseWithAvatar(tokens);

        return ResponseEntity.status(HttpStatus.CREATED)
                .header(HttpHeaders.SET_COOKIE, cookie.toString())
                .body(response);
    }

    @Override
    public ResponseEntity<WebAuthResponse> login(WebLoginRequest webLoginRequest) {
        LoginCommand command = new LoginCommand(webLoginRequest.getHandle(), webLoginRequest.getPassword());
        AuthTokens tokens;
        try {
            tokens = authenticateUserPort.authenticate(command);
            meterRegistry.counter("gastrogit.auth.logins", "outcome", "success").increment();
        } catch (AuthenticationFailedException ex) {
            meterRegistry.counter("gastrogit.auth.logins", "outcome", "failure").increment();
            throw ex;
        }

        ResponseCookie cookie =
                cookieHelper.createCookie(tokens.getRefreshToken(), isSecureCookie(), jwtProperties.cookieSameSite());
        WebAuthResponse response = toAuthResponseWithAvatar(tokens);

        return ResponseEntity.ok()
                .header(HttpHeaders.SET_COOKIE, cookie.toString())
                .body(response);
    }

    @Override
    public ResponseEntity<WebAuthResponse> refreshAccessToken(
            String gastrogitRefreshToken, WebRefreshRequest webRefreshRequest) {
        String rawToken = cookieHelper.resolveRefreshToken(gastrogitRefreshToken, webRefreshRequest);
        if (rawToken == null || rawToken.isBlank()) {
            throw new InvalidUserException("Refresh token is required");
        }

        AuthTokens tokens = refreshAccessTokenPort.refresh(rawToken);
        ResponseCookie cookie =
                cookieHelper.createCookie(tokens.getRefreshToken(), isSecureCookie(), jwtProperties.cookieSameSite());
        WebAuthResponse response = toAuthResponseWithAvatar(tokens);

        return ResponseEntity.ok()
                .header(HttpHeaders.SET_COOKIE, cookie.toString())
                .body(response);
    }

    @Override
    public ResponseEntity<Void> logout(String gastrogitRefreshToken, WebRefreshRequest webRefreshRequest) {
        String rawToken = cookieHelper.resolveRefreshToken(gastrogitRefreshToken, webRefreshRequest);
        if (rawToken != null && !rawToken.isBlank()) {
            revokeRefreshTokenPort.revoke(rawToken);
        }

        ResponseCookie clearCookie = cookieHelper.createClearCookie(isSecureCookie(), jwtProperties.cookieSameSite());
        return ResponseEntity.noContent()
                .header(HttpHeaders.SET_COOKIE, clearCookie.toString())
                .build();
    }

    @Override
    public ResponseEntity<WebUserProfileResponse> getCurrentUser() {
        UUID userId = extractAuthenticatedUserId();
        User user = getUserProfilePort.getById(userId);
        return ResponseEntity.ok(toUserProfileWithAvatar(user, CacheVisibility.PRIVATE));
    }

    @Override
    public ResponseEntity<WebUserProfileResponse> updateCurrentUserAvatar(
            WebUpdateAvatarRequest webUpdateAvatarRequest) {
        UUID userId = extractAuthenticatedUserId();
        User updated = updateAvatarPort.updateAvatar(userId, webUpdateAvatarRequest.getMediaId());
        return ResponseEntity.ok(toUserProfileWithAvatar(updated, CacheVisibility.PRIVATE));
    }

    @Override
    public ResponseEntity<Void> deleteCurrentUserAvatar() {
        UUID userId = extractAuthenticatedUserId();
        updateAvatarPort.removeAvatar(userId);
        return ResponseEntity.noContent().build();
    }

    @Override
    public ResponseEntity<Void> deleteCurrentUser() {
        UUID userId = extractAuthenticatedUserId();
        deleteAccountPort.deleteAccount(userId);

        ResponseCookie clearCookie = cookieHelper.createClearCookie(isSecureCookie(), jwtProperties.cookieSameSite());
        return ResponseEntity.noContent()
                .header(HttpHeaders.SET_COOKIE, clearCookie.toString())
                .build();
    }

    @Override
    public ResponseEntity<WebPublicUserProfileResponse> getUserByHandle(String handle) {
        User user = getUserProfilePort.getByHandle(handle);
        return ResponseEntity.ok(toPublicUserProfileWithAvatar(user, CacheVisibility.PUBLIC));
    }

    @Override
    public ResponseEntity<WebClientPolicyResponse> getClientPolicy() {
        return ResponseEntity.ok(identityWebMapper.toClientPolicyResponse(getClientPolicyPort.getClientPolicy()));
    }

    @Override
    public ResponseEntity<WebContentReportResponse> createContentReport(
            WebCreateContentReportRequest webCreateContentReportRequest) {
        UUID reporterUserId = extractAuthenticatedUserId();
        ReportRecipeCommand command = new ReportRecipeCommand(
                reporterUserId,
                webCreateContentReportRequest.getOwnerHandle(),
                webCreateContentReportRequest.getRecipeSlug(),
                identityWebMapper.toDomainReason(webCreateContentReportRequest.getReason()),
                webCreateContentReportRequest.getDetails(),
                identityWebMapper.toDomainTargetType(webCreateContentReportRequest.getTargetType()));
        ContentReport created = reportContentPort.reportRecipe(command);
        meterRegistry
                .counter(
                        "gastrogit.moderation.reports",
                        "reason",
                        created.getReason().name())
                .increment();
        return ResponseEntity.status(HttpStatus.CREATED).body(identityWebMapper.toContentReportResponse(created));
    }

    @Override
    public ResponseEntity<List<WebPublicUserProfileResponse>> listBlockedUsers() {
        UUID userId = extractAuthenticatedUserId();
        List<User> blockedUsers = manageUserBlockPort.listBlockedUsers(userId);
        Set<UUID> avatarIds = blockedUsers.stream()
                .map(User::getAvatarMediaId)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<UUID, SignedMediaUrl> resolvedUrls = avatarIds.isEmpty()
                ? Map.of()
                : resolveMediaUrlPort.resolveReadableUrls(avatarIds, CacheVisibility.PUBLIC);
        List<WebPublicUserProfileResponse> blocked = blockedUsers.stream()
                .map(user -> {
                    WebPublicUserProfileResponse response = identityWebMapper.toPublicUserProfileResponse(user);
                    UUID avatarMediaId = user.getAvatarMediaId();
                    if (avatarMediaId != null) {
                        response.setAvatar(
                                identityWebMapper.toAvatarMediaRef(avatarMediaId, resolvedUrls.get(avatarMediaId)));
                    }
                    return response;
                })
                .toList();
        return ResponseEntity.ok(blocked);
    }

    @Override
    public ResponseEntity<Void> blockUser(String handle) {
        UUID userId = extractAuthenticatedUserId();
        manageUserBlockPort.blockUser(userId, handle);
        return ResponseEntity.noContent().build();
    }

    @Override
    public ResponseEntity<Void> unblockUser(String handle) {
        UUID userId = extractAuthenticatedUserId();
        manageUserBlockPort.unblockUser(userId, handle);
        return ResponseEntity.noContent().build();
    }

    @Override
    public ResponseEntity<WebUserDataExportResponse> exportMyData() {
        UUID userId = extractAuthenticatedUserId();
        UserDataExport export = exportUserDataPort.exportUserData(userId);
        WebUserDataExportResponse response = identityWebMapper.toUserDataExportResponse(export);
        UUID avatarMediaId = export.getUser().getAvatarMediaId();
        if (avatarMediaId != null && response.getUser() != null) {
            Map<UUID, SignedMediaUrl> resolvedUrls =
                    resolveMediaUrlPort.resolveReadableUrls(Set.of(avatarMediaId), CacheVisibility.PRIVATE);
            response.getUser()
                    .setAvatar(identityWebMapper.toAvatarMediaRef(avatarMediaId, resolvedUrls.get(avatarMediaId)));
        }
        return ResponseEntity.ok(response);
    }

    private WebAuthResponse toAuthResponseWithAvatar(AuthTokens tokens) {
        WebAuthResponse response = identityWebMapper.toAuthResponse(tokens);
        User user = tokens.getUser();
        if (user != null && user.getAvatarMediaId() != null && response.getUser() != null) {
            UUID avatarMediaId = user.getAvatarMediaId();
            Map<UUID, SignedMediaUrl> resolvedUrls =
                    resolveMediaUrlPort.resolveReadableUrls(Set.of(avatarMediaId), CacheVisibility.PRIVATE);
            response.getUser()
                    .setAvatar(identityWebMapper.toAvatarMediaRef(avatarMediaId, resolvedUrls.get(avatarMediaId)));
        }
        return response;
    }

    private WebUserProfileResponse toUserProfileWithAvatar(User user, CacheVisibility visibility) {
        WebUserProfileResponse response = identityWebMapper.toUserProfileResponse(user);
        UUID avatarMediaId = user.getAvatarMediaId();
        if (avatarMediaId == null) {
            return response;
        }
        Map<UUID, SignedMediaUrl> resolvedUrls =
                resolveMediaUrlPort.resolveReadableUrls(Set.of(avatarMediaId), visibility);
        response.setAvatar(identityWebMapper.toAvatarMediaRef(avatarMediaId, resolvedUrls.get(avatarMediaId)));
        return response;
    }

    private WebPublicUserProfileResponse toPublicUserProfileWithAvatar(User user, CacheVisibility visibility) {
        WebPublicUserProfileResponse response = identityWebMapper.toPublicUserProfileResponse(user);
        UUID avatarMediaId = user.getAvatarMediaId();
        if (avatarMediaId == null) {
            return response;
        }
        Map<UUID, SignedMediaUrl> resolvedUrls =
                resolveMediaUrlPort.resolveReadableUrls(Set.of(avatarMediaId), visibility);
        response.setAvatar(identityWebMapper.toAvatarMediaRef(avatarMediaId, resolvedUrls.get(avatarMediaId)));
        return response;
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

    private boolean isSecureCookie() {
        return httpServletRequest.isSecure() || Boolean.TRUE.equals(jwtProperties.secureCookie());
    }
}
