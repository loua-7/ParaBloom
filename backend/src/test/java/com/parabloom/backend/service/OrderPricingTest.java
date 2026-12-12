package com.parabloom.backend.service;

import static org.junit.jupiter.api.Assertions.assertEquals;

import com.parabloom.backend.service.OrderPricing.Line;
import com.parabloom.backend.service.OrderPricing.Totals;
import java.math.BigDecimal;
import java.util.List;
import org.junit.jupiter.api.Test;

class OrderPricingTest {

    private static final BigDecimal FEE = new BigDecimal("3.00");
    private static final BigDecimal FREE_FROM = new BigDecimal("50.00");

    @Test
    void computesSubtotalWithTwoDecimals() {
        BigDecimal subtotal = OrderPricing.subtotal(List.of(
                new Line(new BigDecimal("24.90"), 2),
                new Line(new BigDecimal("8.50"), 1)));
        assertEquals(new BigDecimal("58.30"), subtotal);
    }

    @Test
    void appliesPercentageDiscountWithHalfUpRounding() {
        BigDecimal discount = OrderPricing.discount(new BigDecimal("24.90"), 10);
        assertEquals(new BigDecimal("2.49"), discount);

        BigDecimal rounded = OrderPricing.discount(new BigDecimal("0.05"), 10);
        assertEquals(new BigDecimal("0.01"), rounded);
    }

    @Test
    void deliveryIsFreeFromFiftyAfterDiscount() {
        BigDecimal delivery = OrderPricing.delivery(
                new BigDecimal("60.00"), new BigDecimal("5.00"), false, FEE, FREE_FROM);
        assertEquals(new BigDecimal("0.00"), delivery);
    }

    @Test
    void deliveryChargedBelowThreshold() {
        BigDecimal delivery = OrderPricing.delivery(
                new BigDecimal("49.80"), new BigDecimal("4.98"), false, FEE, FREE_FROM);
        assertEquals(new BigDecimal("3.00"), delivery);
    }

    @Test
    void thresholdUsesDiscountedSubtotal() {
        // 52.00 - 5.20 = 46.80 < 50 => fee applies.
        BigDecimal delivery = OrderPricing.delivery(
                new BigDecimal("52.00"), new BigDecimal("5.20"), false, new BigDecimal("3.00"), new BigDecimal("50.00"));
        assertEquals(new BigDecimal("3.00"), delivery);
    }

    @Test
    void pickupIsAlwaysFree() {
        BigDecimal delivery = OrderPricing.delivery(
                new BigDecimal("10.00"), BigDecimal.ZERO, true, FEE, FREE_FROM);
        assertEquals(new BigDecimal("0.00"), delivery);
    }

    @Test
    void totalsCombineSubtotalDiscountAndDelivery() {
        Totals totals = OrderPricing.totals(
                List.of(new Line(new BigDecimal("24.90"), 2)),
                10,
                false,
                FEE,
                FREE_FROM);
        assertEquals(new BigDecimal("49.80"), totals.subtotal());
        assertEquals(new BigDecimal("4.98"), totals.discount());
        assertEquals(new BigDecimal("3.00"), totals.delivery());
        assertEquals(new BigDecimal("47.82"), totals.total());
    }

    @Test
    void totalsFreeDeliveryWhenPickup() {
        Totals totals = OrderPricing.totals(
                List.of(new Line(new BigDecimal("60.00"), 1)),
                null,
                true,
                FEE,
                FREE_FROM);
        assertEquals(new BigDecimal("60.00"), totals.subtotal());
        assertEquals(new BigDecimal("0.00"), totals.discount());
        assertEquals(new BigDecimal("0.00"), totals.delivery());
        assertEquals(new BigDecimal("60.00"), totals.total());
    }

    @Test
    void extractsIncludedVatFromTaxInclusiveTotal() {
        // 60.00 TTC at 20 % contains 10.00 VAT.
        assertEquals(new BigDecimal("10.00"),
                OrderPricing.vatAmount(new BigDecimal("60.00"), new BigDecimal("20.00")));

        // 47.82 TTC at 20 % contains 7.97 VAT.
        assertEquals(new BigDecimal("7.97"),
                OrderPricing.vatAmount(new BigDecimal("47.82"), new BigDecimal("20.00")));
    }

    @Test
    void vatIsZeroWhenRateOrTotalIsMissing() {
        assertEquals(new BigDecimal("0.00"), OrderPricing.vatAmount(BigDecimal.ZERO, new BigDecimal("20.00")));
        assertEquals(new BigDecimal("0.00"), OrderPricing.vatAmount(new BigDecimal("10.00"), BigDecimal.ZERO));
        assertEquals(new BigDecimal("0.00"), OrderPricing.vatAmount(null, new BigDecimal("20.00")));
    }
}
