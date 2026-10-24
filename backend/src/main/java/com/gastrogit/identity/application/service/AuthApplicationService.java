package com.gastrogit.identity.application.service;

import com.gastrogit.identity.application.port.in.AuthenticateUserPort;
import com.gastrogit.identity.application.port.in.RefreshAccessTokenPort;
import com.gastrogit.identity.application.port.in.RegisterUserPort;
import com.gastrogit.identity.application.port.in.RevokeRefreshTokenPort;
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
import org.springframework.stereotype.Service;

@Service
public class AuthApplicationService
        implements RegisterUserPort, AuthenticateUserPort, RefreshAccessTokenPort, RevokeRefreshTokenPort {

    public static final Duration ACCESS_TOKEN_TTL = Duration.ofMinutes(15);
    public static final Duration REFRESH_TOKEN_TTL = Duration.ofDays(30);

    private final UserRepository userRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final PasswordHasherPort passwordHasherPort;
    private final AccessTokenIssuerPort accessTokenIssuerPort;

    public AuthApplicationService(
            UserRepository userRepository,
            RefreshTokenRepository refreshTokenRepository,
            PasswordHasherPort passwordHasherPort,
            AccessTokenIssuerPort accessTokenIssuerPort) {
        this.userRepository = userRepository;
        this.refreshTokenRepository = refreshTokenRepository;
        this.passwordHasherPort = passwordHasherPort;
        this.accessTokenIssuerPort = accessTokenIssuerPort;
    }

    @Override
    public AuthTokens register(RegisterCommand command) {
        UserHandle handle = UserHandle.of(command.handle());
        User.validateRawPassword(command.rawPassword());

        if (userRepository.existsByHandle(handle)) {
            throw new DuplicateHandleException("User handle already in use: " + handle.getValue());
        }

        String passwordHash = passwordHasherPort.hash(command.rawPassword());
        Instant now = Instant.now();

        User user = User.builder()
                .id(UUID.randomUUID())
                .handle(handle)
                .displayName(command.displayName())
                .email(null)
                .passwordHash(passwordHash)
                .createdAt(now)
                .build();
        User savedUser = userRepository.save(user);

        return issueInitialTokens(savedUser, now);
    }

    @Override
    public AuthTokens authenticate(LoginCommand command) {
        UserHandle handle;
        try {
            handle = UserHandle.of(command.handle());
        } catch (InvalidUserException e) {
            throw new AuthenticationFailedException("Invalid handle or password");
        }

        Optional<User> userOpt = userRepository.findByHandle(handle);
        if (userOpt.isEmpty()
                || !passwordHasherPort.matches(
                        command.rawPassword(), userOpt.get().getPasswordHash())) {
            throw new AuthenticationFailedException("Invalid handle or password");
        }

        User user = userOpt.get();
        Instant now = Instant.now();
        return issueInitialTokens(user, now);
    }

    @Override
    public AuthTokens refresh(String rawRefreshToken) {
        if (rawRefreshToken == null || rawRefreshToken.isBlank()) {
            throw new AuthenticationFailedException("Refresh token is required");
        }

        String tokenHash;
        try {
            tokenHash = RefreshToken.hashRawToken(rawRefreshToken);
        } catch (InvalidUserException e) {
            throw new AuthenticationFailedException("Invalid refresh token");
        }

        RefreshToken existing = refreshTokenRepository
                .findByTokenHash(tokenHash)
                .orElseThrow(() -> new AuthenticationFailedException("Invalid refresh token"));

        Instant now = Instant.now();
        if (existing.isRevoked()) {
            refreshTokenRepository.revokeFamily(existing.getFamilyId(), now);
            throw new TokenCompromisedException("Refresh token reuse detected; token family revoked");
        }

        if (existing.isExpiredAt(now)) {
            throw new AuthenticationFailedException("Refresh token has expired");
        }

        User user = userRepository
                .findById(existing.getUserId())
                .orElseThrow(() -> new AuthenticationFailedException("User not found"));

        UUID newTokenId = UUID.randomUUID();
        String newRawRefreshToken = accessTokenIssuerPort.generateRawRefreshToken();
        Instant refreshExpiresAt = now.plus(REFRESH_TOKEN_TTL);

        RefreshToken newRefreshToken = RefreshToken.builder()
                .id(newTokenId)
                .userId(user.getId())
                .familyId(existing.getFamilyId())
                .tokenHash(RefreshToken.hashRawToken(newRawRefreshToken))
                .expiresAt(refreshExpiresAt)
                .createdAt(now)
                .build();

        refreshTokenRepository.save(newRefreshToken);

        RefreshToken revokedExisting = existing.revoke(now, newTokenId);
        refreshTokenRepository.save(revokedExisting);

        Instant accessExpiresAt = now.plus(ACCESS_TOKEN_TTL);
        String accessToken = accessTokenIssuerPort.issueAccessToken(user, now, accessExpiresAt);

        return new AuthTokens(user, accessToken, ACCESS_TOKEN_TTL.toSeconds(), newRawRefreshToken, refreshExpiresAt);
    }

    @Override
    public void revoke(String rawRefreshToken) {
        if (rawRefreshToken == null || rawRefreshToken.isBlank()) {
            return;
        }

        String tokenHash;
        try {
            tokenHash = RefreshToken.hashRawToken(rawRefreshToken);
        } catch (InvalidUserException e) {
            return;
        }

        Optional<RefreshToken> tokenOpt = refreshTokenRepository.findByTokenHash(tokenHash);
        if (tokenOpt.isPresent()) {
            RefreshToken token = tokenOpt.get();
            if (!token.isRevoked()) {
                refreshTokenRepository.revokeFamily(token.getFamilyId(), Instant.now());
            }
        }
    }

    private AuthTokens issueInitialTokens(User user, Instant now) {
        Instant accessExpiresAt = now.plus(ACCESS_TOKEN_TTL);
        String accessToken = accessTokenIssuerPort.issueAccessToken(user, now, accessExpiresAt);

        String rawRefreshToken = accessTokenIssuerPort.generateRawRefreshToken();
        Instant refreshExpiresAt = now.plus(REFRESH_TOKEN_TTL);
        UUID familyId = UUID.randomUUID();

        RefreshToken refreshToken = RefreshToken.builder()
                .id(UUID.randomUUID())
                .userId(user.getId())
                .familyId(familyId)
                .tokenHash(RefreshToken.hashRawToken(rawRefreshToken))
                .expiresAt(refreshExpiresAt)
                .createdAt(now)
                .build();
        refreshTokenRepository.save(refreshToken);

        return new AuthTokens(user, accessToken, ACCESS_TOKEN_TTL.toSeconds(), rawRefreshToken, refreshExpiresAt);
    }
}
