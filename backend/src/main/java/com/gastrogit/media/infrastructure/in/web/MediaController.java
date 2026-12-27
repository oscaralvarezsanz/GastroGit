package com.gastrogit.media.infrastructure.in.web;

import com.gastrogit.api.generated.MediaApi;
import com.gastrogit.api.generated.model.WebCreateMediaUploadRequest;
import com.gastrogit.api.generated.model.WebMediaAssetResponse;
import com.gastrogit.api.generated.model.WebMediaUploadGrantResponse;
import com.gastrogit.media.application.port.in.ConfirmMediaUploadPort;
import com.gastrogit.media.application.port.in.ConfirmMediaUploadPort.ConfirmedMedia;
import com.gastrogit.media.application.port.in.RequestMediaUploadPort;
import com.gastrogit.media.application.port.in.RequestMediaUploadPort.RequestUploadCommand;
import com.gastrogit.media.domain.exception.MediaAuthenticationException;
import com.gastrogit.media.domain.model.UploadGrant;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class MediaController implements MediaApi {

    private final RequestMediaUploadPort requestMediaUploadPort;
    private final ConfirmMediaUploadPort confirmMediaUploadPort;
    private final MediaWebMapper mediaWebMapper;

    public MediaController(
            RequestMediaUploadPort requestMediaUploadPort,
            ConfirmMediaUploadPort confirmMediaUploadPort,
            MediaWebMapper mediaWebMapper) {
        this.requestMediaUploadPort = requestMediaUploadPort;
        this.confirmMediaUploadPort = confirmMediaUploadPort;
        this.mediaWebMapper = mediaWebMapper;
    }

    @Override
    public ResponseEntity<WebMediaUploadGrantResponse> requestMediaUpload(WebCreateMediaUploadRequest request) {
        UUID ownerUserId = extractAuthenticatedUserId();
        RequestUploadCommand command = mediaWebMapper.toCommand(ownerUserId, request);
        UploadGrant grant = requestMediaUploadPort.requestUpload(command);
        HttpStatus status = grant.isAlreadyExists() ? HttpStatus.OK : HttpStatus.CREATED;
        return ResponseEntity.status(status).body(mediaWebMapper.toUploadGrantResponse(grant));
    }

    @Override
    public ResponseEntity<WebMediaAssetResponse> confirmMediaUpload(UUID mediaId) {
        UUID ownerUserId = extractAuthenticatedUserId();
        ConfirmedMedia confirmed = confirmMediaUploadPort.confirmUpload(ownerUserId, mediaId);
        return ResponseEntity.ok(mediaWebMapper.toMediaAssetResponse(confirmed));
    }

    private UUID extractAuthenticatedUserId() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        if (authentication == null || !(authentication.getPrincipal() instanceof Jwt jwt)) {
            throw new MediaAuthenticationException("Authentication required");
        }
        String subject = jwt.getSubject();
        if (subject == null) {
            throw new MediaAuthenticationException("Invalid subject claim in access token");
        }
        try {
            return UUID.fromString(subject);
        } catch (IllegalArgumentException e) {
            throw new MediaAuthenticationException("Invalid subject claim in access token", e);
        }
    }
}
