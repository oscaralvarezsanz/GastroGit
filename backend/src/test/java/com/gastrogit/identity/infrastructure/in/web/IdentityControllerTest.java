package com.gastrogit.identity.infrastructure.in.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.api.generated.model.WebAuthResponse;
import com.gastrogit.api.generated.model.WebContentReportResponse;
import com.gastrogit.api.generated.model.WebCreateContentReportRequest;
import com.gastrogit.api.generated.model.WebLoginRequest;
import com.gastrogit.api.generated.model.WebPublicUserProfileResponse;
import com.gastrogit.api.generated.model.WebRegisterRequest;
import com.gastrogit.api.generated.model.WebReportReason;
import com.gastrogit.api.generated.model.WebReportTargetType;
import com.gastrogit.api.generated.model.WebUpdateAvatarRequest;
import com.gastrogit.api.generated.model.WebUserDataExportResponse;
import com.gastrogit.api.generated.model.WebUserProfileResponse;
import com.gastrogit.identity.application.port.in.AuthenticateUserPort;
import com.gastrogit.identity.application.port.in.DeleteAccountPort;
import com.gastrogit.identity.application.port.in.ExportUserDataPort;
import com.gastrogit.identity.application.port.in.GetClientPolicyPort;
import com.gastrogit.identity.application.port.in.GetUserProfilePort;
import com.gastrogit.identity.application.port.in.ManageUserBlockPort;
import com.gastrogit.identity.application.port.in.RefreshAccessTokenPort;
import com.gastrogit.identity.application.port.in.RegisterUserPort;
import com.gastrogit.identity.application.port.in.ReportContentPort;
import com.gastrogit.identity.application.port.in.ReportContentPort.ReportRecipeCommand;
import com.gastrogit.identity.application.port.in.RevokeRefreshTokenPort;
import com.gastrogit.identity.application.port.in.UpdateAvatarPort;
import com.gastrogit.identity.domain.model.AuthTokens;
import com.gastrogit.identity.domain.model.ContentReport;
import com.gastrogit.identity.domain.model.ReportReason;
import com.gastrogit.identity.domain.model.ReportStatus;
import com.gastrogit.identity.domain.model.ReportTargetType;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserDataExport;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedMediaData;
import com.gastrogit.identity.domain.model.UserHandle;
import com.gastrogit.identity.infrastructure.config.JwtProperties;
import com.gastrogit.media.application.port.in.ResolveMediaUrlPort;
import com.gastrogit.media.domain.model.CacheVisibility;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import io.micrometer.core.instrument.simple.SimpleMeterRegistry;
import jakarta.servlet.http.HttpServletRequest;
import java.net.URI;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mapstruct.factory.Mappers;
import org.mockito.ArgumentCaptor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseCookie;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;

class IdentityControllerTest {

    private final RegisterUserPort registerUserPort = mock(RegisterUserPort.class);
    private final AuthenticateUserPort authenticateUserPort = mock(AuthenticateUserPort.class);
    private final RefreshAccessTokenPort refreshAccessTokenPort = mock(RefreshAccessTokenPort.class);
    private final RevokeRefreshTokenPort revokeRefreshTokenPort = mock(RevokeRefreshTokenPort.class);
    private final GetUserProfilePort getUserProfilePort = mock(GetUserProfilePort.class);
    private final DeleteAccountPort deleteAccountPort = mock(DeleteAccountPort.class);
    private final GetClientPolicyPort getClientPolicyPort = mock(GetClientPolicyPort.class);
    private final ManageUserBlockPort manageUserBlockPort = mock(ManageUserBlockPort.class);
    private final ReportContentPort reportContentPort = mock(ReportContentPort.class);
    private final ExportUserDataPort exportUserDataPort = mock(ExportUserDataPort.class);
    private final UpdateAvatarPort updateAvatarPort = mock(UpdateAvatarPort.class);
    private final ResolveMediaUrlPort resolveMediaUrlPort = mock(ResolveMediaUrlPort.class);
    private final IdentityWebMapper identityWebMapper = Mappers.getMapper(IdentityWebMapper.class);
    private final RefreshTokenCookieHelper cookieHelper = mock(RefreshTokenCookieHelper.class);
    private final JwtProperties jwtProperties = new JwtProperties("kid-1", "", "", true, false, "Strict");
    private final HttpServletRequest httpServletRequest = mock(HttpServletRequest.class);
    private final SimpleMeterRegistry meterRegistry = new SimpleMeterRegistry();

    private final IdentityController controller = new IdentityController(
            registerUserPort,
            authenticateUserPort,
            refreshAccessTokenPort,
            revokeRefreshTokenPort,
            getUserProfilePort,
            deleteAccountPort,
            getClientPolicyPort,
            manageUserBlockPort,
            reportContentPort,
            exportUserDataPort,
            updateAvatarPort,
            resolveMediaUrlPort,
            identityWebMapper,
            cookieHelper,
            jwtProperties,
            httpServletRequest,
            meterRegistry);

    private UUID userId;
    private UUID avatarMediaId;
    private Instant now;
    private Instant expiresAt;
    private User userWithAvatar;
    private SignedMediaUrl signedAvatarUrl;

    @BeforeEach
    void setUp() {
        userId = UUID.randomUUID();
        avatarMediaId = UUID.randomUUID();
        now = Instant.parse("2026-12-26T20:00:00Z");
        expiresAt = Instant.parse("2026-12-26T21:00:00Z");
        userWithAvatar = User.builder()
                .id(userId)
                .handle(UserHandle.of("oscar"))
                .displayName("Oscar")
                .email("oscar@example.com")
                .passwordHash("hashed")
                .createdAt(now)
                .avatarMediaId(avatarMediaId)
                .build();
        signedAvatarUrl = new SignedMediaUrl("https://cdn.gastrogit.test/avatars/oscar.webp?sig=123", expiresAt);

        Jwt jwt = Jwt.withTokenValue("access-token")
                .header("alg", "RS256")
                .subject(userId.toString())
                .build();
        SecurityContextHolder.getContext().setAuthentication(new JwtAuthenticationToken(jwt));
    }

    @AfterEach
    void tearDown() {
        SecurityContextHolder.clearContext();
    }

    @Test
    void shouldUpdateAndDeleteCurrentUserAvatar() {
        when(updateAvatarPort.updateAvatar(userId, avatarMediaId)).thenReturn(userWithAvatar);
        when(resolveMediaUrlPort.resolveReadableUrls(Set.of(avatarMediaId), CacheVisibility.PRIVATE))
                .thenReturn(Map.of(avatarMediaId, signedAvatarUrl));

        ResponseEntity<WebUserProfileResponse> updateResponse =
                controller.updateCurrentUserAvatar(new WebUpdateAvatarRequest(avatarMediaId));
        ResponseEntity<Void> deleteResponse = controller.deleteCurrentUserAvatar();

        assertThat(updateResponse.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(updateResponse.getBody()).isNotNull();
        assertThat(updateResponse.getBody().getAvatar()).isNotNull();
        assertThat(updateResponse.getBody().getAvatar().getMediaId()).isEqualTo(avatarMediaId);
        assertThat(updateResponse.getBody().getAvatar().getUrl())
                .isEqualTo(URI.create("https://cdn.gastrogit.test/avatars/oscar.webp?sig=123"));
        assertThat(updateResponse.getBody().getAvatar().getExpiresAt()).isEqualTo(expiresAt.atOffset(ZoneOffset.UTC));

        assertThat(deleteResponse.getStatusCode()).isEqualTo(HttpStatus.NO_CONTENT);
        verify(updateAvatarPort).removeAvatar(userId);
    }

    @Test
    void shouldAttachSignedAvatarToPublicAndPrivateProfiles() {
        when(getUserProfilePort.getById(userId)).thenReturn(userWithAvatar);
        when(getUserProfilePort.getByHandle("oscar")).thenReturn(userWithAvatar);
        when(resolveMediaUrlPort.resolveReadableUrls(Set.of(avatarMediaId), CacheVisibility.PRIVATE))
                .thenReturn(Map.of(avatarMediaId, signedAvatarUrl));
        when(resolveMediaUrlPort.resolveReadableUrls(Set.of(avatarMediaId), CacheVisibility.PUBLIC))
                .thenReturn(Map.of(avatarMediaId, signedAvatarUrl));

        ResponseEntity<WebUserProfileResponse> privateResponse = controller.getCurrentUser();
        ResponseEntity<WebPublicUserProfileResponse> publicResponse = controller.getUserByHandle("oscar");

        assertThat(privateResponse.getBody()).isNotNull();
        assertThat(privateResponse.getBody().getAvatar()).isNotNull();
        assertThat(privateResponse.getBody().getAvatar().getMediaId()).isEqualTo(avatarMediaId);
        assertThat(privateResponse.getBody().getAvatar().getUrl())
                .isEqualTo(URI.create("https://cdn.gastrogit.test/avatars/oscar.webp?sig=123"));

        assertThat(publicResponse.getBody()).isNotNull();
        assertThat(publicResponse.getBody().getAvatar()).isNotNull();
        assertThat(publicResponse.getBody().getAvatar().getMediaId()).isEqualTo(avatarMediaId);
        assertThat(publicResponse.getBody().getAvatar().getUrl())
                .isEqualTo(URI.create("https://cdn.gastrogit.test/avatars/oscar.webp?sig=123"));
    }

    @Test
    void shouldReturnNullAvatarWhenSignedUrlUnavailable() {
        when(getUserProfilePort.getByHandle("oscar")).thenReturn(userWithAvatar);
        when(resolveMediaUrlPort.resolveReadableUrls(Set.of(avatarMediaId), CacheVisibility.PUBLIC))
                .thenReturn(Map.of());

        ResponseEntity<WebPublicUserProfileResponse> response = controller.getUserByHandle("oscar");

        assertThat(response.getBody()).isNotNull();
        assertThat(response.getBody().getAvatar()).isNull();
    }

    @Test
    void shouldBatchResolveAvatarsWhenListingBlockedUsers() {
        UUID blockedId1 = UUID.randomUUID();
        UUID blockedId2 = UUID.randomUUID();
        UUID avatar1 = UUID.randomUUID();
        UUID avatar2 = UUID.randomUUID();
        User blocked1 = User.builder()
                .id(blockedId1)
                .handle(UserHandle.of("chef1"))
                .displayName("Chef One")
                .passwordHash("hashed")
                .createdAt(now)
                .avatarMediaId(avatar1)
                .build();
        User blocked2 = User.builder()
                .id(blockedId2)
                .handle(UserHandle.of("chef2"))
                .displayName("Chef Two")
                .passwordHash("hashed")
                .createdAt(now)
                .avatarMediaId(avatar2)
                .build();
        when(manageUserBlockPort.listBlockedUsers(userId)).thenReturn(List.of(blocked1, blocked2));
        when(resolveMediaUrlPort.resolveReadableUrls(Set.of(avatar1, avatar2), CacheVisibility.PUBLIC))
                .thenReturn(Map.of(
                        avatar1, new SignedMediaUrl("https://cdn.gastrogit.test/1.webp", expiresAt),
                        avatar2, new SignedMediaUrl("https://cdn.gastrogit.test/2.webp", expiresAt)));

        ResponseEntity<List<WebPublicUserProfileResponse>> response = controller.listBlockedUsers();

        assertThat(response.getBody()).hasSize(2);
        assertThat(response.getBody().get(0).getAvatar().getUrl())
                .isEqualTo(URI.create("https://cdn.gastrogit.test/1.webp"));
        assertThat(response.getBody().get(1).getAvatar().getUrl())
                .isEqualTo(URI.create("https://cdn.gastrogit.test/2.webp"));
        verify(resolveMediaUrlPort).resolveReadableUrls(Set.of(avatar1, avatar2), CacheVisibility.PUBLIC);
    }

    @Test
    void shouldHandleMixedAvatarsWhenListingBlockedUsers() {
        UUID avatar1 = UUID.randomUUID();
        User blockedWithAvatar = User.builder()
                .id(UUID.randomUUID())
                .handle(UserHandle.of("chef1"))
                .displayName("Chef One")
                .passwordHash("hashed")
                .createdAt(now)
                .avatarMediaId(avatar1)
                .build();
        User blockedWithoutAvatar = User.builder()
                .id(UUID.randomUUID())
                .handle(UserHandle.of("chef2"))
                .displayName("Chef Two")
                .passwordHash("hashed")
                .createdAt(now)
                .avatarMediaId(null) // no avatar set
                .build();
        when(manageUserBlockPort.listBlockedUsers(userId)).thenReturn(List.of(blockedWithAvatar, blockedWithoutAvatar));
        when(resolveMediaUrlPort.resolveReadableUrls(Set.of(avatar1), CacheVisibility.PUBLIC))
                .thenReturn(Map.of(avatar1, new SignedMediaUrl("https://cdn.gastrogit.test/1.webp", expiresAt)));

        ResponseEntity<List<WebPublicUserProfileResponse>> response = controller.listBlockedUsers();

        assertThat(response.getBody()).hasSize(2);
        assertThat(response.getBody().get(0).getAvatar()).isNotNull();
        assertThat(response.getBody().get(0).getAvatar().getUrl())
                .isEqualTo(URI.create("https://cdn.gastrogit.test/1.webp"));
        assertThat(response.getBody().get(1).getAvatar()).isNull();
        verify(resolveMediaUrlPort).resolveReadableUrls(Set.of(avatar1), CacheVisibility.PUBLIC);
    }

    @Test
    void shouldSkipMediaResolutionWhenBlockedUsersListIsEmpty() {
        when(manageUserBlockPort.listBlockedUsers(userId)).thenReturn(List.of());

        ResponseEntity<List<WebPublicUserProfileResponse>> response = controller.listBlockedUsers();

        assertThat(response.getBody()).isEmpty();
        verify(resolveMediaUrlPort, never()).resolveReadableUrls(any(), any());
    }

    @Test
    void shouldAttachAvatarOnLoginAndExportData() {
        AuthTokens tokens = AuthTokens.builder()
                .accessToken("jwt-token")
                .refreshToken("refresh-token")
                .accessTokenExpiresInSeconds(900L)
                .refreshTokenExpiresAt(expiresAt)
                .user(userWithAvatar)
                .build();
        when(authenticateUserPort.authenticate(any())).thenReturn(tokens);
        when(cookieHelper.createCookie("refresh-token", false, "Strict"))
                .thenReturn(ResponseCookie.from("gastrogit_refresh_token", "refresh-token")
                        .build());
        when(resolveMediaUrlPort.resolveReadableUrls(Set.of(avatarMediaId), CacheVisibility.PRIVATE))
                .thenReturn(Map.of(avatarMediaId, signedAvatarUrl));

        UserDataExport export = UserDataExport.builder()
                .exportedAt(now)
                .user(userWithAvatar)
                .blockedHandles(List.of())
                .recipes(List.of())
                .media(List.of(new ExportedMediaData(
                        avatarMediaId,
                        "AVATAR",
                        "image/webp",
                        12_345L,
                        "a".repeat(64),
                        now,
                        "https://cdn.gastrogit.test/export.webp",
                        expiresAt)))
                .build();
        when(exportUserDataPort.exportUserData(userId)).thenReturn(export);

        ResponseEntity<WebAuthResponse> loginResponse = controller.login(new WebLoginRequest("oscar", "Secret123!"));
        ResponseEntity<WebUserDataExportResponse> exportResponse = controller.exportMyData();

        assertThat(loginResponse.getBody()).isNotNull();
        assertThat(loginResponse.getBody().getUser().getAvatar().getMediaId()).isEqualTo(avatarMediaId);

        assertThat(exportResponse.getBody()).isNotNull();
        assertThat(exportResponse.getBody().getUser().getAvatar().getMediaId()).isEqualTo(avatarMediaId);
        assertThat(exportResponse.getBody().getMedia()).hasSize(1);
        assertThat(exportResponse.getBody().getMedia().get(0).getDownloadUrl())
                .isEqualTo(URI.create("https://cdn.gastrogit.test/export.webp"));
    }

    @Test
    void shouldAttachAvatarOnRefreshAndSkipResolveOnRegisterWithoutAvatar() {
        User newUser = userWithAvatar.toBuilder().avatarMediaId(null).build();
        AuthTokens registerTokens = AuthTokens.builder()
                .accessToken("reg-jwt")
                .refreshToken("reg-refresh")
                .accessTokenExpiresInSeconds(900L)
                .refreshTokenExpiresAt(expiresAt)
                .user(newUser)
                .build();
        AuthTokens refreshTokens = AuthTokens.builder()
                .accessToken("ref-jwt")
                .refreshToken("ref-refresh")
                .accessTokenExpiresInSeconds(900L)
                .refreshTokenExpiresAt(expiresAt)
                .user(userWithAvatar)
                .build();
        when(registerUserPort.register(any())).thenReturn(registerTokens);
        when(cookieHelper.resolveRefreshToken("old-refresh", null)).thenReturn("old-refresh");
        when(refreshAccessTokenPort.refresh("old-refresh")).thenReturn(refreshTokens);
        when(cookieHelper.createCookie(any(), eq(false), eq("Strict")))
                .thenReturn(
                        ResponseCookie.from("gastrogit_refresh_token", "token").build());
        when(resolveMediaUrlPort.resolveReadableUrls(Set.of(avatarMediaId), CacheVisibility.PRIVATE))
                .thenReturn(Map.of(avatarMediaId, signedAvatarUrl));

        ResponseEntity<WebAuthResponse> registerResponse =
                controller.register(new WebRegisterRequest("oscar", "Secret123!").displayName("Oscar"));
        ResponseEntity<WebAuthResponse> refreshResponse = controller.refreshAccessToken("old-refresh", null);

        assertThat(registerResponse.getBody()).isNotNull();
        assertThat(registerResponse.getBody().getUser().getAvatar()).isNull();
        assertThat(refreshResponse.getBody()).isNotNull();
        assertThat(refreshResponse.getBody().getUser().getAvatar().getMediaId()).isEqualTo(avatarMediaId);
        verify(resolveMediaUrlPort).resolveReadableUrls(Set.of(avatarMediaId), CacheVisibility.PRIVATE);
    }

    @Test
    void shouldForwardTargetTypeWhenCreatingContentReport() {
        ContentReport saved = ContentReport.builder()
                .id(UUID.randomUUID())
                .reporterUserId(userId)
                .targetType(ReportTargetType.USER_PROFILE)
                .targetOwnerHandle("mario")
                .reason(ReportReason.INAPPROPRIATE)
                .details("Offensive profile photo")
                .status(ReportStatus.OPEN)
                .createdAt(now)
                .build();
        when(reportContentPort.reportRecipe(any())).thenReturn(saved);

        WebCreateContentReportRequest request = new WebCreateContentReportRequest(
                        "mario", WebReportReason.INAPPROPRIATE)
                .targetType(WebReportTargetType.USER_PROFILE)
                .details("Offensive profile photo");

        ResponseEntity<WebContentReportResponse> response = controller.createContentReport(request);

        ArgumentCaptor<ReportRecipeCommand> captor = ArgumentCaptor.forClass(ReportRecipeCommand.class);
        verify(reportContentPort).reportRecipe(captor.capture());
        assertThat(captor.getValue().targetType()).isEqualTo(ReportTargetType.USER_PROFILE);
        assertThat(captor.getValue().recipeSlug()).isNull();
        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.CREATED);
        assertThat(response.getBody()).isNotNull();
        assertThat(response.getBody().getTargetType()).isEqualTo(WebReportTargetType.USER_PROFILE);
        verify(resolveMediaUrlPort, never()).resolveReadableUrls(any(), any());
    }
}
