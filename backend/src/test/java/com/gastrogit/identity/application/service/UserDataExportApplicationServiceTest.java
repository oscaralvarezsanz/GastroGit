package com.gastrogit.identity.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.gastrogit.identity.application.port.out.UserBlockRepository;
import com.gastrogit.identity.application.port.out.UserDataExportRepository;
import com.gastrogit.identity.application.port.out.UserRepository;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserDataExport;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedBranchData;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedCommitData;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedMediaData;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedRecipeData;
import com.gastrogit.identity.domain.model.UserHandle;
import com.gastrogit.media.application.port.in.ManageMediaLifecyclePort;
import com.gastrogit.media.domain.model.ExportedMediaAsset;
import com.gastrogit.media.domain.model.MediaPurpose;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.Test;

class UserDataExportApplicationServiceTest {

    @Test
    void shouldAssembleCompleteUserDataExport() {
        UserRepository userRepository = mock(UserRepository.class);
        UserBlockRepository userBlockRepository = mock(UserBlockRepository.class);
        UserDataExportRepository exportRepository = mock(UserDataExportRepository.class);
        ManageMediaLifecyclePort manageMediaLifecyclePort = mock(ManageMediaLifecyclePort.class);
        UserDataExportApplicationService service = new UserDataExportApplicationService(
                userRepository, userBlockRepository, exportRepository, manageMediaLifecyclePort);

        UUID userId = UUID.randomUUID();
        User user = User.builder()
                .id(userId)
                .handle(UserHandle.of("oscar"))
                .displayName("Oscar")
                .email("oscar@example.com")
                .passwordHash("hashed")
                .createdAt(Instant.now())
                .build();
        User blocked = User.builder()
                .id(UUID.randomUUID())
                .handle(UserHandle.of("spammer"))
                .displayName("Spammer")
                .passwordHash("hashed")
                .createdAt(Instant.now())
                .build();
        ExportedRecipeData recipe = new ExportedRecipeData(
                UUID.randomUUID(),
                "Carbonara",
                "carbonara",
                "Classic Roman",
                "PUBLIC",
                Instant.now(),
                List.of(new ExportedBranchData("main", UUID.randomUUID(), Instant.now())),
                List.of(new ExportedCommitData(
                        UUID.randomUUID(), "a".repeat(64), null, null, "Initial", "{}", Instant.now())));

        when(userRepository.findById(userId)).thenReturn(Optional.of(user));
        when(userBlockRepository.findBlockedUsersByBlockerId(userId)).thenReturn(List.of(blocked));
        when(exportRepository.findExportedRecipesByOwnerId(userId)).thenReturn(List.of(recipe));
        when(manageMediaLifecyclePort.exportUserMedia(userId)).thenReturn(List.of());

        UserDataExport export = service.exportUserData(userId);

        assertThat(export.getUser().getHandle().getValue()).isEqualTo("oscar");
        assertThat(export.getBlockedHandles()).containsExactly("spammer");
        assertThat(export.getRecipes()).hasSize(1);
        assertThat(export.getRecipes().get(0).branches()).hasSize(1);
        assertThat(export.getRecipes().get(0).commits()).hasSize(1);
        assertThat(export.getMedia()).isEmpty();
    }

    @Test
    void shouldIncludeExportedMediaAssetsInUserDataExport() {
        UserRepository userRepository = mock(UserRepository.class);
        UserBlockRepository userBlockRepository = mock(UserBlockRepository.class);
        UserDataExportRepository exportRepository = mock(UserDataExportRepository.class);
        ManageMediaLifecyclePort manageMediaLifecyclePort = mock(ManageMediaLifecyclePort.class);
        UserDataExportApplicationService service = new UserDataExportApplicationService(
                userRepository, userBlockRepository, exportRepository, manageMediaLifecyclePort);

        UUID userId = UUID.randomUUID();
        UUID mediaId = UUID.randomUUID();
        Instant createdAt = Instant.parse("2026-12-20T10:00:00Z");
        Instant expiresAt = Instant.parse("2026-12-26T22:00:00Z");
        User user = User.builder()
                .id(userId)
                .handle(UserHandle.of("oscar"))
                .displayName("Oscar")
                .email("oscar@example.com")
                .passwordHash("hashed")
                .createdAt(createdAt)
                .avatarMediaId(mediaId)
                .build();
        ExportedMediaAsset mediaAsset = ExportedMediaAsset.builder()
                .id(mediaId)
                .purpose(MediaPurpose.AVATAR)
                .contentType("image/webp")
                .sizeBytes(24_576L)
                .sha256("b".repeat(64))
                .createdAt(createdAt)
                .downloadUrl("https://cdn.gastrogit.test/avatars/oscar.webp?sig=abc")
                .downloadUrlExpiresAt(expiresAt)
                .build();

        when(userRepository.findById(userId)).thenReturn(Optional.of(user));
        when(userBlockRepository.findBlockedUsersByBlockerId(userId)).thenReturn(List.of());
        when(exportRepository.findExportedRecipesByOwnerId(userId)).thenReturn(List.of());
        when(manageMediaLifecyclePort.exportUserMedia(userId)).thenReturn(List.of(mediaAsset));

        UserDataExport export = service.exportUserData(userId);

        assertThat(export.getMedia())
                .containsExactly(new ExportedMediaData(
                        mediaId,
                        "AVATAR",
                        "image/webp",
                        24_576L,
                        "b".repeat(64),
                        createdAt,
                        "https://cdn.gastrogit.test/avatars/oscar.webp?sig=abc",
                        expiresAt));
    }
}
