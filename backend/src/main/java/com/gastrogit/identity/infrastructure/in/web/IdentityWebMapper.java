package com.gastrogit.identity.infrastructure.in.web;

import com.gastrogit.api.generated.model.WebAuthResponse;
import com.gastrogit.api.generated.model.WebClientPolicyResponse;
import com.gastrogit.api.generated.model.WebContentReportResponse;
import com.gastrogit.api.generated.model.WebExportedBranch;
import com.gastrogit.api.generated.model.WebExportedCommit;
import com.gastrogit.api.generated.model.WebExportedMediaAsset;
import com.gastrogit.api.generated.model.WebExportedRecipe;
import com.gastrogit.api.generated.model.WebMediaPurpose;
import com.gastrogit.api.generated.model.WebMediaRef;
import com.gastrogit.api.generated.model.WebPublicUserProfileResponse;
import com.gastrogit.api.generated.model.WebReportReason;
import com.gastrogit.api.generated.model.WebReportStatus;
import com.gastrogit.api.generated.model.WebReportTargetType;
import com.gastrogit.api.generated.model.WebUserDataExportResponse;
import com.gastrogit.api.generated.model.WebUserProfileResponse;
import com.gastrogit.identity.domain.model.AuthTokens;
import com.gastrogit.identity.domain.model.ClientPolicy;
import com.gastrogit.identity.domain.model.ContentReport;
import com.gastrogit.identity.domain.model.ReportReason;
import com.gastrogit.identity.domain.model.ReportStatus;
import com.gastrogit.identity.domain.model.ReportTargetType;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserDataExport;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedBranchData;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedCommitData;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedMediaData;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedRecipeData;
import com.gastrogit.media.domain.model.SignedMediaUrl;
import java.net.URI;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.UUID;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface IdentityWebMapper {

    @Mapping(target = "handle", source = "handle.value")
    @Mapping(target = "createdAt", source = "createdAt")
    @Mapping(target = "avatar", ignore = true)
    WebUserProfileResponse toUserProfileResponse(User user);

    @Mapping(target = "handle", source = "handle.value")
    @Mapping(target = "createdAt", source = "createdAt")
    @Mapping(target = "avatar", ignore = true)
    WebPublicUserProfileResponse toPublicUserProfileResponse(User user);

    @Mapping(target = "expiresIn", source = "accessTokenExpiresInSeconds")
    WebAuthResponse toAuthResponse(AuthTokens authTokens);

    WebClientPolicyResponse toClientPolicyResponse(ClientPolicy clientPolicy);

    @Mapping(target = "ownerHandle", source = "targetOwnerHandle")
    @Mapping(target = "recipeSlug", source = "targetRecipeSlug")
    WebContentReportResponse toContentReportResponse(ContentReport report);

    WebUserDataExportResponse toUserDataExportResponse(UserDataExport export);

    WebExportedRecipe toExportedRecipe(ExportedRecipeData recipe);

    WebExportedBranch toExportedBranch(ExportedBranchData branch);

    WebExportedCommit toExportedCommit(ExportedCommitData commit);

    WebExportedMediaAsset toExportedMediaAsset(ExportedMediaData media);

    default WebMediaRef toAvatarMediaRef(UUID avatarMediaId, SignedMediaUrl signedUrl) {
        if (avatarMediaId == null || signedUrl == null || signedUrl.getUrl() == null) {
            return null;
        }
        return new WebMediaRef(avatarMediaId)
                .url(URI.create(signedUrl.getUrl()))
                .expiresAt(mapInstant(signedUrl.getExpiresAt()));
    }

    default WebMediaPurpose toWebMediaPurpose(String purpose) {
        return purpose != null ? WebMediaPurpose.fromValue(purpose) : null;
    }

    default URI mapUri(String value) {
        return value != null ? URI.create(value) : null;
    }

    default ReportReason toDomainReason(WebReportReason reason) {
        return reason != null ? ReportReason.valueOf(reason.getValue()) : null;
    }

    default WebReportReason toWebReason(ReportReason reason) {
        return reason != null ? WebReportReason.fromValue(reason.name()) : null;
    }

    default ReportTargetType toDomainTargetType(WebReportTargetType targetType) {
        return targetType != null ? ReportTargetType.valueOf(targetType.getValue()) : null;
    }

    default WebReportTargetType toWebTargetType(ReportTargetType targetType) {
        return targetType != null ? WebReportTargetType.fromValue(targetType.name()) : null;
    }

    default WebReportStatus toWebStatus(ReportStatus status) {
        return status != null ? WebReportStatus.fromValue(status.name()) : null;
    }

    default OffsetDateTime mapInstant(Instant instant) {
        return instant != null ? instant.atOffset(ZoneOffset.UTC) : null;
    }
}
