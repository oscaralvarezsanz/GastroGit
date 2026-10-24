package com.gastrogit.identity.application.service;

import com.gastrogit.identity.application.port.in.DeleteAccountPort;
import com.gastrogit.identity.application.port.in.GetUserProfilePort;
import com.gastrogit.identity.application.port.out.RefreshTokenRepository;
import com.gastrogit.identity.application.port.out.UserRepository;
import com.gastrogit.identity.domain.exception.InvalidUserException;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserHandle;
import java.util.Collection;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;

@Service
public class UserAccountApplicationService implements GetUserProfilePort, DeleteAccountPort {

    private final UserRepository userRepository;
    private final RefreshTokenRepository refreshTokenRepository;

    public UserAccountApplicationService(UserRepository userRepository, RefreshTokenRepository refreshTokenRepository) {
        this.userRepository = userRepository;
        this.refreshTokenRepository = refreshTokenRepository;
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
    public void deleteAccount(UUID userId) {
        if (userRepository.findById(userId).isEmpty()) {
            throw new UserNotFoundException("User not found with id: " + userId);
        }
        refreshTokenRepository.deleteAllByUserId(userId);
        userRepository.deleteById(userId);
    }
}
