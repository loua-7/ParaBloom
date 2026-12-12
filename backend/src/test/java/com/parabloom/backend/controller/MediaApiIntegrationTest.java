package com.parabloom.backend.controller;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.parabloom.backend.ApiTestSupport;
import com.parabloom.backend.model.Brand;
import com.parabloom.backend.model.Category;
import com.parabloom.backend.model.Role;
import java.awt.Color;
import java.awt.Graphics2D;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import javax.imageio.ImageIO;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MvcResult;

class MediaApiIntegrationTest extends ApiTestSupport {

    private static final Path MEDIA_DIR = Path.of("build/test-media");

    @BeforeEach
    @AfterEach
    void cleanUploadedMedia() throws Exception {
        if (!Files.exists(MEDIA_DIR)) {
            return;
        }
        try (var paths = Files.walk(MEDIA_DIR)) {
            paths.sorted(Comparator.reverseOrder()).forEach(path -> {
                try {
                    Files.deleteIfExists(path);
                } catch (Exception ignored) {
                    // Best effort: only test-owned files live under this directory.
                }
            });
        }
    }

    @Test
    void productApiReturnsImagesVariantsAndCatalogueMetadata() throws Exception {
        String admin = tokenFor("admin-media@parabloom.test", Role.ADMIN);
        long productId = createProductWithVariant(admin);

        Brand brand = new Brand();
        brand.setName("Auréliane");
        brand.setSlug("aureliane");
        brand.setLogoUrl("/media/brands/aureliane.webp");
        brandRepository.save(brand);

        Category category = new Category();
        category.setName("Visage");
        category.setSlug("visage");
        category.setImageUrl("/media/categories/visage.webp");
        categoryRepository.save(category);

        uploadProductImage(admin, productId);

        mvc.perform(get("/api/products/{id}", productId))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.images.length()").value(1))
                .andExpect(jsonPath("$.imageUrl").value(org.hamcrest.Matchers.startsWith("/media/products/product-")))
                .andExpect(jsonPath("$.variants.length()").value(2))
                .andExpect(jsonPath("$.variants[0].label").value("50 ml"))
                .andExpect(jsonPath("$.variants[0].discountPercent").value(20))
                .andExpect(jsonPath("$.variants[1].sku").value("TEST-100"));

        mvc.perform(get("/api/products").param("q", "crème test"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].variants.length()").value(2));

        mvc.perform(get("/api/brands/detailed"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].slug").value("aureliane"));

        mvc.perform(get("/api/categories"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].imageUrl").value("/media/categories/visage.webp"));
    }

    @Test
    void adminCanUploadImagesAndMediaIsPublic() throws Exception {
        String admin = tokenFor("admin-upload@parabloom.test", Role.ADMIN);
        long productId = createProductWithVariant(admin);

        String response = uploadProductImage(admin, productId)
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.images.length()").value(1))
                .andReturn().getResponse().getContentAsString();
        String productUrl = json(response).get("imageUrl").asText();

        mvc.perform(get(productUrl))
                .andExpect(status().isOk())
                .andExpect(content().contentTypeCompatibleWith(MediaType.IMAGE_PNG));

        String fileName = productUrl.substring(productUrl.lastIndexOf('/') + 1);
        assertThat(Files.exists(MEDIA_DIR.resolve("products").resolve(fileName))).isTrue();
        assertThat(Files.exists(MEDIA_DIR.resolve("products").resolve("thumb-" + fileName.replace(".png", ".jpg")))).isTrue();

        MvcResult bannerResult = mvc.perform(multipart("/api/admin/banners")
                        .file(image("banner.png"))
                        .param("title", "Ventes flash")
                        .param("subtitle", "Jusqu'à -20 %")
                        .param("linkType", "search")
                        .param("linkValue", "sale")
                        .param("position", "2")
                        .header("Authorization", bearer(admin)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.title").value("Ventes flash"))
                .andExpect(jsonPath("$.imageUrl").value(org.hamcrest.Matchers.startsWith("/media/banners/banner-")))
                .andReturn();
        String bannerUrl = json(bannerResult.getResponse().getContentAsString()).get("imageUrl").asText();

        mvc.perform(get(bannerUrl)).andExpect(status().isOk());
        mvc.perform(get("/api/banners"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].linkType").value("search"));
    }

    @Test
    void uploadsValidateTypeSizeAndAdminRole() throws Exception {
        String admin = tokenFor("admin-validation@parabloom.test", Role.ADMIN);
        String user = tokenFor("user-validation@parabloom.test", Role.USER);
        long productId = createProductWithVariant(admin);

        MockMultipartFile text = new MockMultipartFile(
                "file", "fake.png", MediaType.TEXT_PLAIN_VALUE, "not an image".getBytes());
        mvc.perform(multipart("/api/admin/products/{id}/images", productId)
                        .file(text)
                        .header("Authorization", bearer(admin)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").exists());

        byte[] oversized = new byte[5 * 1024 * 1024 + 1];
        MockMultipartFile tooLarge = new MockMultipartFile("file", "big.png", MediaType.IMAGE_PNG_VALUE, oversized);
        mvc.perform(multipart("/api/admin/products/{id}/images", productId)
                        .file(tooLarge)
                        .header("Authorization", bearer(admin)))
                .andExpect(status().isBadRequest());

        mvc.perform(multipart("/api/admin/products/{id}/images", productId)
                        .file(image("allowed.png"))
                        .header("Authorization", bearer(user)))
                .andExpect(status().isForbidden());
    }

    private long createProductWithVariant(String adminToken) throws Exception {
        String body = objectMapper.writeValueAsString(Map.of(
                "name", "Crème test",
                "brand", "Auréliane",
                "category", "Visage",
                "price", 19.90,
                "stock", 4,
                "description", "Description de test",
                "imageUrl", "/media/products/test/view-1.webp",
                "variants", List.of(
                        Map.of("label", "50 ml", "price", 19.90, "oldPrice", 24.90, "stock", 4, "sku", "TEST-50"),
                        Map.of("label", "100 ml", "price", 29.90, "stock", 2, "sku", "TEST-100"))));
        String response = mvc.perform(post("/api/admin/products")
                        .header("Authorization", bearer(adminToken))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        return json(response).get("id").asLong();
    }

    private org.springframework.test.web.servlet.ResultActions uploadProductImage(String adminToken, long productId) throws Exception {
        return mvc.perform(multipart("/api/admin/products/{id}/images", productId)
                .file(image("packshot.png"))
                .param("alt", "Packshot de test")
                .header("Authorization", bearer(adminToken)));
    }

    private static MockMultipartFile image(String name) throws Exception {
        BufferedImage buffered = new BufferedImage(120, 80, BufferedImage.TYPE_INT_RGB);
        Graphics2D graphics = buffered.createGraphics();
        graphics.setColor(new Color(0x3B, 0x1C, 0x4A));
        graphics.fillRect(0, 0, buffered.getWidth(), buffered.getHeight());
        graphics.dispose();
        ByteArrayOutputStream output = new ByteArrayOutputStream();
        ImageIO.write(buffered, "png", output);
        return new MockMultipartFile("file", name, MediaType.IMAGE_PNG_VALUE, output.toByteArray());
    }
}
