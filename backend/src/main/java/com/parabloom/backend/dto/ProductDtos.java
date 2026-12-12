package com.parabloom.backend.dto;

import com.parabloom.backend.model.Banner;
import com.parabloom.backend.model.Brand;
import com.parabloom.backend.model.Category;
import com.parabloom.backend.model.Product;
import com.parabloom.backend.model.ProductImage;
import com.parabloom.backend.model.ProductVariant;
import com.parabloom.backend.model.Review;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

public final class ProductDtos {

    private ProductDtos() {}

    /** Generic envelope used by the paginated catalogue endpoint. */
    public record PageDto<T>(
            List<T> content,
            int page,
            int size,
            long totalElements,
            int totalPages,
            boolean hasNext,
            boolean first,
            boolean last) {}

    /** Autocomplete payload: products, brands and categories matching a query. */
    public record SuggestionDto(
            List<ProductDto> products,
            List<BrandDto> brands,
            List<CategoryDto> categories) {}

    /** Counts shown next to the filters in the catalogue. */
    public record FacetDto(
            long total,
            long onSale,
            long inStock,
            Map<String, Long> categories,
            Map<String, Long> brands,
            Map<String, Long> needs) {}

    public record BrandDto(Long id, String name, String slug, String logoUrl, String description) {
        public static BrandDto from(Brand b) { return new BrandDto(b.getId(), b.getName(), b.getSlug(), b.getLogoUrl(), b.getDescription()); }
    }

    public record CategoryDto(Long id, String name, String slug, String imageUrl, String description) {
        public static CategoryDto from(Category c) { return new CategoryDto(c.getId(), c.getName(), c.getSlug(), c.getImageUrl(), c.getDescription()); }
    }

    public record BannerDto(Long id, String title, String subtitle, String imageUrl, String linkType, String linkValue, int position, boolean active) {
        public static BannerDto from(Banner b) { return new BannerDto(b.getId(), b.getTitle(), b.getSubtitle(), b.getImageUrl(), b.getLinkType(), b.getLinkValue(), b.getPosition(), b.isActive()); }
    }

    public record ProductImageDto(Long id, String url, String alt, int position, String kind, Long variantId) {
        public static ProductImageDto from(ProductImage i) {
            return new ProductImageDto(i.getId(), i.getUrl(), i.getAlt(), i.getPosition(), i.getKind(), i.getVariantId());
        }
    }

    public record ProductVariantDto(
            Long id, String label, BigDecimal price, BigDecimal oldPrice, Integer discountPercent,
            int stock, boolean inStock, String sku, List<ProductImageDto> images) {
        public static ProductVariantDto from(ProductVariant v) {
            return from(v, List.of());
        }

        public static ProductVariantDto from(ProductVariant v, List<ProductImageDto> images) {
            Integer discount = discount(v.getPrice(), v.getOldPrice());
            return new ProductVariantDto(v.getId(), v.getLabel(), v.getPrice(), v.getOldPrice(), discount,
                    v.getStock(), v.getStock() > 0, v.getSku(), images);
        }
    }

    public record ProductDto(
            Long id, String name, String brand, String category,
            Long brandId, Long categoryId,
            BigDecimal price, BigDecimal oldPrice, Integer discountPercent,
            BigDecimal rating, int reviewCount, int stock, boolean inStock,
            String description, String descriptionEn, String ingredients, String usageAdvice, String precautions,
            String imageUrl, List<ProductImageDto> images, List<ProductVariantDto> variants,
            List<String> needs, BigDecimal vatRate, int loyaltyPoints, boolean featured, boolean isNew, String slug) {

        public static ProductDto from(Product product, List<ProductImage> images, List<ProductVariant> variants) {
            Integer discount = discount(product.getPrice(), product.getOldPrice());
            List<ProductImage> safeImages = images == null ? List.of() : images;
            List<ProductImageDto> allDtos = safeImages.stream().map(ProductImageDto::from).toList();
            // Images bound to a variant are rendered with that variant; the
            // product gallery only keeps the unbound packshots.
            List<ProductImageDto> imageDtos = allDtos.stream()
                    .filter(image -> image.variantId() == null)
                    .toList();
            Map<Long, List<ProductImageDto>> imagesByVariant = allDtos.stream()
                    .filter(image -> image.variantId() != null)
                    .collect(Collectors.groupingBy(ProductImageDto::variantId));
            List<ProductVariantDto> variantDtos = variants == null ? List.of() : variants.stream()
                    .map(variant -> ProductVariantDto.from(
                            variant, imagesByVariant.getOrDefault(variant.getId(), List.of())))
                    .toList();
            String primary = !imageDtos.isEmpty()
                    ? imageDtos.get(0).url()
                    : (!allDtos.isEmpty() ? allDtos.get(0).url() : product.getImageUrl());
            return new ProductDto(
                    product.getId(), product.getName(), product.getBrand(), product.getCategory(),
                    product.getBrandId(), product.getCategoryId(),
                    product.getPrice(), product.getOldPrice(), discount,
                    product.getRating(), product.getReviewCount(), product.getStock(), product.getStock() > 0,
                    product.getDescription(), product.getDescriptionEn(), product.getIngredients(), product.getUsageAdvice(), product.getPrecautions(),
                    primary, imageDtos, variantDtos,
                    List.copyOf(product.getNeeds()), product.getVatRate(), product.getLoyaltyPoints(), product.isFeatured(), product.isNew(), product.getSlug());
        }

        public static ProductDto from(Product product) { return from(product, List.of(), List.of()); }
    }

    private static Integer discount(BigDecimal price, BigDecimal oldPrice) {
        if (oldPrice == null || oldPrice.compareTo(BigDecimal.ZERO) <= 0 || oldPrice.compareTo(price) <= 0) return null;
        return oldPrice.subtract(price).multiply(BigDecimal.valueOf(100)).divide(oldPrice, 0, RoundingMode.HALF_UP).intValue();
    }

    public record ReviewDto(
            Long id,
            Long productId,
            String authorName,
            int stars,
            String content,
            boolean verified,
            Instant createdAt,
            int helpfulCount) {
        public static ReviewDto from(Review review) {
            return new ReviewDto(
                    review.getId(),
                    review.getProductId(),
                    review.getAuthorName(),
                    review.getStars(),
                    review.getContent(),
                    review.isVerified(),
                    review.getCreatedAt(),
                    review.getHelpfulCount());
        }
    }

    public record ReviewRequest(
            @Min(value = 1, message = "La note doit être comprise entre 1 et 5")
            @Max(value = 5, message = "La note doit être comprise entre 1 et 5") int stars,
            @NotBlank(message = "Le commentaire est obligatoire") @Size(max = 2000, message = "Le commentaire est trop long") String content) {}

    public record VariantRequest(@NotBlank String label, @NotNull BigDecimal price, BigDecimal oldPrice, @Min(0) int stock, @NotBlank String sku) {}

    public record ProductRequest(
            @NotBlank(message = "Le nom est obligatoire") @Size(max = 180) String name,
            @NotBlank(message = "La marque est obligatoire") @Size(max = 120) String brand,
            @NotBlank(message = "La catégorie est obligatoire") @Size(max = 60) String category,
            @NotNull(message = "Le prix est obligatoire") @Min(0) BigDecimal price,
            @Min(0) BigDecimal oldPrice,
            @Min(0) int stock,
            String description, String descriptionEn, String ingredients, String usageAdvice, String precautions,
            String imageUrl, List<String> needs, BigDecimal vatRate, Integer loyaltyPoints, Boolean featured, Boolean isNew, String slug,
            @Valid List<VariantRequest> variants) {}

    public record StockRequest(@Min(value = 0, message = "Le stock ne peut pas être négatif") int stock) {}

    public record PromoValidationRequest(@NotBlank(message = "Le code promo est obligatoire") @Size(max = 40) String code) {}
    public record PromoValidationResponse(boolean valid, String code, Integer discountPercent, String message) {}

    public record StockAuditDto(Long id, Long productId, Long variantId, int delta, int stockAfter,
                                String reason, Instant createdAt) {}
}
