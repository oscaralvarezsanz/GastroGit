package com.gastrogit.media.infrastructure.in.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.api.generated.model.WebCreateMediaUploadRequest;
import com.gastrogit.api.generated.model.WebMediaAssetResponse;
import com.gastrogit.api.generated.model.WebMediaPurpose;
import com.gastrogit.api.generated.model.WebMediaStatus;
import com.gastrogit.api.generated.model.WebMediaUploadGrantResponse;
import com.gastrogit.media.application.port.in.ConfirmMediaUploadPort;
import com.gastrogit.media.application.port.in.ConfirmMediaUploadPort.ConfirmedMedia;
import com.gastrogit.media.application.port.in.RequestMediaUploadPort;
import com.gastrogit.media.application.port.in.RequestMediaUploadPort.RequestUploadCommand;
import com.gastrogit.media.domain.exception.MediaAuthenticationException;
import com.gastrogit.media.domain.model.MediaAsset;
import com.gastrogit.media.domain.model.MediaPurpose;
import com.gastrogit.media.domain.model.MediaStatus;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import com.gastrogit.media.domain.model.UploadGrant;
import java.net.URI;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.jwt.Jwt;

class MediaControllerTest {

    private static final String SHA256 = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef";

    private final RequestMediaUploadPort requestMediaUploadPort = mock(RequestMediaUploadPort.class);
    private final ConfirmMediaUploadPort confirmMediaUploadPort = mock(ConfirmMediaUploadPort.class);
    private final MediaWebMapper mediaWebMapper = mock(MediaWebMapper.class);

    private final MediaController controller =
            new MediaController(requestMediaUploadPort, confirmMediaUploadPort, mediaWebMapper);

    private UUID userId;
    private UUID mediaId;

    @BeforeEach
    void setUp() {
        userId = UUID.randomUUID();
        mediaId = UUID.randomUUID();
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
    void shouldReturn201CreatedWhenNewUploadGrantIssued() {
        authenticateWith(userId);
        WebCreateMediaUploadRequest request =
                new WebCreateMediaUploadRequest(WebMediaPurpose.RECIPE_PHOTO, "image/webp", 12345L, SHA256);
        RequestUploadCommand command =
                new RequestUploadCommand(userId, MediaPurpose.RECIPE_PHOTO, "image/webp", 12345L, SHA256, null, null);
        UploadGrant grant = UploadGrant.builder()
                .mediaId(mediaId)
                .status(MediaStatus.PENDING)
                .alreadyExists(false)
                .uploadUrl("https://r2.example.com/upload")
                .requiredHeaders(Map.of("Content-Type", "image/webp", "Content-Length", "12345"))
                .expiresAt(Instant.parse("2026-12-26T14:10:00Z"))
                .build();
        WebMediaUploadGrantResponse responseBody = new WebMediaUploadGrantResponse(
                        mediaId, WebMediaStatus.PENDING, false)
                .uploadUrl(URI.create("https://r2.example.com/upload"));

        when(mediaWebMapper.toCommand(userId, request)).thenReturn(command);
        when(requestMediaUploadPort.requestUpload(command)).thenReturn(grant);
        when(mediaWebMapper.toUploadGrantResponse(grant)).thenReturn(responseBody);

        ResponseEntity<WebMediaUploadGrantResponse> response = controller.requestMediaUpload(request);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.CREATED);
        assertThat(response.getBody()).isSameAs(responseBody);
        verify(requestMediaUploadPort).requestUpload(command);
    }

    @Test
    void shouldReturn200OkWhenDeduplicatedReadyAssetReturned() {
        authenticateWith(userId);
        WebCreateMediaUploadRequest request =
                new WebCreateMediaUploadRequest(WebMediaPurpose.AVATAR, "image/webp", 4096L, SHA256);
        RequestUploadCommand command =
                new RequestUploadCommand(userId, MediaPurpose.AVATAR, "image/webp", 4096L, SHA256, null, null);
        UploadGrant grant = UploadGrant.builder()
                .mediaId(mediaId)
                .status(MediaStatus.READY)
                .alreadyExists(true)
                .url("https://r2.example.com/avatars/existing.webp")
                .expiresAt(Instant.parse("2026-12-26T16:00:00Z"))
                .build();
        WebMediaUploadGrantResponse responseBody = new WebMediaUploadGrantResponse(mediaId, WebMediaStatus.READY, true)
                .url(URI.create("https://r2.example.com/avatars/existing.webp"));

        when(mediaWebMapper.toCommand(userId, request)).thenReturn(command);
        when(requestMediaUploadPort.requestUpload(command)).thenReturn(grant);
        when(mediaWebMapper.toUploadGrantResponse(grant)).thenReturn(responseBody);

        ResponseEntity<WebMediaUploadGrantResponse> response = controller.requestMediaUpload(request);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getBody()).isSameAs(responseBody);
    }

    @Test
    void shouldReturn200OkOnConfirmMediaUpload() {
        authenticateWith(userId);
        MediaAsset asset = MediaAsset.createPending(
                        mediaId,
                        userId,
                        MediaPurpose.RECIPE_PHOTO,
                        "image/webp",
                        12345L,
                        SHA256,
                        800,
                        600,
                        Instant.parse("2026-12-26T14:00:00Z"))
                .markReady(Instant.parse("2026-12-26T14:02:00Z"));
        ConfirmedMedia confirmed = new ConfirmedMedia(
                asset,
                new SignedMediaUrl("https://r2.example.com/recipes/photo.webp", Instant.parse("2026-12-26T16:00:00Z")));
        WebMediaAssetResponse responseBody = new WebMediaAssetResponse(
                mediaId, WebMediaPurpose.RECIPE_PHOTO, WebMediaStatus.READY, "image/webp", 12345L, SHA256);

        when(confirmMediaUploadPort.confirmUpload(userId, mediaId)).thenReturn(confirmed);
        when(mediaWebMapper.toMediaAssetResponse(confirmed)).thenReturn(responseBody);

        ResponseEntity<WebMediaAssetResponse> response = controller.confirmMediaUpload(mediaId);

        assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
        assertThat(response.getBody()).isSameAs(responseBody);
        verify(confirmMediaUploadPort).confirmUpload(userId, mediaId);
    }

    @Test
    void shouldThrowMediaAuthenticationExceptionWhenUnauthenticated() {
        SecurityContextHolder.clearContext();
        WebCreateMediaUploadRequest request =
                new WebCreateMediaUploadRequest(WebMediaPurpose.RECIPE_PHOTO, "image/webp", 12345L, SHA256);

        assertThatThrownBy(() -> controller.requestMediaUpload(request))
                .isInstanceOf(MediaAuthenticationException.class)
                .hasMessageContaining("Authentication required");
        assertThatThrownBy(() -> controller.confirmMediaUpload(mediaId))
                .isInstanceOf(MediaAuthenticationException.class)
                .hasMessageContaining("Authentication required");
        verify(requestMediaUploadPort, never()).requestUpload(any());
        verify(confirmMediaUploadPort, never()).confirmUpload(any(), any());
    }

    @Test
    void shouldThrowMediaAuthenticationExceptionWhenJwtSubjectIsNull() {
        Jwt jwt = mock(Jwt.class);
        when(jwt.getSubject()).thenReturn(null);
        Authentication auth = mock(Authentication.class);
        when(auth.getPrincipal()).thenReturn(jwt);
        SecurityContext context = mock(SecurityContext.class);
        when(context.getAuthentication()).thenReturn(auth);
        SecurityContextHolder.setContext(context);

        WebCreateMediaUploadRequest request =
                new WebCreateMediaUploadRequest(WebMediaPurpose.RECIPE_PHOTO, "image/webp", 12345L, SHA256);

        assertThatThrownBy(() -> controller.requestMediaUpload(request))
                .isInstanceOf(MediaAuthenticationException.class)
                .hasMessageContaining("Invalid subject claim");
        assertThatThrownBy(() -> controller.confirmMediaUpload(mediaId))
                .isInstanceOf(MediaAuthenticationException.class)
                .hasMessageContaining("Invalid subject claim");
        verify(requestMediaUploadPort, never()).requestUpload(any());
        verify(confirmMediaUploadPort, never()).confirmUpload(any(), any());
    }
}
