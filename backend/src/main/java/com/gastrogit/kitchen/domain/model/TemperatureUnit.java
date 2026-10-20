package com.gastrogit.kitchen.domain.model;

import com.gastrogit.kitchen.domain.exception.InvalidCookingStepException;

public enum TemperatureUnit {
    CELSIUS("C", -50, 500),
    FAHRENHEIT("F", -58, 932);

    private final String code;
    private final int minDegrees;
    private final int maxDegrees;

    TemperatureUnit(String code, int minDegrees, int maxDegrees) {
        this.code = code;
        this.minDegrees = minDegrees;
        this.maxDegrees = maxDegrees;
    }

    public String getCode() {
        return code;
    }

    public int getMinDegrees() {
        return minDegrees;
    }

    public int getMaxDegrees() {
        return maxDegrees;
    }

    public static TemperatureUnit fromCode(String code) {
        if (code == null || code.isBlank()) {
            throw new InvalidCookingStepException("Temperature unit code must not be null or blank");
        }
        for (TemperatureUnit unit : values()) {
            if (unit.code.equals(code)) {
                return unit;
            }
        }
        throw new InvalidCookingStepException("Unknown temperature unit code: " + code);
    }
}
