package com.gastrogit.identity.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.identity.application.port.out.RefreshTokenRepository;
import com.gastrogit.identity.application.port.out.UserRepository;
import com.gastrogit.identity.domain.exception.UserNotFoundException;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserHandle;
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
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class UserAccountApplicationServiceTest {

    private static final UUID USER_ID_1 = UUID.fromString("00000000-0000-0000-0000-000000000001");
    private static final UUID USER_ID_2 = UUID.fromString("00000000-0000-0000-0000-000000000002");
    private static final UserHandle HANDLE_1 = UserHandle.of("oscar");
    private static final UserHandle HANDLE_2 = UserHandle.of("luigi");

    @Mock
    private UserRepository userRepository;

    @Mock
    private RefreshTokenRepository refreshTokenRepository;

    private UserAccountApplicationService service;

    @BeforeEach
    void setUp() {
        service = new UserAccountApplicationService(userRepository, refreshTokenRepository);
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
        @DisplayName("Throws UserNotFoundException when user does not exist")
        void throwsWhenUserNotFound() {
            when(userRepository.findById(USER_ID_1)).thenReturn(Optional.empty());

            assertThatThrownBy(() -> service.deleteAccount(USER_ID_1))
                    .isInstanceOf(UserNotFoundException.class)
                    .hasMessageContaining("User not found with id: " + USER_ID_1);

            verify(refreshTokenRepository, never()).deleteAllByUserId(any());
            verify(userRepository, never()).deleteById(any());
        }
    }
}
