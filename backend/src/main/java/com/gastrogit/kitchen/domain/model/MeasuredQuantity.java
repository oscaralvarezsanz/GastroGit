package com.gastrogit.kitchen.domain.model;

import com.gastrogit.kitchen.domain.exception.InvalidQuantityException;
import java.math.BigDecimal;
import lombok.Builder;
import lombok.Value;

@Value
@Builder(toBuilder = true)
public class MeasuredQuantity implements Quantity {

    BigDecimal amount;
    Unit unit;

    public MeasuredQuantity(BigDecimal amount, Unit unit) {
        if (unit == null) {
            throw new InvalidQuantityException("Unit must not be null");
        }
        if (!unit.requiresAmount()) {
            throw new InvalidQuantityException("Unit " + unit.getCode() + " does not accept a numeric amount");
        }
        if (amount == null) {
            throw new InvalidQuantityException("Amount must not be null for unit " + unit.getCode());
        }
        if (amount.compareTo(BigDecimal.ZERO) <= 0) {
            throw new InvalidQuantityException("Amount must be strictly positive, got: " + amount);
        }

        BigDecimal normalized = amount.stripTrailingZeros();
        if (normalized.scale() < 0) {
            normalized = normalized.setScale(0);
        }
        if (normalized.scale() > 3) {
            throw new InvalidQuantityException(
                    "Amount cannot have more than 3 decimal places, got: " + amount.toPlainString());
        }

        this.amount = normalized;
        this.unit = unit;
    }

    @Override
    public String toCanonicalString() {
        return amount.toPlainString() + ":" + unit.getCode();
    }
}
