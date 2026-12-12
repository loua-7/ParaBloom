package com.parabloom.backend.dto;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.parabloom.backend.dto.ProductDtos.ProductDto;
import com.parabloom.backend.model.Product;
import com.parabloom.backend.model.ProductImage;
import com.parabloom.backend.model.ProductVariant;
import java.math.BigDecimal;
import java.util.List;
import org.junit.jupiter.api.Test;

class ProductDtosTest {

    @Test
    void keepsVariantImagesOutOfTheProductGallery() {
        Product product = product();
        ProductVariant fifty = variant(10, "50 ml");
        ProductVariant hundred = variant(11, "100 ml");
        List<ProductImage> images = List.of(
                image(1, "/media/gallery-1.webp", null),
                image(2, "/media/gallery-2.webp", null),
                image(3, "/media/variant-50.webp", 10L),
                image(4, "/media/variant-100.webp", 11L));

        ProductDto dto = ProductDto.from(product, images, List.of(fifty, hundred));

        assertEquals(2, dto.images().size());
        assertEquals("/media/gallery-1.webp", dto.imageUrl());
        assertEquals(1, dto.variants().get(0).images().size());
        assertEquals("/media/variant-50.webp", dto.variants().get(0).images().get(0).url());
        assertEquals(1, dto.variants().get(1).images().size());
        assertEquals("/media/variant-100.webp", dto.variants().get(1).images().get(0).url());
    }

    @Test
    void variantWithoutImageKeepsTheGalleryFallback() {
        Product product = product();
        ProductVariant fifty = variant(10, "50 ml");

        ProductDto dto = ProductDto.from(
                product, List.of(image(1, "/media/gallery-1.webp", null)), List.of(fifty));

        assertEquals("/media/gallery-1.webp", dto.imageUrl());
        assertTrue(dto.variants().get(0).images().isEmpty());
    }

    private static Product product() {
        Product product = new Product();
        product.setId(1L);
        product.setName("Crème hydratante");
        product.setBrand("Auréliane");
        product.setCategory("Visage");
        product.setPrice(new BigDecimal("24.90"));
        product.setStock(10);
        product.setImageUrl("/media/fallback.webp");
        return product;
    }

    private static ProductVariant variant(long id, String label) {
        ProductVariant variant = new ProductVariant();
        variant.setId(id);
        variant.setProductId(1L);
        variant.setLabel(label);
        variant.setPrice(new BigDecimal("24.90"));
        variant.setStock(5);
        variant.setSku("SKU-" + id);
        return variant;
    }

    private static ProductImage image(long id, String url, Long variantId) {
        ProductImage image = new ProductImage();
        image.setId(id);
        image.setProductId(1L);
        image.setVariantId(variantId);
        image.setUrl(url);
        image.setPosition((int) id);
        return image;
    }
}
