package com.gastrogit.versioning.infrastructure.out.persistence;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "repositories")
public class RecipeJpaEntity {

    @Id
    @Column(name = "id", nullable = false)
    private UUID id;

    @Column(name = "owner_id", nullable = false)
    private UUID ownerId;

    @Column(name = "name", nullable = false, length = 120)
    private String name;

    @Column(name = "slug", nullable = false, length = 100)
    private String slug;

    @Column(name = "description", length = 500)
    private String description;

    @Column(name = "visibility", nullable = false, length = 16)
    private String visibility;

    @Column(name = "default_branch_id")
    private UUID defaultBranchId;

    @Column(name = "forked_from_repo_id")
    private UUID forkedFromRecipeId;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public RecipeJpaEntity() {}

    public RecipeJpaEntity(
            UUID id,
            UUID ownerId,
            String name,
            String slug,
            String description,
            String visibility,
            UUID defaultBranchId,
            UUID forkedFromRecipeId,
            Instant createdAt) {
        this.id = id;
        this.ownerId = ownerId;
        this.name = name;
        this.slug = slug;
        this.description = description;
        this.visibility = visibility;
        this.defaultBranchId = defaultBranchId;
        this.forkedFromRecipeId = forkedFromRecipeId;
        this.createdAt = createdAt;
    }

    public UUID getId() {
        return id;
    }

    public void setId(UUID id) {
        this.id = id;
    }

    public UUID getOwnerId() {
        return ownerId;
    }

    public void setOwnerId(UUID ownerId) {
        this.ownerId = ownerId;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getSlug() {
        return slug;
    }

    public void setSlug(String slug) {
        this.slug = slug;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getVisibility() {
        return visibility;
    }

    public void setVisibility(String visibility) {
        this.visibility = visibility;
    }

    public UUID getDefaultBranchId() {
        return defaultBranchId;
    }

    public void setDefaultBranchId(UUID defaultBranchId) {
        this.defaultBranchId = defaultBranchId;
    }

    public UUID getForkedFromRecipeId() {
        return forkedFromRecipeId;
    }

    public void setForkedFromRecipeId(UUID forkedFromRecipeId) {
        this.forkedFromRecipeId = forkedFromRecipeId;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Instant createdAt) {
        this.createdAt = createdAt;
    }
}
