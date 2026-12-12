package com.parabloom.backend.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;

/**
 * Pure pricing rules, unit-tested without Spring. Every monetary value is
 * scaled to 2 decimals with HALF_UP.
 */
public final class OrderPricing {

    private static final int SCALE = 2;

    private OrderPricing() {
    }

    /** One order line, priced by the server from the current catalogue. */
    public record Line(BigDecimal unitPrice, int quantity) {
    }

    public record Totals(BigDecimal subtotal, BigDecimal discount, BigDecimal delivery, BigDecimal total) {
    }

    public static BigDecimal subtotal(List<Line> lines) {
        BigDecimal subtotal = BigDecimal.ZERO;
        for (Line line : lines) {
            subtotal = subtotal.add(line.unitPrice().multiply(BigDecimal.valueOf(line.quantity())));
        }
        return subtotal.setScale(SCALE, RoundingMode.HALF_UP);
    }

    public static BigDecimal discount(BigDecimal subtotal, Integer percent) {
        if (percent == null || percent <= 0) {
            return BigDecimal.ZERO.setScale(SCALE, RoundingMode.HALF_UP);
        }
        return subtotal.multiply(BigDecimal.valueOf(percent))
                .divide(BigDecimal.valueOf(100), SCALE, RoundingMode.HALF_UP);
    }

    /**
     * Delivery is free for Click &amp; Collect, and for home delivery once the
     * discounted subtotal reaches the threshold.
     */
    public static BigDecimal delivery(
            BigDecimal subtotal,
            BigDecimal discount,
            boolean pickup,
            BigDecimal fee,
            BigDecimal freeFrom) {
        if (pickup) {
            return BigDecimal.ZERO.setScale(SCALE, RoundingMode.HALF_UP);
        }
        BigDecimal net = subtotal.subtract(discount);
        if (net.compareTo(freeFrom) >= 0) {
            return BigDecimal.ZERO.setScale(SCALE, RoundingMode.HALF_UP);
        }
        return fee.setScale(SCALE, RoundingMode.HALF_UP);
    }

    public static Totals totals(
            List<Line> lines,
            Integer percent,
            boolean pickup,
            BigDecimal fee,
            BigDecimal freeFrom) {
        BigDecimal subtotal = subtotal(lines);
        BigDecimal discount = discount(subtotal, percent);
        BigDecimal delivery = delivery(subtotal, discount, pickup, fee, freeFrom);
        BigDecimal total = subtotal.subtract(discount).add(delivery).setScale(SCALE, RoundingMode.HALF_UP);
        return new Totals(subtotal, discount, delivery, total);
    }

    /**
     * VAT already included in a tax-inclusive total. The French catalogue quotes
     * prices including VAT, so the amount is extracted, never added on top.
     */
    public static BigDecimal vatAmount(BigDecimal total, BigDecimal rate) {
        if (total == null || rate == null || rate.signum() <= 0) {
            return BigDecimal.ZERO.setScale(SCALE, RoundingMode.HALF_UP);
        }
        BigDecimal divisor = BigDecimal.ONE.add(rate.divide(BigDecimal.valueOf(100), 6, RoundingMode.HALF_UP));
        return total.subtract(total.divide(divisor, SCALE, RoundingMode.HALF_UP))
                .setScale(SCALE, RoundingMode.HALF_UP);
    }
}
