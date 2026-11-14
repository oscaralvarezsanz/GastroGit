package com.gastrogit.identity.infrastructure.in.web;

import com.gastrogit.api.generated.model.WebAuthResponse;
import com.gastrogit.api.generated.model.WebClientPolicyResponse;
import com.gastrogit.api.generated.model.WebContentReportResponse;
import com.gastrogit.api.generated.model.WebExportedBranch;
import com.gastrogit.api.generated.model.WebExportedCommit;
import com.gastrogit.api.generated.model.WebExportedRecipe;
import com.gastrogit.api.generated.model.WebPublicUserProfileResponse;
import com.gastrogit.api.generated.model.WebReportReason;
import com.gastrogit.api.generated.model.WebReportStatus;
import com.gastrogit.api.generated.model.WebUserDataExportResponse;
import com.gastrogit.api.generated.model.WebUserProfileResponse;
import com.gastrogit.identity.domain.model.AuthTokens;
import com.gastrogit.identity.domain.model.ClientPolicy;
import com.gastrogit.identity.domain.model.ContentReport;
import com.gastrogit.identity.domain.model.ReportReason;
import com.gastrogit.identity.domain.model.ReportStatus;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserDataExport;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedBranchData;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedCommitData;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedRecipeData;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

@Mapper(componentModel = "spring")
public interface IdentityWebMapper {

    @Mapping(target = "handle", source = "handle.value")
    @Mapping(target = "createdAt", source = "createdAt")
    WebUserProfileResponse toUserProfileResponse(User user);

    @Mapping(target = "handle", source = "handle.value")
    @Mapping(target = "createdAt", source = "createdAt")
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

    default ReportReason toDomainReason(WebReportReason reason) {
        return reason != null ? ReportReason.valueOf(reason.getValue()) : null;
    }

    default WebReportReason toWebReason(ReportReason reason) {
        return reason != null ? WebReportReason.fromValue(reason.name()) : null;
    }

    default WebReportStatus toWebStatus(ReportStatus status) {
        return status != null ? WebReportStatus.fromValue(status.name()) : null;
    }

    default OffsetDateTime mapInstant(Instant instant) {
        return instant != null ? instant.atOffset(ZoneOffset.UTC) : null;
    }
}
