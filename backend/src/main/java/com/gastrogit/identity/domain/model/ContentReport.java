package com.gastrogit.identity.domain.model;

import com.gastrogit.identity.domain.exception.InvalidUserException;
import java.time.Instant;
import java.util.UUID;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class ContentReport {

    public static final int MAX_DETAILS_LENGTH = 500;

    UUID id;
    UUID reporterUserId;
    UUID targetRecipeId;
    String targetOwnerHandle;
    String targetRecipeSlug;
    ReportReason reason;
    String details;
    ReportStatus status;
    Instant createdAt;
    ReportTargetType targetType;

    public ContentReport(
            UUID id,
            UUID reporterUserId,
            UUID targetRecipeId,
            String targetOwnerHandle,
            String targetRecipeSlug,
            ReportReason reason,
            String details,
            ReportStatus status,
            Instant createdAt) {
        this(
                id,
                reporterUserId,
                targetRecipeId,
                targetOwnerHandle,
                targetRecipeSlug,
                reason,
                details,
                status,
                createdAt,
                ReportTargetType.RECIPE);
    }

    public ContentReport(
            UUID id,
            UUID reporterUserId,
            UUID targetRecipeId,
            String targetOwnerHandle,
            String targetRecipeSlug,
            ReportReason reason,
            String details,
            ReportStatus status,
            Instant createdAt,
            ReportTargetType targetType) {
        ReportTargetType resolvedTargetType = targetType == null ? ReportTargetType.RECIPE : targetType;
        if (id == null) {
            throw new InvalidUserException("Report id must not be null");
        }
        if (reporterUserId == null) {
            throw new InvalidUserException("Reporter user id must not be null");
        }
        if (targetOwnerHandle == null || targetOwnerHandle.isBlank()) {
            throw new InvalidUserException("Target owner handle must not be null or blank");
        }
        if (resolvedTargetType == ReportTargetType.RECIPE) {
            if (targetRecipeId == null) {
                throw new InvalidUserException("Target recipe id must not be null");
            }
            if (targetRecipeSlug == null || targetRecipeSlug.isBlank()) {
                throw new InvalidUserException("Target recipe slug must not be null or blank");
            }
        }
        if (reason == null) {
            throw new InvalidUserException("Report reason must not be null");
        }
        if (status == null) {
            throw new InvalidUserException("Report status must not be null");
        }
        if (createdAt == null) {
            throw new InvalidUserException("Report createdAt must not be null");
        }

        String normalizedDetails = null;
        if (details != null) {
            String trimmed = details.trim();
            if (!trimmed.isEmpty()) {
                if (trimmed.length() > MAX_DETAILS_LENGTH) {
                    throw new InvalidUserException(
                            "Report details must not exceed " + MAX_DETAILS_LENGTH + " characters");
                }
                normalizedDetails = trimmed;
            }
        }

        if (reason == ReportReason.OTHER && normalizedDetails == null) {
            throw new InvalidUserException("Details are required when report reason is OTHER");
        }

        this.id = id;
        this.reporterUserId = reporterUserId;
        this.targetRecipeId = resolvedTargetType == ReportTargetType.RECIPE ? targetRecipeId : null;
        this.targetOwnerHandle = targetOwnerHandle.trim();
        this.targetRecipeSlug = resolvedTargetType == ReportTargetType.RECIPE
                ? targetRecipeSlug.trim()
                : (targetRecipeSlug == null || targetRecipeSlug.isBlank() ? null : targetRecipeSlug.trim());
        this.reason = reason;
        this.details = normalizedDetails;
        this.status = status;
        this.createdAt = createdAt;
        this.targetType = resolvedTargetType;
    }
}
