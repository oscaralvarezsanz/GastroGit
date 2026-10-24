package com.gastrogit.identity.infrastructure.out.persistence;

import com.gastrogit.identity.application.port.out.RefreshTokenRepository;
import com.gastrogit.identity.domain.model.RefreshToken;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

@Repository
public class PostgresRefreshTokenRepository implements RefreshTokenRepository {

    private final RefreshTokenSpringDataRepository repository;

    public PostgresRefreshTokenRepository(RefreshTokenSpringDataRepository repository) {
        this.repository = repository;
    }

    @Override
    @Transactional
    public RefreshToken save(RefreshToken token) {
        RefreshTokenJpaEntity entity = toEntity(token);
        RefreshTokenJpaEntity saved = repository.saveAndFlush(entity);
        return toDomain(saved);
    }

    @Override
    public Optional<RefreshToken> findByTokenHash(String tokenHash) {
        return repository.findByTokenHash(tokenHash).map(this::toDomain);
    }

    @Override
    @Transactional
    public void revokeFamily(UUID familyId, Instant revokedAt) {
        repository.revokeFamily(familyId, revokedAt);
    }

    @Override
    @Transactional
    public void revokeAllByUserId(UUID userId, Instant revokedAt) {
        repository.revokeAllByUserId(userId, revokedAt);
    }

    @Override
    @Transactional
    public void deleteAllByUserId(UUID userId) {
        repository.deleteAllByUserId(userId);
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
