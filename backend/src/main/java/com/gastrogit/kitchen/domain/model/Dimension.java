package com.gastrogit.kitchen.domain.model;

public enum Dimension {
    MASS(true),
    VOLUME(true),
    COUNT(true),
    NONE(false);

    private final boolean requiresAmount;

    Dimension(boolean requiresAmount) {
        this.requiresAmount = requiresAmount;
    }

    public boolean requiresAmount() {
        return requiresAmount;
    }
}
