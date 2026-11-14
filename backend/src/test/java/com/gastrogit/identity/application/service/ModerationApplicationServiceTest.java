package com.gastrogit.identity.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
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
}
