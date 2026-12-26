package com.gastrogit.identity.application.service;

import com.gastrogit.identity.application.port.in.ExportUserDataPort;
import com.gastrogit.identity.application.port.out.UserBlockRepository;
import com.gastrogit.identity.application.port.out.UserDataExportRepository;
import com.gastrogit.identity.application.port.out.UserRepository;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserDataExport;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedMediaData;
import com.gastrogit.identity.domain.model.UserDataExport.ExportedRecipeData;
import com.gastrogit.media.application.port.in.ManageMediaLifecyclePort;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class UserDataExportApplicationService implements ExportUserDataPort {

    private final UserRepository userRepository;
    private final UserBlockRepository userBlockRepository;
    private final UserDataExportRepository userDataExportRepository;
    private final ManageMediaLifecyclePort manageMediaLifecyclePort;

    public UserDataExportApplicationService(
            UserRepository userRepository,
            UserBlockRepository userBlockRepository,
            UserDataExportRepository userDataExportRepository,
            ManageMediaLifecyclePort manageMediaLifecyclePort) {
        this.userRepository = userRepository;
        this.userBlockRepository = userBlockRepository;
        this.userDataExportRepository = userDataExportRepository;
        this.manageMediaLifecyclePort = manageMediaLifecyclePort;
    }

    @Override
    @Transactional(readOnly = true)
    public UserDataExport exportUserData(UUID userId) {
        User user = userRepository
                .findById(userId)
                .orElseThrow(() -> new UserNotFoundException("User not found with id: " + userId));

        List<String> blockedHandles = userBlockRepository.findBlockedUsersByBlockerId(userId).stream()
                .map(blocked -> blocked.getHandle().getValue())
                .toList();

        List<ExportedRecipeData> recipes = userDataExportRepository.findExportedRecipesByOwnerId(userId);
        List<ExportedMediaData> media = manageMediaLifecyclePort.exportUserMedia(userId).stream()
                .map(asset -> new ExportedMediaData(
                        asset.getId(),
                        asset.getPurpose().name(),
                        asset.getContentType(),
                        asset.getSizeBytes(),
                        asset.getSha256(),
                        asset.getCreatedAt(),
                        asset.getDownloadUrl(),
                        asset.getDownloadUrlExpiresAt()))
                .toList();

        return UserDataExport.builder()
                .exportedAt(Instant.now())
                .user(user)
                .blockedHandles(blockedHandles)
                .recipes(recipes)
                .media(media)
                .build();
    }
}
