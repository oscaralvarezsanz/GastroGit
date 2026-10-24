package com.gastrogit.versioning.infrastructure.out.persistence;

import com.gastrogit.versioning.application.port.out.RecipeRepository;
import com.gastrogit.versioning.domain.exception.DuplicateRecipeException;
import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeSlug;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Repository;

@Repository
public class PostgresRecipeRepository implements RecipeRepository {

    private final RecipeSpringDataRepository repository;

    public PostgresRecipeRepository(RecipeSpringDataRepository repository) {
        this.repository = repository;
    }

    @Override
    public Recipe save(Recipe recipe) {
        RecipeJpaEntity entity = toEntity(recipe);
        try {
            RecipeJpaEntity saved = repository.saveAndFlush(entity);
            return toDomain(saved);
        } catch (DataIntegrityViolationException ex) {
            String msg = ex.getMessage();
            if (msg != null
                    && (msg.contains("uq_repositories_owner_slug") || msg.contains("repositories_owner_id_slug_key"))) {
                throw new DuplicateRecipeException(
                        "Recipe with slug '" + recipe.getSlug().getValue() + "' already exists for owner "
                                + recipe.getOwnerId(),
                        ex);
            }
            throw ex;
        }
    }

    @Override
    public Optional<Recipe> findById(UUID id) {
        return repository.findById(id).map(this::toDomain);
    }

    @Override
    public Optional<Recipe> findByOwnerIdAndSlug(UUID ownerId, RecipeSlug slug) {
        return repository.findByOwnerIdAndSlug(ownerId, slug.getValue()).map(this::toDomain);
    }

    @Override
    public boolean existsByOwnerIdAndSlug(UUID ownerId, RecipeSlug slug) {
        return repository.existsByOwnerIdAndSlug(ownerId, slug.getValue());
    }

    @Override
    public List<Recipe> findByOwnerId(UUID ownerId, Instant cursorCreatedAt, UUID cursorId, int limit) {
        PageRequest pageable = PageRequest.of(0, limit);
        List<RecipeJpaEntity> entities = (cursorCreatedAt == null || cursorId == null)
                ? repository.findByOwnerIdFirstPage(ownerId, pageable)
                : repository.findByOwnerIdWithCursor(ownerId, cursorCreatedAt, cursorId, pageable);
        return entities.stream().map(this::toDomain).toList();
    }

    @Override
    public List<Recipe> findPublicByOwnerId(UUID ownerId, Instant cursorCreatedAt, UUID cursorId, int limit) {
        PageRequest pageable = PageRequest.of(0, limit);
        List<RecipeJpaEntity> entities = (cursorCreatedAt == null || cursorId == null)
                ? repository.findPublicByOwnerIdFirstPage(ownerId, pageable)
                : repository.findPublicByOwnerIdWithCursor(ownerId, cursorCreatedAt, cursorId, pageable);
        return entities.stream().map(this::toDomain).toList();
    }

    @Override
    public void deleteById(UUID id) {
        repository.deleteById(id);
    }

    private Recipe toDomain(RecipeJpaEntity entity) {
        return Recipe.builder()
                .id(entity.getId())
                .ownerId(entity.getOwnerId())
                .name(entity.getName())
                .slug(RecipeSlug.of(entity.getSlug()))
                .description(entity.getDescription())
                .visibility(RecipeVisibility.valueOf(entity.getVisibility()))
                .defaultBranchId(entity.getDefaultBranchId())
                .forkedFromRecipeId(entity.getForkedFromRecipeId())
                .createdAt(entity.getCreatedAt())
                .build();
    }

    private RecipeJpaEntity toEntity(Recipe recipe) {
        return new RecipeJpaEntity(
                recipe.getId(),
                recipe.getOwnerId(),
                recipe.getName(),
                recipe.getSlug().getValue(),
                recipe.getDescription(),
                recipe.getVisibility().name(),
                recipe.getDefaultBranchId(),
                recipe.getForkedFromRecipeId(),
                recipe.getCreatedAt());
    }
}
