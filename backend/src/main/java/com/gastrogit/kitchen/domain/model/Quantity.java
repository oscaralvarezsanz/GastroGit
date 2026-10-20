package com.gastrogit.kitchen.domain.model;

import com.gastrogit.kitchen.domain.exception.InvalidQuantityException;
import java.math.BigDecimal;

public sealed interface Quantity permits MeasuredQuantity, UnmeasuredQuantity {

    Unit getUnit();

    String toCanonicalString();

    static MeasuredQuantity of(BigDecimal amount, Unit unit) {
        return MeasuredQuantity.builder().amount(amount).unit(unit).build();
    }

    static MeasuredQuantity of(long amount, Unit unit) {
        return of(BigDecimal.valueOf(amount), unit);
    }

    static MeasuredQuantity of(String amount, Unit unit) {
        if (amount == null) {
            throw new InvalidQuantityException("Amount cannot be null");
        }
        try {
            return of(new BigDecimal(amount), unit);
        } catch (NumberFormatException e) {
            throw new InvalidQuantityException("Invalid amount: " + amount, e);
        }
    }

    static UnmeasuredQuantity toTaste() {
        return UnmeasuredQuantity.builder().unit(Unit.TO_TASTE).build();
    }
}
