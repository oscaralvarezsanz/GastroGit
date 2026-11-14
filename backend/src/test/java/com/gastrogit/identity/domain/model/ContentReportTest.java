package com.gastrogit.identity.domain.model;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.gastrogit.identity.domain.exception.InvalidUserException;
import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.Test;

class ContentReportTest {

    @Test
    void shouldTrimDetailsAndNormalizeBlankToNull() {
        ContentReport report = ContentReport.builder()
                .id(UUID.randomUUID())
                .reporterUserId(UUID.randomUUID())
                .targetRecipeId(UUID.randomUUID())
                .targetOwnerHandle("oscar")
                .targetRecipeSlug("carbonara-clasica")
                .reason(ReportReason.SPAM)
                .details("   ")
                .status(ReportStatus.OPEN)
                .createdAt(Instant.now())
                .build();

        assertThat(report.getDetails()).isNull();
    }

    @Test
    void shouldRequireDetailsWhenReasonIsOther() {
        assertThatThrownBy(() -> ContentReport.builder()
                        .id(UUID.randomUUID())
                        .reporterUserId(UUID.randomUUID())
                        .targetRecipeId(UUID.randomUUID())
                        .targetOwnerHandle("oscar")
                        .targetRecipeSlug("carbonara-clasica")
                        .reason(ReportReason.OTHER)
                        .details("   ")
                        .status(ReportStatus.OPEN)
                        .createdAt(Instant.now())
                        .build())
                .isInstanceOf(InvalidUserException.class)
                .hasMessageContaining("Details are required");
    }

    @Test
    void shouldRejectDetailsExceedingMaxLength() {
        String longDetails = "a".repeat(ContentReport.MAX_DETAILS_LENGTH + 1);

        assertThatThrownBy(() -> ContentReport.builder()
                        .id(UUID.randomUUID())
                        .reporterUserId(UUID.randomUUID())
                        .targetRecipeId(UUID.randomUUID())
                        .targetOwnerHandle("oscar")
                        .targetRecipeSlug("carbonara-clasica")
                        .reason(ReportReason.INAPPROPRIATE)
                        .details(longDetails)
                        .status(ReportStatus.OPEN)
                        .createdAt(Instant.now())
                        .build())
                .isInstanceOf(InvalidUserException.class)
                .hasMessageContaining("500");
    }
}
