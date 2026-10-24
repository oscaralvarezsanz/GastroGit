package com.gastrogit.versioning.infrastructure.out.persistence;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.gastrogit.versioning.domain.exception.DuplicateRecipeException;
import com.gastrogit.versioning.domain.model.Recipe;
import com.gastrogit.versioning.domain.model.RecipeSlug;
import com.gastrogit.versioning.domain.model.RecipeVisibility;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.PageRequest;

@ExtendWith(MockitoExtension.class)
class PostgresRecipeRepositoryTest {

    @Mock
    private RecipeSpringDataRepository springDataRepository;

    private PostgresRecipeRepository repository;

    private final UUID recipeId = UUID.randomUUID();
    private final UUID ownerId = UUID.randomUUID();
    private final Instant createdAt = Instant.parse("2026-10-24T10:00:00Z");

    @BeforeEach
    void setUp() {
        repository = new PostgresRecipeRepository(springDataRepository);
    }

    @Test
    @DisplayName("save maps domain Recipe to JpaEntity and returns saved domain Recipe")
    void saveMapsAndPersists() {
        Recipe recipe = Recipe.builder()
                .id(recipeId)
                .ownerId(ownerId)
                .name("Carbonara")
                .slug(RecipeSlug.of("carbonara"))
                .description("Authentic Roman Carbonara")
                .visibility(RecipeVisibility.PUBLIC)
                .defaultBranchId(null)
                .forkedFromRecipeId(null)
                .createdAt(createdAt)
                .build();

        RecipeJpaEntity savedEntity = new RecipeJpaEntity(
                recipeId,
                ownerId,
                "Carbonara",
                "carbonara",
                "Authentic Roman Carbonara",
                "PUBLIC",
                null,
                null,
                createdAt);

        when(springDataRepository.saveAndFlush(any(RecipeJpaEntity.class))).thenReturn(savedEntity);

        Recipe saved = repository.save(recipe);

        assertThat(saved.getId()).isEqualTo(recipeId);
        assertThat(saved.getName()).isEqualTo("Carbonara");
        assertThat(saved.getSlug().getValue()).isEqualTo("carbonara");
        assertThat(saved.getVisibility()).isEqualTo(RecipeVisibility.PUBLIC);

        ArgumentCaptor<RecipeJpaEntity> captor = ArgumentCaptor.forClass(RecipeJpaEntity.class);
        verify(springDataRepository).saveAndFlush(captor.capture());
        RecipeJpaEntity captured = captor.getValue();
        assertThat(captured.getId()).isEqualTo(recipeId);
        assertThat(captured.getSlug()).isEqualTo("carbonara");
    }

    @Test
    @DisplayName("save throws DuplicateRecipeException when unique slug constraint is violated")
    void saveTranslatesDuplicateSlugConstraint() {
        Recipe recipe = Recipe.builder()
                .id(recipeId)
                .ownerId(ownerId)
                .name("Carbonara")
                .slug(RecipeSlug.of("carbonara"))
                .visibility(RecipeVisibility.PUBLIC)
                .createdAt(createdAt)
                .build();

        when(springDataRepository.saveAndFlush(any()))
                .thenThrow(new DataIntegrityViolationException(
                        "duplicate key value violates unique constraint uq_repositories_owner_slug"));

        assertThatThrownBy(() -> repository.save(recipe))
                .isInstanceOf(DuplicateRecipeException.class)
                .hasMessageContaining("carbonara");
    }

    @Test
    @DisplayName("save rethrows DataIntegrityViolationException when it is not a slug constraint")
    void saveRethrowsUnrelatedDataIntegrityViolation() {
        Recipe recipe = Recipe.builder()
                .id(recipeId)
                .ownerId(ownerId)
                .name("Carbonara")
                .slug(RecipeSlug.of("carbonara"))
                .visibility(RecipeVisibility.PUBLIC)
                .createdAt(createdAt)
                .build();

        when(springDataRepository.saveAndFlush(any()))
                .thenThrow(new DataIntegrityViolationException("foreign key violation"));

        assertThatThrownBy(() -> repository.save(recipe))
                .isInstanceOf(DataIntegrityViolationException.class)
                .hasMessageContaining("foreign key violation");
    }

    @Test
    @DisplayName("findById returns mapped Recipe when present and empty Optional when missing")
    void findByIdMapsResult() {
        RecipeJpaEntity entity =
                new RecipeJpaEntity(recipeId, ownerId, "Carbonara", "carbonara", null, "PUBLIC", null, null, createdAt);

        when(springDataRepository.findById(recipeId)).thenReturn(Optional.of(entity));
        when(springDataRepository.findById(UUID.fromString("00000000-0000-0000-0000-000000000000")))
                .thenReturn(Optional.empty());

        Optional<Recipe> found = repository.findById(recipeId);
        assertThat(found).isPresent();
        assertThat(found.get().getId()).isEqualTo(recipeId);

        Optional<Recipe> missing = repository.findById(UUID.fromString("00000000-0000-0000-0000-000000000000"));
        assertThat(missing).isEmpty();
    }

    @Test
    @DisplayName("findByOwnerIdAndSlug delegates to SpringData repository")
    void findByOwnerIdAndSlugDelegates() {
        RecipeJpaEntity entity =
                new RecipeJpaEntity(recipeId, ownerId, "Carbonara", "carbonara", null, "PUBLIC", null, null, createdAt);

        when(springDataRepository.findByOwnerIdAndSlug(ownerId, "carbonara")).thenReturn(Optional.of(entity));

        Optional<Recipe> found = repository.findByOwnerIdAndSlug(ownerId, RecipeSlug.of("carbonara"));
        assertThat(found).isPresent();
        assertThat(found.get().getSlug().getValue()).isEqualTo("carbonara");
    }

    @Test
    @DisplayName("existsByOwnerIdAndSlug delegates to SpringData repository")
    void existsByOwnerIdAndSlugDelegates() {
        when(springDataRepository.existsByOwnerIdAndSlug(ownerId, "carbonara")).thenReturn(true);
        when(springDataRepository.existsByOwnerIdAndSlug(ownerId, "missing")).thenReturn(false);

        assertThat(repository.existsByOwnerIdAndSlug(ownerId, RecipeSlug.of("carbonara")))
                .isTrue();
        assertThat(repository.existsByOwnerIdAndSlug(ownerId, RecipeSlug.of("missing")))
                .isFalse();
    }

    @Test
    @DisplayName("findByOwnerId uses first page query when cursor is null, withCursor otherwise")
    void findByOwnerIdUsesAppropriateQuery() {
        RecipeJpaEntity entity =
                new RecipeJpaEntity(recipeId, ownerId, "Carbonara", "carbonara", null, "PUBLIC", null, null, createdAt);

        PageRequest pageable = PageRequest.of(0, 10);
        when(springDataRepository.findByOwnerIdFirstPage(ownerId, pageable)).thenReturn(List.of(entity));
        when(springDataRepository.findByOwnerIdWithCursor(ownerId, createdAt, recipeId, pageable))
                .thenReturn(List.of(entity));

        List<Recipe> firstPage = repository.findByOwnerId(ownerId, null, null, 10);
        assertThat(firstPage).hasSize(1);
        verify(springDataRepository).findByOwnerIdFirstPage(ownerId, pageable);

        List<Recipe> paged = repository.findByOwnerId(ownerId, createdAt, recipeId, 10);
        assertThat(paged).hasSize(1);
        verify(springDataRepository).findByOwnerIdWithCursor(ownerId, createdAt, recipeId, pageable);
    }

    @Test
    @DisplayName("findPublicByOwnerId uses first page query when cursor is null, withCursor otherwise")
    void findPublicByOwnerIdUsesAppropriateQuery() {
        RecipeJpaEntity entity =
                new RecipeJpaEntity(recipeId, ownerId, "Carbonara", "carbonara", null, "PUBLIC", null, null, createdAt);

        PageRequest pageable = PageRequest.of(0, 10);
        when(springDataRepository.findPublicByOwnerIdFirstPage(ownerId, pageable))
                .thenReturn(List.of(entity));
        when(springDataRepository.findPublicByOwnerIdWithCursor(ownerId, createdAt, recipeId, pageable))
                .thenReturn(List.of(entity));

        List<Recipe> firstPage = repository.findPublicByOwnerId(ownerId, null, null, 10);
        assertThat(firstPage).hasSize(1);
        verify(springDataRepository).findPublicByOwnerIdFirstPage(ownerId, pageable);

        List<Recipe> paged = repository.findPublicByOwnerId(ownerId, createdAt, recipeId, 10);
        assertThat(paged).hasSize(1);
        verify(springDataRepository).findPublicByOwnerIdWithCursor(ownerId, createdAt, recipeId, pageable);
    }

    @Test
    @DisplayName("deleteById delegates to SpringData repository")
    void deleteByIdDelegates() {
        repository.deleteById(recipeId);
        verify(springDataRepository).deleteById(recipeId);
    }
}
