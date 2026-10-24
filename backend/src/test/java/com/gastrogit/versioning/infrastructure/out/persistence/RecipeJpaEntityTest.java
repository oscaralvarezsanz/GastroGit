package com.gastrogit.versioning.infrastructure.out.persistence;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class RecipeJpaEntityTest {

    @Test
    @DisplayName("Default and parameterised constructor, getters and setters operate correctly")
    void constructorAndAccessors() {
        UUID id = UUID.randomUUID();
        UUID ownerId = UUID.randomUUID();
        UUID defaultBranchId = UUID.randomUUID();
        UUID forkedFromId = UUID.randomUUID();
        Instant now = Instant.now();

        RecipeJpaEntity entity = new RecipeJpaEntity();
        entity.setId(id);
        entity.setOwnerId(ownerId);
        entity.setName("Spaghetti");
        entity.setSlug("spaghetti");
        entity.setDescription("Pasta dish");
        entity.setVisibility("PUBLIC");
        entity.setDefaultBranchId(defaultBranchId);
        entity.setForkedFromRecipeId(forkedFromId);
        entity.setCreatedAt(now);

        assertThat(entity.getId()).isEqualTo(id);
        assertThat(entity.getOwnerId()).isEqualTo(ownerId);
        assertThat(entity.getName()).isEqualTo("Spaghetti");
        assertThat(entity.getSlug()).isEqualTo("spaghetti");
        assertThat(entity.getDescription()).isEqualTo("Pasta dish");
        assertThat(entity.getVisibility()).isEqualTo("PUBLIC");
        assertThat(entity.getDefaultBranchId()).isEqualTo(defaultBranchId);
        assertThat(entity.getForkedFromRecipeId()).isEqualTo(forkedFromId);
        assertThat(entity.getCreatedAt()).isEqualTo(now);

        RecipeJpaEntity paramEntity = new RecipeJpaEntity(
                id, ownerId, "Spaghetti", "spaghetti", "Pasta dish", "PUBLIC", defaultBranchId, forkedFromId, now);

        assertThat(paramEntity.getId()).isEqualTo(id);
        assertThat(paramEntity.getOwnerId()).isEqualTo(ownerId);
        assertThat(paramEntity.getName()).isEqualTo("Spaghetti");
        assertThat(paramEntity.getSlug()).isEqualTo("spaghetti");
    }
}
