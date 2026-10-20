package com.gastrogit.kitchen.domain.model;

import com.gastrogit.kitchen.domain.exception.InvalidCookingStepException;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class Temperature {

    int degrees;
    TemperatureUnit unit;

    public Temperature(int degrees, TemperatureUnit unit) {
        if (unit == null) {
            throw new InvalidCookingStepException("Temperature unit must not be null");
        }
        if (degrees < unit.getMinDegrees() || degrees > unit.getMaxDegrees()) {
            throw new InvalidCookingStepException("Temperature degrees " + degrees + " is out of range ["
                    + unit.getMinDegrees() + ", " + unit.getMaxDegrees() + "] for unit " + unit);
        }
        this.degrees = degrees;
        this.unit = unit;
    }

    public static Temperature of(int degrees, TemperatureUnit unit) {
        return new Temperature(degrees, unit);
    }

    public static Temperature celsius(int degrees) {
        return of(degrees, TemperatureUnit.CELSIUS);
    }

    public static Temperature fahrenheit(int degrees) {
        return of(degrees, TemperatureUnit.FAHRENHEIT);
    }

    public String toCanonicalString() {
        return degrees + ":" + unit.getCode();
    }
}
