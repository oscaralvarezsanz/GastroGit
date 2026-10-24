package com.gastrogit.identity.application.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.identity.application.port.in.AuthenticateUserPort.LoginCommand;
import com.gastrogit.identity.application.port.in.RegisterUserPort.RegisterCommand;
import com.gastrogit.identity.application.port.out.AccessTokenIssuerPort;
import com.gastrogit.identity.application.port.out.PasswordHasherPort;
import com.gastrogit.identity.application.port.out.RefreshTokenRepository;
import com.gastrogit.identity.application.port.out.UserRepository;
import com.gastrogit.identity.domain.exception.AuthenticationFailedException;
import com.gastrogit.identity.domain.exception.DuplicateHandleException;
import com.gastrogit.identity.domain.exception.InvalidUserException;
import com.gastrogit.identity.domain.exception.TokenCompromisedException;
import com.gastrogit.identity.domain.model.AuthTokens;
import com.gastrogit.identity.domain.model.RefreshToken;
import com.gastrogit.identity.domain.model.User;
import com.gastrogit.identity.domain.model.UserHandle;
import java.time.Duration;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class AuthApplicationServiceTest {

    private static final UUID USER_ID = UUID.fromString("00000000-0000-0000-0000-000000000001");
    private static final UserHandle HANDLE = UserHandle.of("oscar");
    private static final String RAW_PASSWORD = "CarbonaraSecret123!";
    private static final String PASSWORD_HASH = "hashed_secret";

    @Mock
    private UserRepository userRepository;

    @Mock
    private RefreshTokenRepository refreshTokenRepository;

    @Mock
    private PasswordHasherPort passwordHasherPort;

    @Mock
    private AccessTokenIssuerPort accessTokenIssuerPort;

    private AuthApplicationService authService;

    @BeforeEach
    void setUp() {
        authService = new AuthApplicationService(
                userRepository, refreshTokenRepository, passwordHasherPort, accessTokenIssuerPort);
    }

    @Nested
    @DisplayName("User Registration")
    class RegisterTests {

        @Test
        @DisplayName("Happy path: hashes password, saves user, and issues initial tokens")
        void registerSuccess() {
            RegisterCommand command = new RegisterCommand("oscar", "Oscar Álvarez", RAW_PASSWORD);

            when(userRepository.existsByHandle(HANDLE)).thenReturn(false);
            when(passwordHasherPort.hash(RAW_PASSWORD)).thenReturn(PASSWORD_HASH);
            when(userRepository.save(any(User.class))).thenAnswer(inv -> inv.getArgument(0));
            when(accessTokenIssuerPort.issueAccessToken(any(User.class), any(Instant.class), any(Instant.class)))
                    .thenReturn("access_jwt_123");
            when(accessTokenIssuerPort.generateRawRefreshToken()).thenReturn("raw_refresh_123");

            AuthTokens tokens = authService.register(command);

            assertThat(tokens.getUser().getHandle()).isEqualTo(HANDLE);
            assertThat(tokens.getUser().getDisplayName()).isEqualTo("Oscar Álvarez");
            assertThat(tokens.getAccessToken()).isEqualTo("access_jwt_123");
            assertThat(tokens.getRefreshToken()).isEqualTo("raw_refresh_123");
            assertThat(tokens.getAccessTokenExpiresInSeconds()).isEqualTo(900L);

            verify(refreshTokenRepository).save(any(RefreshToken.class));
        }

        @Test
        @DisplayName("Rejects registration if handle is already taken")
        void duplicateHandleThrowsException() {
            RegisterCommand command = new RegisterCommand("oscar", "Oscar Álvarez", RAW_PASSWORD);
            when(userRepository.existsByHandle(HANDLE)).thenReturn(true);

            assertThatThrownBy(() -> authService.register(command))
                    .isInstanceOf(DuplicateHandleException.class)
                    .hasMessageContaining("User handle already in use: oscar");

            verify(userRepository, never()).save(any());
        }

        @Test
        @DisplayName("Rejects registration if password is invalid")
        void invalidPasswordThrowsException() {
            RegisterCommand command = new RegisterCommand("oscar", "Oscar Álvarez", "short");

            assertThatThrownBy(() -> authService.register(command))
                    .isInstanceOf(InvalidUserException.class)
                    .hasMessageContaining("Password must be between 8 and 128 characters");

            verify(userRepository, never()).save(any());
        }
    }

    @Nested
    @DisplayName("User Authentication")
    class AuthenticateTests {

        @Test
        @DisplayName("Happy path: issues access token and refresh token on valid credentials")
        void authenticateSuccess() {
            LoginCommand command = new LoginCommand("oscar", RAW_PASSWORD);
            User user = new User(USER_ID, HANDLE, "Oscar Álvarez", null, PASSWORD_HASH, Instant.now());

            when(userRepository.findByHandle(HANDLE)).thenReturn(Optional.of(user));
            when(passwordHasherPort.matches(RAW_PASSWORD, PASSWORD_HASH)).thenReturn(true);
            when(accessTokenIssuerPort.issueAccessToken(any(User.class), any(Instant.class), any(Instant.class)))
                    .thenReturn("access_jwt_login");
            when(accessTokenIssuerPort.generateRawRefreshToken()).thenReturn("raw_refresh_login");

            AuthTokens tokens = authService.authenticate(command);

            assertThat(tokens.getAccessToken()).isEqualTo("access_jwt_login");
            assertThat(tokens.getRefreshToken()).isEqualTo("raw_refresh_login");
            verify(refreshTokenRepository).save(any(RefreshToken.class));
        }

        @Test
        @DisplayName("Rejects authentication if password does not match")
        void wrongPasswordThrowsException() {
            LoginCommand command = new LoginCommand("oscar", "WrongPassword123!");
            User user = new User(USER_ID, HANDLE, "Oscar Álvarez", null, PASSWORD_HASH, Instant.now());

            when(userRepository.findByHandle(HANDLE)).thenReturn(Optional.of(user));
            when(passwordHasherPort.matches("WrongPassword123!", PASSWORD_HASH)).thenReturn(false);

            assertThatThrownBy(() -> authService.authenticate(command))
                    .isInstanceOf(AuthenticationFailedException.class)
                    .hasMessage("Invalid handle or password");
        }

        @Test
        @DisplayName("Rejects authentication if user does not exist")
        void unknownUserThrowsException() {
            LoginCommand command = new LoginCommand("oscar", RAW_PASSWORD);
            when(userRepository.findByHandle(HANDLE)).thenReturn(Optional.empty());

            assertThatThrownBy(() -> authService.authenticate(command))
                    .isInstanceOf(AuthenticationFailedException.class)
                    .hasMessage("Invalid handle or password");
        }

        @Test
        @DisplayName("Rejects authentication if handle format is invalid without leaking detail")
        void invalidHandleFormatThrowsAuthFailedException() {
            LoginCommand command = new LoginCommand("invalid_handle_with_underscores", RAW_PASSWORD);

            assertThatThrownBy(() -> authService.authenticate(command))
                    .isInstanceOf(AuthenticationFailedException.class)
                    .hasMessage("Invalid handle or password");
        }
    }

    @Nested
    @DisplayName("Refresh Token Rotation")
    class RefreshTokenRotationTests {

        private RefreshToken activeToken;
        private User user;
        private String rawToken;
        private String tokenHash;

        @BeforeEach
        void setUpTokens() {
            rawToken = "active_raw_refresh_token_123456789";
            tokenHash = RefreshToken.hashRawToken(rawToken);
            user = new User(USER_ID, HANDLE, "Oscar", null, PASSWORD_HASH, Instant.now());

            activeToken = RefreshToken.builder()
                    .id(UUID.randomUUID())
                    .userId(USER_ID)
                    .familyId(UUID.randomUUID())
                    .tokenHash(tokenHash)
                    .createdAt(Instant.now().minus(Duration.ofDays(1)))
                    .expiresAt(Instant.now().plus(Duration.ofDays(29)))
                    .build();
        }

        @Test
        @DisplayName("Happy path: rotates active refresh token and returns new AuthTokens")
        void refreshSuccess() {
            when(refreshTokenRepository.findByTokenHash(tokenHash)).thenReturn(Optional.of(activeToken));
            when(userRepository.findById(USER_ID)).thenReturn(Optional.of(user));
            when(accessTokenIssuerPort.generateRawRefreshToken()).thenReturn("new_raw_refresh_token");
            when(accessTokenIssuerPort.issueAccessToken(any(User.class), any(Instant.class), any(Instant.class)))
                    .thenReturn("new_access_jwt");

            AuthTokens tokens = authService.refresh(rawToken);

            assertThat(tokens.getRefreshToken()).isEqualTo("new_raw_refresh_token");
            assertThat(tokens.getAccessToken()).isEqualTo("new_access_jwt");

            // Verify new token saved and old token marked revoked
            ArgumentCaptor<RefreshToken> captor = ArgumentCaptor.forClass(RefreshToken.class);
            verify(refreshTokenRepository, org.mockito.Mockito.times(2)).save(captor.capture());

            RefreshToken savedNew = captor.getAllValues().get(0);
            RefreshToken savedRevokedOld = captor.getAllValues().get(1);

            assertThat(savedNew.getTokenHash()).isEqualTo(RefreshToken.hashRawToken("new_raw_refresh_token"));
            assertThat(savedNew.getFamilyId()).isEqualTo(activeToken.getFamilyId());

            assertThat(savedRevokedOld.isRevoked()).isTrue();
            assertThat(savedRevokedOld.getReplacedByTokenId()).isEqualTo(savedNew.getId());
        }

        @Test
        @DisplayName("Rejects refresh with null or blank token")
        void rejectsBlankToken() {
            assertThatThrownBy(() -> authService.refresh(""))
                    .isInstanceOf(AuthenticationFailedException.class)
                    .hasMessage("Refresh token is required");
        }

        @Test
        @DisplayName("Rejects refresh with unknown token")
        void rejectsUnknownToken() {
            when(refreshTokenRepository.findByTokenHash(tokenHash)).thenReturn(Optional.empty());

            assertThatThrownBy(() -> authService.refresh(rawToken))
                    .isInstanceOf(AuthenticationFailedException.class)
                    .hasMessage("Invalid refresh token");
        }

        @Test
        @DisplayName("Rejects refresh with expired token")
        void rejectsExpiredToken() {
            RefreshToken expiredToken = activeToken.toBuilder()
                    .expiresAt(Instant.now().minusSeconds(10))
                    .build();
            when(refreshTokenRepository.findByTokenHash(tokenHash)).thenReturn(Optional.of(expiredToken));

            assertThatThrownBy(() -> authService.refresh(rawToken))
                    .isInstanceOf(AuthenticationFailedException.class)
                    .hasMessage("Refresh token has expired");
        }

        @Test
        @DisplayName("Reuse detection: presenting an already-revoked token revokes the entire family")
        void reuseDetectionRevokesFamily() {
            RefreshToken revokedToken = activeToken.toBuilder()
                    .revokedAt(Instant.now().minusSeconds(60))
                    .replacedByTokenId(UUID.randomUUID())
                    .build();

            when(refreshTokenRepository.findByTokenHash(tokenHash)).thenReturn(Optional.of(revokedToken));

            assertThatThrownBy(() -> authService.refresh(rawToken))
                    .isInstanceOf(TokenCompromisedException.class)
                    .hasMessageContaining("Refresh token reuse detected; token family revoked");

            verify(refreshTokenRepository).revokeFamily(eq(revokedToken.getFamilyId()), any(Instant.class));
        }
    }

    @Nested
    @DisplayName("Revoke Refresh Token")
    class RevokeTests {

        @Test
        @DisplayName("Revokes token family if token is found and active")
        void revokeSuccess() {
            String rawToken = "raw_token_to_revoke";
            String tokenHash = RefreshToken.hashRawToken(rawToken);

            RefreshToken token = RefreshToken.builder()
                    .id(UUID.randomUUID())
                    .userId(USER_ID)
                    .familyId(UUID.randomUUID())
                    .tokenHash(tokenHash)
                    .createdAt(Instant.now())
                    .expiresAt(Instant.now().plus(Duration.ofDays(10)))
                    .build();

            when(refreshTokenRepository.findByTokenHash(tokenHash)).thenReturn(Optional.of(token));

            authService.revoke(rawToken);

            verify(refreshTokenRepository).revokeFamily(eq(token.getFamilyId()), any(Instant.class));
        }

        @Test
        @DisplayName("Revoke with null or blank token is a no-op")
        void revokeBlankIsNoOp() {
            assertThatCode(() -> authService.revoke("   ")).doesNotThrowAnyException();
            verify(refreshTokenRepository, never()).findByTokenHash(any());
        }

        @Test
        @DisplayName("Revoke with already-revoked token does not call revokeFamily again")
        void revokeAlreadyRevokedIsNoOp() {
            String rawToken = "raw_token_already_revoked";
            String tokenHash = RefreshToken.hashRawToken(rawToken);

            RefreshToken token = RefreshToken.builder()
                    .id(UUID.randomUUID())
                    .userId(USER_ID)
                    .familyId(UUID.randomUUID())
                    .tokenHash(tokenHash)
                    .createdAt(Instant.now())
                    .expiresAt(Instant.now().plus(Duration.ofDays(10)))
                    .revokedAt(Instant.now())
                    .build();

            when(refreshTokenRepository.findByTokenHash(tokenHash)).thenReturn(Optional.of(token));

            authService.revoke(rawToken);

            verify(refreshTokenRepository, never()).revokeFamily(any(), any());
        }
    }
}
