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
import com.gastrogit.identity.domain.model.UserDataExport.ExportedRecipeData;
import com.gastrogit.identity.domain.model.UserHandle;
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
        UserDataExportApplicationService service =
                new UserDataExportApplicationService(userRepository, userBlockRepository, exportRepository);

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

        UserDataExport export = service.exportUserData(userId);

        assertThat(export.getUser().getHandle().getValue()).isEqualTo("oscar");
        assertThat(export.getBlockedHandles()).containsExactly("spammer");
        assertThat(export.getRecipes()).hasSize(1);
        assertThat(export.getRecipes().get(0).branches()).hasSize(1);
        assertThat(export.getRecipes().get(0).commits()).hasSize(1);
    }
}
