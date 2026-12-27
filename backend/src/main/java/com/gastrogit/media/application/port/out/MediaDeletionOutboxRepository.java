package com.gastrogit.media.application.port.out;

import com.gastrogit.media.domain.model.MediaDeletionOutboxEntry;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

public interface MediaDeletionOutboxRepository {

    void enqueue(MediaDeletionOutboxEntry entry);

    void enqueueAll(List<MediaDeletionOutboxEntry> entries);

    List<MediaDeletionOutboxEntry> findDue(Instant now, int limit);

    void deleteById(UUID id);

    void recordFailure(UUID id, int attempts, Instant nextAttemptAt, String lastError);
}
