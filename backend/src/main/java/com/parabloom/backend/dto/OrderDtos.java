package com.parabloom.backend.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;

public final class OrderDtos {

    private OrderDtos() {}

    public record OrderItemRequest(
            @NotNull(message = "Le produit est obligatoire") Long productId,
            Long variantId,
            @NotBlank(message = "La contenance est obligatoire") @Size(max = 30) String size,
            @Min(value = 1, message = "La quantité doit être au moins 1") @Max(value = 99) int quantity) {}

    public record CreateOrderRequest(
            @NotEmpty(message = "Le panier est vide") @Valid List<OrderItemRequest> items,
            @NotNull(message = "Le mode de réception est obligatoire") Boolean pickup,
            Long addressId,
            @NotBlank(message = "Le mode de paiement est obligatoire") String paymentMethod,
            String promoCode,
            String deliveryOption,
            String orderNotes,
            String pickupPointId,
            String pickupPointName) {}

    public record OrderItemDto(Long productId, Long variantId, String productName, String productSize, int quantity, BigDecimal unitPrice, BigDecimal lineTotal) {}
    public record ShippingDto(String label, String street, String city, String phone) {}

    public record HistoryDto(String status, Instant changedAt) {}

    public record OrderDto(
            Long id, String reference, Instant createdAt, String status, int statusStep,
            boolean pickup, String paymentMethod, String deliveryOption,
            BigDecimal subtotal, BigDecimal discount, BigDecimal delivery, BigDecimal vatAmount, BigDecimal vatRate, BigDecimal total,
            String promoCode, ShippingDto shipping, String customerName, String customerEmail,
            String orderNotes, int loyaltyPointsEarned, List<OrderItemDto> items,
            List<HistoryDto> history, boolean cancellable, String pickupPointName,
            String adminNotes) {}

    public record StatusRequest(
            @NotBlank(message = "Le statut est obligatoire") String status,
            @Size(max = 2000, message = "La note est trop longue") String note) {}

    public record AdminNotesRequest(
            @Size(max = 2000, message = "La note est trop longue") String notes) {}

    public record PickupPointDto(Long id, String name, String address, String city, String postcode, String hours) {}

    public record NotificationDto(Long id, String type, String status, String reference, Long orderId,
                                  Instant createdAt, boolean read) {}

    public record LoyaltyDto(int points, String tier, int nextTierPoints, List<LoyaltyRewardDto> rewards,
                             String promoCode) {}

    public record LoyaltyRewardDto(String code, int percent, int pointsCost) {}

    public record RedeemRequest(@NotNull(message = "Le nombre de points est obligatoire") Integer points) {}

    public record ReorderItem(Long productId, Long variantId, String productName, String productSize, int quantity, BigDecimal unitPrice, int availableStock) {}

    public record GdprExport(String exportedAt, UserDtos.UserDto user, List<OrderDto> orders, List<UserDtos.AddressDto> addresses,
                             List<NotificationDto> notifications) {}
}
