package com.gastrogit.kitchen.domain.model;

import com.gastrogit.kitchen.domain.exception.InvalidQuantityException;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class UnmeasuredQuantity implements Quantity {

    Unit unit;

    public UnmeasuredQuantity(Unit unit) {
        if (unit == null) {
            throw new InvalidQuantityException("Unit must not be null");
        }
        if (unit.requiresAmount()) {
            throw new InvalidQuantityException("Unit " + unit.getCode() + " requires a numeric amount");
        }
        this.unit = unit;
    }

    @Override
    public String toCanonicalString() {
        return unit.getCode();
    }
}
