package com.gastrogit.identity.infrastructure.out.persistence;

import com.gastrogit.identity.application.port.out.RefreshTokenRepository;
import com.gastrogit.identity.domain.model.RefreshToken;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

@Repository
public class PostgresRefreshTokenRepository implements RefreshTokenRepository {

    private static final Logger log = LoggerFactory.getLogger(PostgresRefreshTokenRepository.class);

    private final RefreshTokenSpringDataRepository repository;

    public PostgresRefreshTokenRepository(RefreshTokenSpringDataRepository repository) {
        this.repository = repository;
    }

    @Override
    @Transactional
    public RefreshToken save(RefreshToken token) {
        RefreshTokenJpaEntity entity = toEntity(token);
        try {
            RefreshTokenJpaEntity saved = repository.saveAndFlush(entity);
            return toDomain(saved);
        } catch (Exception ex) {
            log.error(
                    "Failed to save refresh token (tokenId={}, userId={}, familyId={})",
                    token.getId(),
                    token.getUserId(),
                    token.getFamilyId(),
                    ex);
            throw ex;
        }
    }

    @Override
    public Optional<RefreshToken> findByTokenHash(String tokenHash) {
        try {
            return repository.findByTokenHash(tokenHash).map(this::toDomain);
        } catch (Exception ex) {
            log.error("Failed to find refresh token by hash", ex);
            throw ex;
        }
    }

    @Override
    @Transactional
    public void revokeFamily(UUID familyId, Instant revokedAt) {
        try {
            repository.revokeFamily(familyId, revokedAt);
        } catch (Exception ex) {
            log.error("Failed to revoke refresh token family (familyId={})", familyId, ex);
            throw ex;
        }
    }

    @Override
    @Transactional
    public void revokeAllByUserId(UUID userId, Instant revokedAt) {
        try {
            repository.revokeAllByUserId(userId, revokedAt);
        } catch (Exception ex) {
            log.error("Failed to revoke refresh tokens for user (userId={})", userId, ex);
            throw ex;
        }
    }

    @Override
    @Transactional
    public void deleteAllByUserId(UUID userId) {
        try {
            repository.deleteAllByUserId(userId);
        } catch (Exception ex) {
            log.error("Failed to delete refresh tokens for user (userId={})", userId, ex);
            throw ex;
        }
    }

    private RefreshTokenJpaEntity toEntity(RefreshToken token) {
        return new RefreshTokenJpaEntity(
                token.getId(),
                token.getUserId(),
                token.getFamilyId(),
                token.getTokenHash(),
                token.getExpiresAt(),
                token.getCreatedAt(),
                token.getRevokedAt(),
                token.getReplacedByTokenId());
    }

    private RefreshToken toDomain(RefreshTokenJpaEntity entity) {
        return RefreshToken.builder()
                .id(entity.getId())
                .userId(entity.getUserId())
                .familyId(entity.getFamilyId())
                .tokenHash(entity.getTokenHash())
                .expiresAt(entity.getExpiresAt())
                .createdAt(entity.getCreatedAt())
                .revokedAt(entity.getRevokedAt())
                .replacedByTokenId(entity.getReplacedByTokenId())
                .build();
    }
}
