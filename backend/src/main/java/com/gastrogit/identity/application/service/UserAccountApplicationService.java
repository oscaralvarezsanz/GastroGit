package com.gastrogit.identity.application.service;

import com.gastrogit.identity.application.port.in.DeleteAccountPort;
import com.gastrogit.identity.application.port.in.GetUserProfilePort;
import com.gastrogit.identity.application.port.in.UpdateAvatarPort;
import com.gastrogit.identity.application.port.out.RefreshTokenRepository;
import com.gastrogit.identity.application.port.out.UserRepository;
import com.gastrogit.identity.domain.exception.InvalidUserException;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserHandle;
import com.gastrogit.media.application.port.in.ManageMediaLifecyclePort;
import java.util.Collection;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class UserAccountApplicationService implements GetUserProfilePort, DeleteAccountPort, UpdateAvatarPort {

    private final UserRepository userRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final ManageMediaLifecyclePort manageMediaLifecyclePort;

    public UserAccountApplicationService(
            UserRepository userRepository,
            RefreshTokenRepository refreshTokenRepository,
            ManageMediaLifecyclePort manageMediaLifecyclePort) {
        this.userRepository = userRepository;
        this.refreshTokenRepository = refreshTokenRepository;
        this.manageMediaLifecyclePort = manageMediaLifecyclePort;
    }

    @Override
    public User getById(UUID userId) {
        return userRepository
                .findById(userId)
                .orElseThrow(() -> new UserNotFoundException("User not found with id: " + userId));
    }

    @Override
    public User getByHandle(String handle) {
        UserHandle userHandle;
        try {
            userHandle = UserHandle.of(handle);
        } catch (InvalidUserException e) {
            throw new UserNotFoundException("User not found with handle: " + handle);
        }

        return userRepository
                .findByHandle(userHandle)
                .orElseThrow(() -> new UserNotFoundException("User not found with handle: " + handle));
    }

    @Override
    public Map<UUID, UserHandle> findHandlesByIds(Collection<UUID> userIds) {
        if (userIds == null || userIds.isEmpty()) {
            return Map.of();
        }
        return userIds.stream()
                .distinct()
                .map(userRepository::findById)
                .filter(Optional::isPresent)
                .map(Optional::get)
                .collect(Collectors.toMap(User::getId, User::getHandle));
    }

    @Override
    @Transactional
    public User updateAvatar(UUID userId, UUID mediaId) {
        User user = userRepository
                .findById(userId)
                .orElseThrow(() -> new UserNotFoundException("User not found with id: " + userId));
        manageMediaLifecyclePort.validateOwnedReadyAvatar(userId, mediaId);

        UUID previousAvatarMediaId = user.getAvatarMediaId();
        if (mediaId.equals(previousAvatarMediaId)) {
            return user;
        }

        User updated =
                userRepository.save(user.toBuilder().avatarMediaId(mediaId).build());
        if (previousAvatarMediaId != null) {
            manageMediaLifecyclePort.markDeletedAndEnqueue(previousAvatarMediaId, "AVATAR_REPLACED");
        }
        return updated;
    }

    @Override
    @Transactional
    public void removeAvatar(UUID userId) {
        User user = userRepository
                .findById(userId)
                .orElseThrow(() -> new UserNotFoundException("User not found with id: " + userId));
        UUID previousAvatarMediaId = user.getAvatarMediaId();
        if (previousAvatarMediaId == null) {
            return;
        }
        userRepository.save(user.toBuilder().avatarMediaId(null).build());
        manageMediaLifecyclePort.markDeletedAndEnqueue(previousAvatarMediaId, "AVATAR_REMOVED");
    }

    @Override
    @Transactional
    public void deleteAccount(UUID userId) {
        if (userRepository.findById(userId).isEmpty()) {
            throw new UserNotFoundException("User not found with id: " + userId);
        }
        manageMediaLifecyclePort.enqueueAllUserMediaForDeletion(userId);
        refreshTokenRepository.deleteAllByUserId(userId);
        userRepository.deleteById(userId);
    }
}
