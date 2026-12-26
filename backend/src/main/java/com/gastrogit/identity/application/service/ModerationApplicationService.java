package com.gastrogit.identity.application.service;

import com.gastrogit.identity.application.port.in.ManageUserBlockPort;
import com.gastrogit.identity.application.port.in.ReportContentPort;
import com.gastrogit.identity.application.port.out.ContentReportRepository;
import com.gastrogit.identity.application.port.out.ContentReportRepository.PublicRecipeTarget;
import com.gastrogit.identity.application.port.out.UserBlockRepository;
import com.gastrogit.identity.application.port.out.UserRepository;
import com.gastrogit.identity.domain.exception.InvalidUserException;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.identity.domain.model.ContentReport;
import com.gastrogit.identity.domain.model.ReportStatus;
import com.gastrogit.identity.domain.model.ReportTargetType;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserBlock;
import com.gastrogit.identity.domain.model.UserHandle;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ModerationApplicationService implements ManageUserBlockPort, ReportContentPort {

    private final UserRepository userRepository;
    private final UserBlockRepository userBlockRepository;
    private final ContentReportRepository contentReportRepository;

    public ModerationApplicationService(
            UserRepository userRepository,
            UserBlockRepository userBlockRepository,
            ContentReportRepository contentReportRepository) {
        this.userRepository = userRepository;
        this.userBlockRepository = userBlockRepository;
        this.contentReportRepository = contentReportRepository;
    }

    @Override
    @Transactional
    public void blockUser(UUID blockerUserId, String targetHandle) {
        UserHandle handle;
        try {
            handle = UserHandle.of(targetHandle);
        } catch (InvalidUserException e) {
            throw new UserNotFoundException("User not found with handle: " + targetHandle);
        }

        User target = userRepository
                .findByHandle(handle)
                .orElseThrow(() -> new UserNotFoundException("User not found with handle: " + targetHandle));

        UserBlock block = new UserBlock(blockerUserId, target.getId(), Instant.now());
        userBlockRepository.save(block);
    }

    @Override
    @Transactional
    public void unblockUser(UUID blockerUserId, String targetHandle) {
        UserHandle handle;
        try {
            handle = UserHandle.of(targetHandle);
        } catch (InvalidUserException e) {
            return;
        }

        userRepository
                .findByHandle(handle)
                .ifPresent(target -> userBlockRepository.delete(blockerUserId, target.getId()));
    }

    @Override
    @Transactional(readOnly = true)
    public List<User> listBlockedUsers(UUID blockerUserId) {
        return userBlockRepository.findBlockedUsersByBlockerId(blockerUserId);
    }

    @Override
    @Transactional
    public ContentReport reportRecipe(ReportRecipeCommand command) {
        if (command == null || command.reporterUserId() == null) {
            throw new InvalidUserException("Reporter user id must not be null");
        }

        ReportTargetType targetType = command.targetType() == null ? ReportTargetType.RECIPE : command.targetType();
        if (targetType == ReportTargetType.USER_PROFILE) {
            UserHandle handle;
            try {
                handle = UserHandle.of(command.ownerHandle());
            } catch (InvalidUserException e) {
                throw new UserNotFoundException("User not found with handle: " + command.ownerHandle());
            }

            User target = userRepository
                    .findByHandle(handle)
                    .orElseThrow(
                            () -> new UserNotFoundException("User not found with handle: " + command.ownerHandle()));

            if (command.reporterUserId().equals(target.getId())) {
                throw new InvalidUserException("Cannot report your own profile");
            }

            ContentReport report = ContentReport.builder()
                    .id(UUID.randomUUID())
                    .reporterUserId(command.reporterUserId())
                    .targetType(ReportTargetType.USER_PROFILE)
                    .targetRecipeId(null)
                    .targetOwnerHandle(target.getHandle().getValue())
                    .targetRecipeSlug(null)
                    .reason(command.reason())
                    .details(command.details())
                    .status(ReportStatus.OPEN)
                    .createdAt(Instant.now())
                    .build();

            return contentReportRepository.save(report);
        }

        if (command.recipeSlug() == null || command.recipeSlug().isBlank()) {
            throw new InvalidUserException("Recipe slug is required when targetType is RECIPE");
        }

        PublicRecipeTarget target = contentReportRepository
                .findPublicRecipeTarget(command.ownerHandle(), command.recipeSlug())
                .orElseThrow(() -> new UserNotFoundException(
                        "Public recipe not found: " + command.ownerHandle() + "/" + command.recipeSlug()));

        if (command.reporterUserId().equals(target.ownerId())) {
            throw new InvalidUserException("Cannot report your own recipe");
        }

        ContentReport report = ContentReport.builder()
                .id(UUID.randomUUID())
                .reporterUserId(command.reporterUserId())
                .targetType(ReportTargetType.RECIPE)
                .targetRecipeId(target.recipeId())
                .targetOwnerHandle(command.ownerHandle())
                .targetRecipeSlug(command.recipeSlug())
                .reason(command.reason())
                .details(command.details())
                .status(ReportStatus.OPEN)
                .createdAt(Instant.now())
                .build();

        return contentReportRepository.save(report);
    }
}
