package com.parabloom.backend.dto;

import com.parabloom.backend.model.PromoCode;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Map;

/** Payloads used by the admin panel dashboard and catalogue management. */
public final class AdminDtos {

    private AdminDtos() {}

    /** One forgot-password request in the admin "Demandes" tab. */
    public record PasswordRequestDto(
            Long id,
            Long userId,
            String email,
            String userName,
            boolean accountActive,
            Instant requestedAt,
            String status,
            Instant handledAt,
            String handledBy,
            int requestCount) {}

    /** newPassword is optional: when empty, a temporary password is generated. */
    public record AdminResetPasswordRequest(
            @Size(min = 8, max = 72, message = "Le mot de passe doit contenir entre 8 et 72 caractères")
            @Pattern(regexp = "^(?=.*[A-Za-z])(?=.*\\d).+$",
                    message = "Le mot de passe doit contenir au moins une lettre et un chiffre")
            String newPassword) {}

    /** The password is shown to the admin once, to give it to the customer. */
    public record AdminResetPasswordResult(
            String temporaryPassword, boolean generated, PasswordRequestDto request) {}

    public record CountDto(long count) {}

    public record DashboardDto(
            BigDecimal salesToday,
            BigDecimal salesWeek,
            BigDecimal salesMonth,
            long ordersToday,
            long ordersWeek,
            long ordersMonth,
            long totalOrders,
            long totalProducts,
            long lowStockCount,
            Map<String, Long> ordersByStatus,
            List<TopProductDto> topProducts,
            List<LowStockDto> lowStock) {}

    public record TopProductDto(
            Long productId,
            String name,
            String brand,
            long quantity,
            BigDecimal revenue) {}

    public record LowStockDto(
            Long id,
            String name,
            String brand,
            int stock,
            int threshold) {}

    public record BrandRequest(
            @NotBlank(message = "Le nom est obligatoire") @Size(max = 120) String name,
            @Size(max = 140) String slug,
            @Size(max = 500) String logoUrl,
            String description) {}

    public record CategoryRequest(
            @NotBlank(message = "Le nom est obligatoire") @Size(max = 60) String name,
            @Size(max = 80) String slug,
            @Size(max = 500) String imageUrl,
            String description) {}

    public record BannerRequest(
            @NotBlank(message = "Le titre est obligatoire") @Size(max = 180) String title,
            @Size(max = 255) String subtitle,
            @NotBlank(message = "L'image est obligatoire") @Size(max = 500) String imageUrl,
            @Size(max = 30) String linkType,
            @Size(max = 255) String linkValue,
            @Min(value = 0, message = "La position ne peut pas être négative") Integer position,
            Boolean active) {}

    public record PromoCodeRequest(
            @NotBlank(message = "Le code est obligatoire") @Size(max = 40) String code,
            @Min(value = 1, message = "La remise doit être comprise entre 1 et 100")
            @Max(value = 100, message = "La remise doit être comprise entre 1 et 100") int discountPercent,
            Boolean active,
            Long userId,
            @Min(value = 0, message = "Le coût en points ne peut pas être négatif") Integer pointsCost) {}

    public record PromoCodeDto(
            Long id,
            String code,
            int discountPercent,
            boolean active,
            Long userId,
            int pointsCost) {

        public static PromoCodeDto from(PromoCode promo) {
            return new PromoCodeDto(
                    promo.getId(),
                    promo.getCode(),
                    promo.getDiscountPercent(),
                    promo.isActive(),
                    promo.getUserId(),
                    promo.getPointsCost());
        }
    }
}
