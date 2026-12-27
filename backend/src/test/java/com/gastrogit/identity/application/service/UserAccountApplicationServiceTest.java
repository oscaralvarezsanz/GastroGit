package com.gastrogit.identity.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.identity.application.port.out.RefreshTokenRepository;
import com.gastrogit.identity.application.port.out.UserRepository;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserHandle;
import com.gastrogit.media.application.port.in.ManageMediaLifecyclePort;
import com.gastrogit.media.domain.exception.InvalidMediaException;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InOrder;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class UserAccountApplicationServiceTest {

    private static final UUID USER_ID_1 = UUID.fromString("00000000-0000-0000-0000-000000000001");
    private static final UUID USER_ID_2 = UUID.fromString("00000000-0000-0000-0000-000000000002");
    private static final UserHandle HANDLE_1 = UserHandle.of("oscar");

    @Mock
    private UserRepository userRepository;

    @Mock
    private RefreshTokenRepository refreshTokenRepository;

    @Mock
    private ManageMediaLifecyclePort manageMediaLifecyclePort;

    private UserAccountApplicationService service;

    @BeforeEach
    void setUp() {
        service = new UserAccountApplicationService(userRepository, refreshTokenRepository, manageMediaLifecyclePort);
    }

    @Nested
    @DisplayName("Get User Profile By ID")
    class GetByIdTests {

        @Test
        @DisplayName("Returns user when ID is found")
        void returnsUser() {
            User user = new User(USER_ID_1, HANDLE_1, "Oscar", null, "hash", Instant.now());
            when(userRepository.findById(USER_ID_1)).thenReturn(Optional.of(user));

            User result = service.getById(USER_ID_1);

            assertThat(result).isEqualTo(user);
        }

        @Test
        @DisplayName("Throws UserNotFoundException when ID does not exist")
        void throwsWhenNotFound() {
            when(userRepository.findById(USER_ID_1)).thenReturn(Optional.empty());

            assertThatThrownBy(() -> service.getById(USER_ID_1))
                    .isInstanceOf(UserNotFoundException.class)
                    .hasMessageContaining("User not found with id: " + USER_ID_1);
        }
    }

    @Nested
    @DisplayName("Get User Profile By Handle")
    class GetByHandleTests {

        @Test
        @DisplayName("Returns user when handle is found (with normalisation)")
        void returnsUserNormalised() {
            User user = new User(USER_ID_1, HANDLE_1, "Oscar", null, "hash", Instant.now());
            when(userRepository.findByHandle(HANDLE_1)).thenReturn(Optional.of(user));

            User result = service.getByHandle("  OSCAR  ");

            assertThat(result).isEqualTo(user);
        }

        @Test
        @DisplayName("Throws UserNotFoundException when handle does not exist")
        void throwsWhenNotFound() {
            when(userRepository.findByHandle(HANDLE_1)).thenReturn(Optional.empty());

            assertThatThrownBy(() -> service.getByHandle("oscar"))
                    .isInstanceOf(UserNotFoundException.class)
                    .hasMessageContaining("User not found with handle: oscar");
        }

        @Test
        @DisplayName("Throws UserNotFoundException on invalid handle string format")
        void throwsWhenHandleIsInvalid() {
            assertThatThrownBy(() -> service.getByHandle("invalid_handle!")).isInstanceOf(UserNotFoundException.class);
        }
    }

    @Nested
    @DisplayName("Batch Handle Lookup (findHandlesByIds)")
    class BatchHandleLookupTests {

        @Test
        @DisplayName("Returns empty map for empty or null collection")
        void handlesEmptyInput() {
            assertThat(service.findHandlesByIds(null)).isEmpty();
            assertThat(service.findHandlesByIds(List.of())).isEmpty();
        }

        @Test
        @DisplayName("Resolves handles for found IDs and skips missing IDs")
        void resolvesFoundHandles() {
            User user1 = new User(USER_ID_1, HANDLE_1, "Oscar", null, "hash", Instant.now());
            when(userRepository.findById(USER_ID_1)).thenReturn(Optional.of(user1));
            when(userRepository.findById(USER_ID_2)).thenReturn(Optional.empty());

            Map<UUID, UserHandle> map = service.findHandlesByIds(List.of(USER_ID_1, USER_ID_2));

            assertThat(map).hasSize(1);
            assertThat(map).containsEntry(USER_ID_1, HANDLE_1);
        }
    }

    @Nested
    @DisplayName("Account Deletion")
    class DeleteAccountTests {

        @Test
        @DisplayName("Deletes all refresh tokens and user when user exists")
        void deletesAccountSuccess() {
            User user = new User(USER_ID_1, HANDLE_1, "Oscar", null, "hash", Instant.now());
            when(userRepository.findById(USER_ID_1)).thenReturn(Optional.of(user));

            service.deleteAccount(USER_ID_1);

            verify(refreshTokenRepository).deleteAllByUserId(USER_ID_1);
            verify(userRepository).deleteById(USER_ID_1);
        }

        @Test
        void shouldEnqueueAllUserMediaBeforeDeletingUserAccount() {
            User user = new User(USER_ID_1, HANDLE_1, "Oscar", null, "hash", Instant.now());
            when(userRepository.findById(USER_ID_1)).thenReturn(Optional.of(user));

            service.deleteAccount(USER_ID_1);

            InOrder order = inOrder(manageMediaLifecyclePort, refreshTokenRepository, userRepository);
            order.verify(manageMediaLifecyclePort).enqueueAllUserMediaForDeletion(USER_ID_1);
            order.verify(refreshTokenRepository).deleteAllByUserId(USER_ID_1);
            order.verify(userRepository).deleteById(USER_ID_1);
        }

        @Test
        @DisplayName("Throws UserNotFoundException when user does not exist")
        void throwsWhenUserNotFound() {
            when(userRepository.findById(USER_ID_1)).thenReturn(Optional.empty());

            assertThatThrownBy(() -> service.deleteAccount(USER_ID_1))
                    .isInstanceOf(UserNotFoundException.class)
                    .hasMessageContaining("User not found with id: " + USER_ID_1);

            verify(manageMediaLifecyclePort, never()).enqueueAllUserMediaForDeletion(any());
            verify(refreshTokenRepository, never()).deleteAllByUserId(any());
            verify(userRepository, never()).deleteById(any());
        }
    }

    @Nested
    @DisplayName("Avatar Management")
    class AvatarTests {

        @Test
        void shouldUpdateAvatarAndEnqueueOldAvatarForDeletion() {
            UUID oldAvatarId = UUID.randomUUID();
            UUID newAvatarId = UUID.randomUUID();
            User existing = new User(USER_ID_1, HANDLE_1, "Oscar", null, "hash", Instant.now(), oldAvatarId);
            when(userRepository.findById(USER_ID_1)).thenReturn(Optional.of(existing));
            when(userRepository.save(any(User.class))).thenAnswer(inv -> inv.getArgument(0));

            User result = service.updateAvatar(USER_ID_1, newAvatarId);

            assertThat(result.getAvatarMediaId()).isEqualTo(newAvatarId);
            InOrder order = inOrder(manageMediaLifecyclePort, userRepository);
            order.verify(manageMediaLifecyclePort).validateOwnedReadyAvatar(USER_ID_1, newAvatarId);
            order.verify(userRepository)
                    .save(existing.toBuilder().avatarMediaId(newAvatarId).build());
            order.verify(manageMediaLifecyclePort).markDeletedAndEnqueue(oldAvatarId, "AVATAR_REPLACED");
        }

        @Test
        void shouldNotEnqueueDeletionWhenSettingFirstAvatar() {
            UUID newAvatarId = UUID.randomUUID();
            User existing = new User(USER_ID_1, HANDLE_1, "Oscar", null, "hash", Instant.now());
            when(userRepository.findById(USER_ID_1)).thenReturn(Optional.of(existing));
            when(userRepository.save(any(User.class))).thenAnswer(inv -> inv.getArgument(0));

            User result = service.updateAvatar(USER_ID_1, newAvatarId);

            assertThat(result.getAvatarMediaId()).isEqualTo(newAvatarId);
            verify(manageMediaLifecyclePort).validateOwnedReadyAvatar(USER_ID_1, newAvatarId);
            verify(manageMediaLifecyclePort, never()).markDeletedAndEnqueue(any(), any());
        }

        @Test
        void shouldNotEnqueueDeletionWhenUpdatingToSameAvatarId() {
            UUID avatarId = UUID.randomUUID();
            User existing = new User(USER_ID_1, HANDLE_1, "Oscar", null, "hash", Instant.now(), avatarId);
            when(userRepository.findById(USER_ID_1)).thenReturn(Optional.of(existing));

            User result = service.updateAvatar(USER_ID_1, avatarId);

            assertThat(result.getAvatarMediaId()).isEqualTo(avatarId);
            verify(manageMediaLifecyclePort).validateOwnedReadyAvatar(USER_ID_1, avatarId);
            verify(manageMediaLifecyclePort, never()).markDeletedAndEnqueue(any(), any());
            verify(userRepository, never()).save(any());
        }

        @Test
        void shouldNotSaveOrEnqueueWhenAvatarValidationFails() {
            UUID oldAvatarId = UUID.randomUUID();
            UUID invalidAvatarId = UUID.randomUUID();
            User existing = new User(USER_ID_1, HANDLE_1, "Oscar", null, "hash", Instant.now(), oldAvatarId);
            when(userRepository.findById(USER_ID_1)).thenReturn(Optional.of(existing));
            when(manageMediaLifecyclePort.validateOwnedReadyAvatar(USER_ID_1, invalidAvatarId))
                    .thenThrow(new InvalidMediaException("Avatar not ready"));

            assertThatThrownBy(() -> service.updateAvatar(USER_ID_1, invalidAvatarId))
                    .isInstanceOf(InvalidMediaException.class)
                    .hasMessageContaining("Avatar not ready");

            verify(userRepository, never()).save(any());
            verify(manageMediaLifecyclePort, never()).markDeletedAndEnqueue(any(), any());
        }

        @Test
        void shouldRemoveAvatarAndEnqueueOldAvatarForDeletion() {
            UUID oldAvatarId = UUID.randomUUID();
            User existing = new User(USER_ID_1, HANDLE_1, "Oscar", null, "hash", Instant.now(), oldAvatarId);
            when(userRepository.findById(USER_ID_1)).thenReturn(Optional.of(existing));
            when(userRepository.save(any(User.class))).thenAnswer(inv -> inv.getArgument(0));

            service.removeAvatar(USER_ID_1);

            InOrder order = inOrder(userRepository, manageMediaLifecyclePort);
            order.verify(userRepository)
                    .save(existing.toBuilder().avatarMediaId(null).build());
            order.verify(manageMediaLifecyclePort).markDeletedAndEnqueue(oldAvatarId, "AVATAR_REMOVED");
        }

        @Test
        void shouldDoNothingWhenRemovingAvatarAndUserHasNone() {
            User existing = new User(USER_ID_1, HANDLE_1, "Oscar", null, "hash", Instant.now());
            when(userRepository.findById(USER_ID_1)).thenReturn(Optional.of(existing));

            service.removeAvatar(USER_ID_1);

            verify(userRepository, never()).save(any());
            verify(manageMediaLifecyclePort, never()).markDeletedAndEnqueue(any(), any());
        }
    }
}
