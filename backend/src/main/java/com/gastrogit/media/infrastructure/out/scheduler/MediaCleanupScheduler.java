package com.gastrogit.media.infrastructure.out.scheduler;

import com.gastrogit.media.application.port.in.ManageMediaLifecyclePort;
import com.gastrogit.media.application.port.out.MediaOutboxTriggerPort;
import com.gastrogit.media.infrastructure.config.MediaProperties;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.concurrent.Executor;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.function.Supplier;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

@Component
public class MediaCleanupScheduler implements MediaOutboxTriggerPort {

    public static final int OUTBOX_BATCH_SIZE = 50;
    private static final Duration PENDING_UPLOAD_TTL = Duration.ofHours(1);
    private static final Duration UNREFERENCED_PHOTO_GRACE_PERIOD = Duration.ofHours(24);

    private static final Logger log = LoggerFactory.getLogger(MediaCleanupScheduler.class);

    private final Supplier<ManageMediaLifecyclePort> lifecyclePortSupplier;
    private final Clock clock;
    private final boolean cleanupEnabled;
    private final Executor asyncExecutor;
    private final AtomicBoolean draining = new AtomicBoolean(false);

    @Autowired
    public MediaCleanupScheduler(
            ObjectProvider<ManageMediaLifecyclePort> lifecyclePortProvider, MediaProperties mediaProperties) {
        this(
                lifecyclePortProvider::getObject,
                Clock.systemUTC(),
                Boolean.TRUE.equals(mediaProperties.cleanup().enabled()),
                task -> Thread.ofVirtual().name("media-outbox-drain").start(task));
    }

    public MediaCleanupScheduler(
            ManageMediaLifecyclePort lifecyclePort, Clock clock, boolean cleanupEnabled, Executor asyncExecutor) {
        this(() -> lifecyclePort, clock, cleanupEnabled, asyncExecutor);
    }

    private MediaCleanupScheduler(
            Supplier<ManageMediaLifecyclePort> lifecyclePortSupplier,
            Clock clock,
            boolean cleanupEnabled,
            Executor asyncExecutor) {
        this.lifecyclePortSupplier = lifecyclePortSupplier;
        this.clock = clock;
        this.cleanupEnabled = cleanupEnabled;
        this.asyncExecutor = asyncExecutor;
    }

    @Override
    public void triggerDrainAfterCommit() {
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    dispatchAsyncDrain();
                }
            });
            return;
        }
        dispatchAsyncDrain();
    }

    @EventListener(ApplicationReadyEvent.class)
    public void onApplicationReady() {
        if (cleanupEnabled) {
            dispatchAsyncDrain();
        }
    }

    @Scheduled(fixedDelayString = "${gastrogit.media.cleanup.outbox-delay-ms:30000}")
    public void drainOutbox() {
        try {
            int deleted = lifecyclePortSupplier.get().drainDeletionOutbox(OUTBOX_BATCH_SIZE);
            if (deleted > 0) {
                log.info("Drained {} media deletion outbox entries", deleted);
            }
        } catch (RuntimeException ex) {
            log.warn("Failed to drain media deletion outbox", ex);
        }
    }

    @Scheduled(fixedDelayString = "${gastrogit.media.cleanup.pending-delay-ms:3600000}")
    public void sweepExpiredPending() {
        try {
            Instant cutoff = Instant.now(clock).minus(PENDING_UPLOAD_TTL);
            int swept = lifecyclePortSupplier.get().sweepExpiredPendingUploads(cutoff);
            if (swept > 0) {
                log.info("Swept {} expired pending media uploads", swept);
            }
        } catch (RuntimeException ex) {
            log.warn("Failed to sweep expired pending media uploads", ex);
        }
    }

    @Scheduled(fixedDelayString = "${gastrogit.media.cleanup.gc-delay-ms:21600000}")
    public void sweepUnreferencedPhotos() {
        try {
            Instant confirmedBefore = Instant.now(clock).minus(UNREFERENCED_PHOTO_GRACE_PERIOD);
            int swept = lifecyclePortSupplier.get().sweepUnreferencedRecipePhotos(confirmedBefore);
            if (swept > 0) {
                log.info("Swept {} unreferenced recipe photos", swept);
            }
        } catch (RuntimeException ex) {
            log.warn("Failed to sweep unreferenced recipe photos", ex);
        }
    }

    private void dispatchAsyncDrain() {
        if (!cleanupEnabled || !draining.compareAndSet(false, true)) {
            return;
        }
        try {
            asyncExecutor.execute(() -> {
                try {
                    drainOutbox();
                } finally {
                    draining.set(false);
                }
            });
        } catch (RuntimeException ex) {
            draining.set(false);
            throw ex;
        }
    }
}
