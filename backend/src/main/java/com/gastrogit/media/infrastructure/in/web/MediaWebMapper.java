package com.gastrogit.media.infrastructure.in.web;

import com.gastrogit.api.generated.model.WebCreateMediaUploadRequest;
import com.gastrogit.api.generated.model.WebMediaAssetResponse;
import com.gastrogit.api.generated.model.WebMediaPurpose;
import com.gastrogit.api.generated.model.WebMediaStatus;
import com.gastrogit.api.generated.model.WebMediaUploadGrantResponse;
import com.gastrogit.media.application.port.in.ConfirmMediaUploadPort.ConfirmedMedia;
import com.gastrogit.media.application.port.in.RequestMediaUploadPort.RequestUploadCommand;
import com.gastrogit.media.domain.model.MediaPurpose;
import com.gastrogit.media.domain.model.MediaStatus;
import com.gastrogit.media.domain.model.UploadGrant;
import java.net.URI;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.UUID;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface MediaWebMapper {

    @Mapping(target = "ownerUserId", source = "ownerUserId")
    @Mapping(target = "purpose", source = "request.purpose")
    @Mapping(target = "contentType", source = "request.contentType")
    @Mapping(target = "sizeBytes", source = "request.sizeBytes")
    @Mapping(target = "sha256", source = "request.sha256")
    @Mapping(target = "width", source = "request.width")
    @Mapping(target = "height", source = "request.height")
    RequestUploadCommand toCommand(UUID ownerUserId, WebCreateMediaUploadRequest request);

    WebMediaUploadGrantResponse toUploadGrantResponse(UploadGrant grant);

    @Mapping(target = "mediaId", source = "asset.id")
    @Mapping(target = "purpose", source = "asset.purpose")
    @Mapping(target = "status", source = "asset.status")
    @Mapping(target = "contentType", source = "asset.contentType")
    @Mapping(target = "sizeBytes", source = "asset.sizeBytes")
    @Mapping(target = "sha256", source = "asset.sha256")
    @Mapping(target = "width", source = "asset.width")
    @Mapping(target = "height", source = "asset.height")
    @Mapping(target = "url", source = "signedUrl.url")
    @Mapping(target = "expiresAt", source = "signedUrl.expiresAt")
    WebMediaAssetResponse toMediaAssetResponse(ConfirmedMedia confirmed);

    default MediaPurpose toDomainPurpose(WebMediaPurpose purpose) {
        return purpose != null ? MediaPurpose.valueOf(purpose.getValue()) : null;
    }

    default WebMediaPurpose toWebPurpose(MediaPurpose purpose) {
        return purpose != null ? WebMediaPurpose.fromValue(purpose.name()) : null;
    }

    default WebMediaStatus toWebStatus(MediaStatus status) {
        return status != null ? WebMediaStatus.fromValue(status.name()) : null;
    }

    default OffsetDateTime mapInstant(Instant instant) {
        return instant != null ? instant.atOffset(ZoneOffset.UTC) : null;
    }

    default URI mapUri(String value) {
        return value != null ? URI.create(value) : null;
    }
}
