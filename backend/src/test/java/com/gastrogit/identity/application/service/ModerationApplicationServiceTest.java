package com.gastrogit.identity.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.identity.application.port.in.ReportContentPort.ReportRecipeCommand;
import com.gastrogit.identity.application.port.out.ContentReportRepository;
import com.gastrogit.identity.application.port.out.ContentReportRepository.PublicRecipeTarget;
import com.gastrogit.identity.application.port.out.UserBlockRepository;
import com.gastrogit.identity.application.port.out.UserRepository;
import com.gastrogit.identity.domain.exception.InvalidUserException;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.identity.domain.model.ContentReport;
import com.gastrogit.identity.domain.model.ReportReason;
import com.gastrogit.identity.domain.model.ReportStatus;
import com.gastrogit.identity.domain.model.ReportTargetType;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserBlock;
import com.gastrogit.identity.domain.model.UserHandle;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class ModerationApplicationServiceTest {

    private UserRepository userRepository;
    private UserBlockRepository userBlockRepository;
    private ContentReportRepository contentReportRepository;
    private ModerationApplicationService service;

    @BeforeEach
    void setUp() {
        userRepository = mock(UserRepository.class);
        userBlockRepository = mock(UserBlockRepository.class);
        contentReportRepository = mock(ContentReportRepository.class);
        service = new ModerationApplicationService(userRepository, userBlockRepository, contentReportRepository);
    }

    @Test
    void blockUserShouldSaveUserBlock() {
        UUID blockerId = UUID.randomUUID();
        UUID targetId = UUID.randomUUID();
        User target = User.builder()
                .id(targetId)
                .handle(UserHandle.of("oscar"))
                .displayName("Oscar")
                .passwordHash("hashed-password")
                .createdAt(Instant.now())
                .build();
        when(userRepository.findByHandle(UserHandle.of("oscar"))).thenReturn(Optional.of(target));

        service.blockUser(blockerId, "oscar");

        verify(userBlockRepository).save(any(UserBlock.class));
    }

    @Test
    void blockUserShouldRejectSelfBlock() {
        UUID userId = UUID.randomUUID();
        User self = User.builder()
                .id(userId)
                .handle(UserHandle.of("oscar"))
                .displayName("Oscar")
                .passwordHash("hashed-password")
                .createdAt(Instant.now())
                .build();
        when(userRepository.findByHandle(UserHandle.of("oscar"))).thenReturn(Optional.of(self));

        assertThatThrownBy(() -> service.blockUser(userId, "oscar")).isInstanceOf(InvalidUserException.class);
    }

    @Test
    void blockUserShouldThrowWhenHandleNotFound() {
        when(userRepository.findByHandle(UserHandle.of("missing"))).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.blockUser(UUID.randomUUID(), "missing"))
                .isInstanceOf(UserNotFoundException.class);
    }

    @Test
    void reportRecipeShouldSaveOpenReport() {
        UUID reporterId = UUID.randomUUID();
        UUID ownerId = UUID.randomUUID();
        UUID recipeId = UUID.randomUUID();
        when(contentReportRepository.findPublicRecipeTarget("oscar", "carbonara-clasica"))
                .thenReturn(Optional.of(new PublicRecipeTarget(recipeId, ownerId)));
        when(contentReportRepository.save(any(ContentReport.class))).thenAnswer(inv -> inv.getArgument(0));

        ContentReport result = service.reportRecipe(new ReportRecipeCommand(
                reporterId, "oscar", "carbonara-clasica", ReportReason.INAPPROPRIATE, "Spam links"));

        assertThat(result.getStatus()).isEqualTo(ReportStatus.OPEN);
        assertThat(result.getTargetRecipeId()).isEqualTo(recipeId);
        verify(contentReportRepository).save(any(ContentReport.class));
    }

    @Test
    void reportRecipeShouldRejectSelfReporting() {
        UUID ownerId = UUID.randomUUID();
        UUID recipeId = UUID.randomUUID();
        when(contentReportRepository.findPublicRecipeTarget("oscar", "carbonara-clasica"))
                .thenReturn(Optional.of(new PublicRecipeTarget(recipeId, ownerId)));

        assertThatThrownBy(() -> service.reportRecipe(
                        new ReportRecipeCommand(ownerId, "oscar", "carbonara-clasica", ReportReason.SPAM, null)))
                .isInstanceOf(InvalidUserException.class)
                .hasMessageContaining("own recipe");
    }

    @Test
    void shouldCreateUserProfileReportWithoutRecipeSlug() {
        UUID reporterId = UUID.randomUUID();
        UUID targetId = UUID.randomUUID();
        User target = User.builder()
                .id(targetId)
                .handle(UserHandle.of("oscar"))
                .displayName("Oscar")
                .passwordHash("hashed-password")
                .createdAt(Instant.now())
                .build();
        when(userRepository.findByHandle(UserHandle.of("oscar"))).thenReturn(Optional.of(target));
        when(contentReportRepository.save(any(ContentReport.class))).thenAnswer(inv -> inv.getArgument(0));

        ContentReport result = service.reportRecipe(new ReportRecipeCommand(
                reporterId,
                "oscar",
                null, // no recipe slug for profile report
                ReportReason.INAPPROPRIATE,
                "Offensive avatar",
                ReportTargetType.USER_PROFILE));

        assertThat(result.getTargetType()).isEqualTo(ReportTargetType.USER_PROFILE);
        assertThat(result.getTargetOwnerHandle()).isEqualTo("oscar");
        assertThat(result.getTargetRecipeId()).isNull();
        assertThat(result.getTargetRecipeSlug()).isNull();
        assertThat(result.getStatus()).isEqualTo(ReportStatus.OPEN);
        verify(contentReportRepository).save(any(ContentReport.class));
        verify(contentReportRepository, never()).findPublicRecipeTarget(any(), any());
    }

    @Test
    void shouldRejectSelfReportingForUserProfile() {
        UUID userId = UUID.randomUUID();
        User self = User.builder()
                .id(userId)
                .handle(UserHandle.of("oscar"))
                .displayName("Oscar")
                .passwordHash("hashed-password")
                .createdAt(Instant.now())
                .build();
        when(userRepository.findByHandle(UserHandle.of("oscar"))).thenReturn(Optional.of(self));

        assertThatThrownBy(() -> service.reportRecipe(new ReportRecipeCommand(
                        userId, "oscar", null, ReportReason.SPAM, null, ReportTargetType.USER_PROFILE)))
                .isInstanceOf(InvalidUserException.class)
                .hasMessageContaining("own profile");

        verify(contentReportRepository, never()).save(any());
    }

    @Test
    void shouldThrowWhenUserProfileReportTargetDoesNotExist() {
        UUID reporterId = UUID.randomUUID();
        when(userRepository.findByHandle(UserHandle.of("missing"))).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.reportRecipe(new ReportRecipeCommand(
                        reporterId, "missing", null, ReportReason.SPAM, null, ReportTargetType.USER_PROFILE)))
                .isInstanceOf(UserNotFoundException.class)
                .hasMessageContaining("missing");

        verify(contentReportRepository, never()).save(any());
    }

    @Test
    void shouldDefaultNullTargetTypeToRecipeAndRequireRecipeSlug() {
        UUID reporterId = UUID.randomUUID();

        assertThatThrownBy(() -> service.reportRecipe(new ReportRecipeCommand(
                        reporterId, "oscar", null, ReportReason.SPAM, null, null))) // explicit null targetType
                .isInstanceOf(InvalidUserException.class)
                .hasMessageContaining("Recipe slug is required");

        verify(contentReportRepository, never()).findPublicRecipeTarget(any(), any());
        verify(contentReportRepository, never()).save(any());
    }

    @Test
    void shouldDefaultNullTargetTypeToRecipeWhenRecipeSlugProvided() {
        UUID reporterId = UUID.randomUUID();
        UUID ownerId = UUID.randomUUID();
        UUID recipeId = UUID.randomUUID();
        when(contentReportRepository.findPublicRecipeTarget("oscar", "carbonara-clasica"))
                .thenReturn(Optional.of(new PublicRecipeTarget(recipeId, ownerId)));
        when(contentReportRepository.save(any(ContentReport.class))).thenAnswer(inv -> inv.getArgument(0));

        ContentReport result = service.reportRecipe(new ReportRecipeCommand(
                reporterId, "oscar", "carbonara-clasica", ReportReason.SPAM, null, null)); // explicit null targetType

        assertThat(result.getTargetType()).isEqualTo(ReportTargetType.RECIPE);
        assertThat(result.getTargetRecipeId()).isEqualTo(recipeId);
        assertThat(result.getTargetRecipeSlug()).isEqualTo("carbonara-clasica");
    }
}
