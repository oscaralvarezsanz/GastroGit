package com.gastrogit.media.infrastructure.out.scheduler;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;

import com.gastrogit.media.application.port.in.ManageMediaLifecyclePort;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

class MediaCleanupSchedulerTest {

    private static final Instant NOW = Instant.parse("2026-12-26T14:30:00Z");

    private final ManageMediaLifecyclePort lifecyclePort = mock(ManageMediaLifecyclePort.class);
    private final Clock clock = Clock.fixed(NOW, ZoneOffset.UTC);
    private final MediaCleanupScheduler scheduler =
            new MediaCleanupScheduler(lifecyclePort, clock, true, Runnable::run);

    @Test
    void shouldDelegateOutboxDrainAndPendingAndUnreferencedSweepsToLifecyclePort() {
        scheduler.drainOutbox();
        scheduler.sweepExpiredPending();
        scheduler.sweepUnreferencedPhotos();
        scheduler.triggerDrainAfterCommit();

        verify(lifecyclePort).sweepExpiredPendingUploads(NOW.minus(Duration.ofHours(1)));
        verify(lifecyclePort).sweepUnreferencedRecipePhotos(NOW.minus(Duration.ofHours(24)));
        verify(lifecyclePort, org.mockito.Mockito.times(2)).drainDeletionOutbox(50);
    }

    @Test
    void shouldDeferOutboxDrainUntilAfterCommitWhenTransactionSynchronizationIsActive() {
        TransactionSynchronizationManager.initSynchronization();
        try {
            scheduler.triggerDrainAfterCommit();

            verify(lifecyclePort, never()).drainDeletionOutbox(anyInt());
            List<TransactionSynchronization> synchronizations = TransactionSynchronizationManager.getSynchronizations();
            assertThat(synchronizations).hasSize(1);

            synchronizations.getFirst().afterCommit();

            verify(lifecyclePort).drainDeletionOutbox(50);
        } finally {
            TransactionSynchronizationManager.clearSynchronization();
        }
    }

    @Test
    void shouldNotDrainOutboxWhenTransactionRollsBack() {
        TransactionSynchronizationManager.initSynchronization();
        try {
            scheduler.triggerDrainAfterCommit();

            List<TransactionSynchronization> synchronizations = TransactionSynchronizationManager.getSynchronizations();
            assertThat(synchronizations).hasSize(1);

            synchronizations.getFirst().afterCompletion(TransactionSynchronization.STATUS_ROLLED_BACK);

            verify(lifecyclePort, never()).drainDeletionOutbox(anyInt());
        } finally {
            TransactionSynchronizationManager.clearSynchronization();
        }
    }
}
