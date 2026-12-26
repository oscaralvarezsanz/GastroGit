package com.gastrogit.identity.infrastructure.out.persistence;

import com.gastrogit.identity.application.port.out.ContentReportRepository;
import com.gastrogit.identity.domain.model.ContentReport;
import java.sql.Timestamp;
import java.util.Optional;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

@Repository
public class PostgresContentReportRepository implements ContentReportRepository {

    private final JdbcClient jdbcClient;

    public PostgresContentReportRepository(JdbcClient jdbcClient) {
        this.jdbcClient = jdbcClient;
    }

    @Override
    public Optional<PublicRecipeTarget> findPublicRecipeTarget(String ownerHandle, String recipeSlug) {
        if (ownerHandle == null || ownerHandle.isBlank() || recipeSlug == null || recipeSlug.isBlank()) {
            return Optional.empty();
        }
        String sql = """
                SELECT r.id AS recipe_id, r.owner_id AS owner_id
                FROM repositories r
                JOIN users u ON u.id = r.owner_id
                WHERE u.handle = :ownerHandle
                  AND r.slug = :recipeSlug
                  AND r.visibility = 'PUBLIC'
                """;
        return jdbcClient
                .sql(sql)
                .param("ownerHandle", ownerHandle.trim())
                .param("recipeSlug", recipeSlug.trim())
                .query((rs, rowNum) -> new PublicRecipeTarget(
                        rs.getObject("recipe_id", UUID.class), rs.getObject("owner_id", UUID.class)))
                .optional();
    }

    @Override
    public ContentReport save(ContentReport report) {
        String sql = """
                INSERT INTO content_reports (
                    id, reporter_user_id, target_type, target_repo_id, target_owner_handle,
                    target_recipe_slug, reason, details, status, created_at
                )
                VALUES (
                    :id, :reporterUserId, :targetType, :targetRepoId, :targetOwnerHandle,
                    :targetRecipeSlug, :reason, :details, :status, :createdAt
                )
                """;
        jdbcClient
                .sql(sql)
                .param("id", report.getId())
                .param("reporterUserId", report.getReporterUserId())
                .param("targetType", report.getTargetType().name())
                .param("targetRepoId", report.getTargetRecipeId())
                .param("targetOwnerHandle", report.getTargetOwnerHandle())
                .param("targetRecipeSlug", report.getTargetRecipeSlug())
                .param("reason", report.getReason().name())
                .param("details", report.getDetails())
                .param("status", report.getStatus().name())
                .param("createdAt", Timestamp.from(report.getCreatedAt()))
                .update();
        return report;
    }
}
