package com.gastrogit.versioning.infrastructure.out.persistence;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface RecipeSpringDataRepository extends JpaRepository<RecipeJpaEntity, UUID> {

    Optional<RecipeJpaEntity> findByOwnerIdAndSlug(UUID ownerId, String slug);

    boolean existsByOwnerIdAndSlug(UUID ownerId, String slug);

    @Query("SELECT r FROM RecipeJpaEntity r WHERE r.ownerId = :ownerId ORDER BY r.createdAt DESC, r.id DESC")
    List<RecipeJpaEntity> findByOwnerIdFirstPage(@Param("ownerId") UUID ownerId, Pageable pageable);

    @Query(
            "SELECT r FROM RecipeJpaEntity r WHERE r.ownerId = :ownerId AND (r.createdAt < :cursorCreatedAt OR (r.createdAt = :cursorCreatedAt AND r.id < :cursorId)) ORDER BY r.createdAt DESC, r.id DESC")
    List<RecipeJpaEntity> findByOwnerIdWithCursor(
            @Param("ownerId") UUID ownerId,
            @Param("cursorCreatedAt") Instant cursorCreatedAt,
            @Param("cursorId") UUID cursorId,
            Pageable pageable);

    @Query(
            "SELECT r FROM RecipeJpaEntity r WHERE r.ownerId = :ownerId AND r.visibility = 'PUBLIC' ORDER BY r.createdAt DESC, r.id DESC")
    List<RecipeJpaEntity> findPublicByOwnerIdFirstPage(@Param("ownerId") UUID ownerId, Pageable pageable);

    @Query(
            "SELECT r FROM RecipeJpaEntity r WHERE r.ownerId = :ownerId AND r.visibility = 'PUBLIC' AND (r.createdAt < :cursorCreatedAt OR (r.createdAt = :cursorCreatedAt AND r.id < :cursorId)) ORDER BY r.createdAt DESC, r.id DESC")
    List<RecipeJpaEntity> findPublicByOwnerIdWithCursor(
            @Param("ownerId") UUID ownerId,
            @Param("cursorCreatedAt") Instant cursorCreatedAt,
            @Param("cursorId") UUID cursorId,
            Pageable pageable);
}
