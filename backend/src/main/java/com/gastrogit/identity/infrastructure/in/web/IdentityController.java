package com.gastrogit.identity.infrastructure.in.web;

import com.gastrogit.api.generated.IdentityApi;
import com.gastrogit.api.generated.model.WebAuthResponse;
import com.gastrogit.api.generated.model.WebLoginRequest;
import com.gastrogit.api.generated.model.WebPublicUserProfileResponse;
import com.gastrogit.api.generated.model.WebRefreshRequest;
import com.gastrogit.api.generated.model.WebRegisterRequest;
import com.gastrogit.api.generated.model.WebUserProfileResponse;
import com.gastrogit.identity.application.port.in.AuthenticateUserPort;
import com.gastrogit.identity.application.port.in.AuthenticateUserPort.LoginCommand;
import com.gastrogit.identity.application.port.in.DeleteAccountPort;
import com.gastrogit.identity.application.port.in.GetUserProfilePort;
import com.gastrogit.identity.application.port.in.RefreshAccessTokenPort;
import com.gastrogit.identity.application.port.in.RegisterUserPort;
import com.gastrogit.identity.application.port.in.RegisterUserPort.RegisterCommand;
import com.gastrogit.identity.application.port.in.RevokeRefreshTokenPort;
import com.gastrogit.identity.domain.exception.AuthenticationFailedException;
import com.gastrogit.identity.domain.exception.InvalidUserException;
import com.gastrogit.identity.domain.model.AuthTokens;
import com.gastrogit.identity.domain.model.User;
import jakarta.servlet.http.HttpServletRequest;
import java.util.UUID;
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
    private final IdentityWebMapper identityWebMapper;
    private final RefreshTokenCookieHelper cookieHelper;
    private final HttpServletRequest httpServletRequest;

    public IdentityController(
            RegisterUserPort registerUserPort,
            AuthenticateUserPort authenticateUserPort,
            RefreshAccessTokenPort refreshAccessTokenPort,
            RevokeRefreshTokenPort revokeRefreshTokenPort,
            GetUserProfilePort getUserProfilePort,
            DeleteAccountPort deleteAccountPort,
            IdentityWebMapper identityWebMapper,
            RefreshTokenCookieHelper cookieHelper,
            HttpServletRequest httpServletRequest) {
        this.registerUserPort = registerUserPort;
        this.authenticateUserPort = authenticateUserPort;
        this.refreshAccessTokenPort = refreshAccessTokenPort;
        this.revokeRefreshTokenPort = revokeRefreshTokenPort;
        this.getUserProfilePort = getUserProfilePort;
        this.deleteAccountPort = deleteAccountPort;
        this.identityWebMapper = identityWebMapper;
        this.cookieHelper = cookieHelper;
        this.httpServletRequest = httpServletRequest;
    }

    @Override
    public ResponseEntity<WebAuthResponse> register(WebRegisterRequest webRegisterRequest) {
        RegisterCommand command = new RegisterCommand(
                webRegisterRequest.getHandle(), webRegisterRequest.getDisplayName(), webRegisterRequest.getPassword());
        AuthTokens tokens = registerUserPort.register(command);

        ResponseCookie cookie = cookieHelper.createCookie(tokens.getRefreshToken(), httpServletRequest.isSecure());
        WebAuthResponse response = identityWebMapper.toAuthResponse(tokens);

        return ResponseEntity.status(HttpStatus.CREATED)
                .header(HttpHeaders.SET_COOKIE, cookie.toString())
                .body(response);
    }

    @Override
    public ResponseEntity<WebAuthResponse> login(WebLoginRequest webLoginRequest) {
        LoginCommand command = new LoginCommand(webLoginRequest.getHandle(), webLoginRequest.getPassword());
        AuthTokens tokens = authenticateUserPort.authenticate(command);

        ResponseCookie cookie = cookieHelper.createCookie(tokens.getRefreshToken(), httpServletRequest.isSecure());
        WebAuthResponse response = identityWebMapper.toAuthResponse(tokens);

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
        ResponseCookie cookie = cookieHelper.createCookie(tokens.getRefreshToken(), httpServletRequest.isSecure());
        WebAuthResponse response = identityWebMapper.toAuthResponse(tokens);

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

        ResponseCookie clearCookie = cookieHelper.createClearCookie(httpServletRequest.isSecure());
        return ResponseEntity.noContent()
                .header(HttpHeaders.SET_COOKIE, clearCookie.toString())
                .build();
    }

    @Override
    public ResponseEntity<WebUserProfileResponse> getCurrentUser() {
        UUID userId = extractAuthenticatedUserId();
        User user = getUserProfilePort.getById(userId);
        return ResponseEntity.ok(identityWebMapper.toUserProfileResponse(user));
    }

    @Override
    public ResponseEntity<Void> deleteCurrentUser() {
        UUID userId = extractAuthenticatedUserId();
        deleteAccountPort.deleteAccount(userId);

        ResponseCookie clearCookie = cookieHelper.createClearCookie(httpServletRequest.isSecure());
        return ResponseEntity.noContent()
                .header(HttpHeaders.SET_COOKIE, clearCookie.toString())
                .build();
    }

    @Override
    public ResponseEntity<WebPublicUserProfileResponse> getUserByHandle(String handle) {
        User user = getUserProfilePort.getByHandle(handle);
        return ResponseEntity.ok(identityWebMapper.toPublicUserProfileResponse(user));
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
}
