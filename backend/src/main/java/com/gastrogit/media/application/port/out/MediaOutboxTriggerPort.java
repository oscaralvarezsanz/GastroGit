package com.gastrogit.media.application.port.out;

public interface MediaOutboxTriggerPort {

    void triggerDrainAfterCommit();
}
