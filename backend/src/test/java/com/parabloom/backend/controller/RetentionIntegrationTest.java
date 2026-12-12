package com.parabloom.backend.controller;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.parabloom.backend.ApiTestSupport;
import com.parabloom.backend.model.PasswordResetToken;
import com.parabloom.backend.model.Product;
import com.parabloom.backend.model.PromoCode;
import com.parabloom.backend.model.User;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.HashMap;
import java.util.HexFormat;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockHttpServletResponse;

class RetentionIntegrationTest extends ApiTestSupport {

    private String orderBody(Long productId, int quantity, boolean pickup, Long addressId) {
        Map<String, Object> body = new HashMap<>();
        body.put("items", List.of(Map.of(
                "productId", productId,
                "size", "50 ml",
                "quantity", quantity)));
        body.put("pickup", pickup);
        body.put("addressId", addressId);
        body.put("paymentMethod", "CARD");
        return toJson(body);
    }

    private String toJson(Object value) {
        try {
            return objectMapper.writeValueAsString(value);
        } catch (Exception ex) {
            throw new IllegalStateException(ex);
        }
    }

    private JsonNode createOrder(String token, Long productId, int quantity, boolean pickup, Long addressId)
            throws Exception {
        String response = mvc.perform(post("/api/orders")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(orderBody(productId, quantity, pickup, addressId)))
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);
        return json(response);
    }

    @Test
    void cancellationRestoresStockAndBuildsTimelineAndAuditTrail() throws Exception {
        Product product = createProduct("Sérum apaisant", "Avène", "Visage", "25.00", 10);
        String token = register("cancel@example.com");
        long addressId = createAddress(token);

        JsonNode created = createOrder(token, product.getId(), 3, false, addressId);
        long orderId = created.get("id").asLong();
        assertThat(created.get("cancellable").asBoolean()).isTrue();
        assertThat(created.get("history").size()).isEqualTo(1);
        assertThat(created.get("history").get(0).get("status").asText()).isEqualTo("RECEIVED");
        assertThat(created.get("vatAmount").decimalValue()).isPositive();
        assertThat(productRepository.findById(product.getId()).orElseThrow().getStock()).isEqualTo(7);

        mvc.perform(post("/api/orders/" + orderId + "/cancel").header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("CANCELLED"))
                .andExpect(jsonPath("$.cancellable").value(false))
                .andExpect(jsonPath("$.history.length()").value(2))
                .andExpect(jsonPath("$.history[1].status").value("CANCELLED"));

        assertThat(productRepository.findById(product.getId()).orElseThrow().getStock()).isEqualTo(10);
        assertThat(notificationRepository.findByUserIdOrderByCreatedAtDesc(
                userRepository.findByEmailIgnoreCase("cancel@example.com").orElseThrow().getId())).hasSize(2);
        assertThat(stockAuditLogRepository.findAll())
                .extracting(entry -> entry.getReason() + ":" + entry.getDelta())
                .containsExactlyInAnyOrder("ORDER_CREATED:-3", "ORDER_CANCELLED:3");

        mvc.perform(post("/api/orders/" + orderId + "/cancel").header("Authorization", bearer(token)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.error").value("La commande ne peut plus être annulée"));

        mvc.perform(get("/api/orders/" + orderId + "/invoice").header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(content().contentType(MediaType.APPLICATION_PDF));

        MockHttpServletResponse invoice = mvc.perform(get("/api/orders/" + orderId + "/invoice")
                        .header("Authorization", bearer(token)))
                .andReturn().getResponse();
        assertThat(invoice.getContentAsByteArray()).startsWith("%PDF".getBytes(StandardCharsets.US_ASCII));
    }

    @Test
    void reorderAndEssentialsExposeCurrentStock() throws Exception {
        Product product = createProduct("Baume réparateur", "La Roche-Posay", "Visage", "18.50", 5);
        String token = register("reorder@example.com");
        long addressId = createAddress(token);
        long orderId = createOrder(token, product.getId(), 2, false, addressId).get("id").asLong();

        mvc.perform(get("/api/orders/" + orderId + "/reorder").header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].productId").value(product.getId()))
                .andExpect(jsonPath("$[0].availableStock").value(3));

        mvc.perform(get("/api/orders/essentials").header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].productId").value(product.getId()));
    }

    @Test
    void loyaltyEarnsPointsAndRedeemsAPersonalPromoCode() throws Exception {
        Product product = createProduct("Crème de nuit", "Nuxe", "Visage", "24.90", 5);
        String token = register("loyalty@example.com");
        createOrder(token, product.getId(), 1, true, null);

        User user = userRepository.findByEmailIgnoreCase("loyalty@example.com").orElseThrow();
        assertThat(user.getLoyaltyPoints()).isEqualTo(24);
        assertThat(user.getLoyaltyTier()).isEqualTo("BRONZE");

        user.setLoyaltyPoints(300);
        userRepository.save(user);

        mvc.perform(post("/api/loyalty/redeem")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(toJson(Map.of("points", 200))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.points").value(100))
                .andExpect(jsonPath("$.tier").value("BRONZE"))
                .andExpect(jsonPath("$.rewards.length()").value(3));

        List<PromoCode> promos = promoCodeRepository.findAll().stream()
                .filter(promo -> promo.getUserId() != null).toList();
        assertThat(promos).hasSize(1);
        assertThat(promos.get(0).getCode()).startsWith("FID-");
        assertThat(promos.get(0).getPointsCost()).isEqualTo(200);

        mvc.perform(post("/api/loyalty/redeem")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(toJson(Map.of("points", 500))))
                .andExpect(status().isConflict());
    }

    @Test
    void passwordResetTokenIsSingleUseAndHashed() throws Exception {
        String token = register("reset@example.com");
        User user = userRepository.findByEmailIgnoreCase("reset@example.com").orElseThrow();
        String raw = "reset-token-for-test";
        PasswordResetToken reset = new PasswordResetToken();
        reset.setUserId(user.getId());
        reset.setTokenHash(sha256(raw));
        reset.setExpiresAt(Instant.now().plus(30, ChronoUnit.MINUTES));
        reset.setCreatedAt(Instant.now());
        passwordResetTokenRepository.save(reset);

        assertThat(resetTokenFor(raw).orElseThrow().getTokenHash()).isEqualTo(sha256(raw));
        assertThat(token).isNotBlank();

        mvc.perform(post("/api/auth/reset-password")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(toJson(Map.of("token", raw, "password", "Nouveau123!"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.message").value("Votre mot de passe a été mis à jour"));

        mvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(toJson(Map.of("email", "reset@example.com", "password", "Password123!"))))
                .andExpect(status().isUnauthorized());

        mvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(toJson(Map.of("email", "reset@example.com", "password", "Nouveau123!"))))
                .andExpect(status().isOk());

        mvc.perform(post("/api/auth/reset-password")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(toJson(Map.of("token", raw, "password", "Autre123!"))))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value("Ce lien a expiré, demandez-en un nouveau"));
    }

    @Test
    void gdprExportContainsAccountDataAndDeletionAnonymisesIt() throws Exception {
        Product product = createProduct("Huile douce", "Mustela", "Bébé", "14.00", 5);
        String token = register("gdpr@example.com");
        long addressId = createAddress(token);
        createOrder(token, product.getId(), 1, false, addressId);
        User user = userRepository.findByEmailIgnoreCase("gdpr@example.com").orElseThrow();

        mvc.perform(get("/api/users/me/export").header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.user.email").value("gdpr@example.com"))
                .andExpect(jsonPath("$.orders.length()").value(1))
                .andExpect(jsonPath("$.addresses.length()").value(1))
                .andExpect(jsonPath("$.notifications.length()").value(1))
                .andExpect(jsonPath("$.exportedAt").isNotEmpty());

        mvc.perform(delete("/api/users/me").header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.message").value("Votre compte a été supprimé"));

        assertThat(notificationRepository.findByUserIdOrderByCreatedAtDesc(user.getId())).isEmpty();
        assertThat(passwordResetTokenRepository.findAll()).isEmpty();
        assertThat(userRepository.findById(user.getId()).orElseThrow().isActive()).isFalse();
        mvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(toJson(Map.of("email", "gdpr@example.com", "password", "Password123!"))))
                .andExpect(status().isUnauthorized());
    }

    private java.util.Optional<PasswordResetToken> resetTokenFor(String raw) {
        return passwordResetTokenRepository.findByTokenHash(sha256(raw));
    }

    private static String sha256(String value) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            return HexFormat.of().formatHex(digest.digest(value.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception ex) {
            throw new IllegalStateException(ex);
        }
    }
}
