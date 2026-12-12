package com.parabloom.backend.controller;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.parabloom.backend.ApiTestSupport;
import com.parabloom.backend.model.Product;
import com.parabloom.backend.model.Role;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;

class OrderIntegrationTest extends ApiTestSupport {

    private String orderBody(
            Long productId, int quantity, boolean pickup, Long addressId, String payment, String promo) {
        Map<String, Object> body = new java.util.HashMap<>();
        body.put("items", List.of(Map.of(
                "productId", productId,
                "size", "50 ml",
                "quantity", quantity)));
        body.put("pickup", pickup);
        body.put("addressId", addressId);
        body.put("paymentMethod", payment);
        body.put("promoCode", promo);
        // Forged monetary fields: the server must ignore them.
        body.put("subtotal", 0.01);
        body.put("total", 0.01);
        return toJson(body);
    }

    private String toJson(Object value) {
        try {
            return objectMapper.writeValueAsString(value);
        } catch (Exception ex) {
            throw new IllegalStateException(ex);
        }
    }

    @Test
    void createsOrderWithServerTotalsAndDecreasesStock() throws Exception {
        Product product = createProduct("Crème hydratante", "Avène", "Visage", "24.90", 10);
        createPromo("BLOOM10", 10);
        String token = register("client@example.com");
        long addressId = createAddress(token);

        String response = mvc.perform(post("/api/orders")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(orderBody(product.getId(), 2, false, addressId, "CARD", "bloom10")))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.subtotal").value(49.80))
                .andExpect(jsonPath("$.discount").value(4.98))
                .andExpect(jsonPath("$.delivery").value(3.00))
                .andExpect(jsonPath("$.total").value(47.82))
                .andExpect(jsonPath("$.reference").value(org.hamcrest.Matchers.startsWith("PB-")))
                .andExpect(jsonPath("$.status").value("RECEIVED"))
                .andExpect(jsonPath("$.shipping.label").value("Maison"))
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);

        assertThat(json(response).get("total").decimalValue()).isEqualByComparingTo("47.82");
        assertThat(productRepository.findById(product.getId()).orElseThrow().getStock()).isEqualTo(8);
    }

    @Test
    void freeDeliveryAppliesFromFiftyAfterDiscount() throws Exception {
        Product product = createProduct("Coffret", "Avène", "Visage", "60.00", 5);
        createPromo("BLOOM10", 10);
        String token = register("client@example.com");
        long addressId = createAddress(token);

        mvc.perform(post("/api/orders")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(orderBody(product.getId(), 1, false, addressId, "WALLET", "BLOOM10")))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.subtotal").value(60.00))
                .andExpect(jsonPath("$.discount").value(6.00))
                .andExpect(jsonPath("$.delivery").value(0.00))
                .andExpect(jsonPath("$.total").value(54.00));
    }

    @Test
    void pickupIsFreeAndNeedsNoAddress() throws Exception {
        Product product = createProduct("Gel douche", "Bioderma", "Hygiène", "8.50", 10);
        String token = register("client@example.com");

        mvc.perform(post("/api/orders")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(orderBody(product.getId(), 1, true, null, "COD", null)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.delivery").value(0.00))
                .andExpect(jsonPath("$.total").value(8.50))
                .andExpect(jsonPath("$.shipping").doesNotExist());
    }

    @Test
    void insufficientStockReturns409AndKeepsStock() throws Exception {
        Product product = createProduct("Masque", "René Furterer", "Cheveux", "22.50", 1);
        String token = register("client@example.com");
        long addressId = createAddress(token);

        mvc.perform(post("/api/orders")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(orderBody(product.getId(), 2, false, addressId, "CARD", null)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.error").value("Stock insuffisant pour Masque"));

        assertThat(productRepository.findById(product.getId()).orElseThrow().getStock()).isEqualTo(1);
    }

    @Test
    void invalidPromoAndPaymentAreRejected() throws Exception {
        Product product = createProduct("Crème", "Avène", "Visage", "24.90", 10);
        String token = register("client@example.com");
        long addressId = createAddress(token);

        mvc.perform(post("/api/orders")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(orderBody(product.getId(), 1, false, addressId, "BITCOIN", null)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value("Mode de paiement invalide"));

        mvc.perform(post("/api/orders")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(orderBody(product.getId(), 1, false, addressId, "CARD", "NOPE")))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value("Code promo invalide"));
    }

    @Test
    void customerCannotReadAnotherCustomersOrderOrAddress() throws Exception {
        Product product = createProduct("Crème", "Avène", "Visage", "24.90", 10);
        String alice = register("alice@example.com");
        String bob = register("bob@example.com");
        long aliceAddress = createAddress(alice);

        String response = mvc.perform(post("/api/orders")
                        .header("Authorization", bearer(alice))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(orderBody(product.getId(), 1, false, aliceAddress, "CARD", null)))
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);
        long orderId = json(response).get("id").asLong();

        mvc.perform(get("/api/orders/" + orderId).header("Authorization", bearer(bob)))
                .andExpect(status().isNotFound());

        mvc.perform(get("/api/orders").header("Authorization", bearer(bob)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(0));

        mvc.perform(get("/api/addresses/" + aliceAddress).header("Authorization", bearer(bob)))
                .andExpect(status().isNotFound());
    }

    @Test
    void customerGets403OnAdminRoutesAndAdminCanAdvanceStatus() throws Exception {
        Product product = createProduct("Crème", "Avène", "Visage", "24.90", 10);
        String customer = register("client@example.com");
        long addressId = createAddress(customer);

        String response = mvc.perform(post("/api/orders")
                        .header("Authorization", bearer(customer))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(orderBody(product.getId(), 1, false, addressId, "CARD", null)))
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);
        long orderId = json(response).get("id").asLong();

        mvc.perform(get("/api/admin/orders").header("Authorization", bearer(customer)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Accès refusé"));

        String admin = tokenFor("admin@parabloom.test", Role.ADMIN);
        mvc.perform(patch("/api/admin/orders/" + orderId + "/status")
                        .header("Authorization", bearer(admin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("status", "IN_DELIVERY"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("IN_DELIVERY"))
                .andExpect(jsonPath("$.statusStep").value(2));

        JsonNode customerOrder = json(mvc.perform(get("/api/orders/" + orderId)
                        .header("Authorization", bearer(customer)))
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8));
        assertThat(customerOrder.get("status").asText()).isEqualTo("IN_DELIVERY");
    }

    @Test
    void purchaseMakesReviewVerifiedAndUpdatesRating() throws Exception {
        Product product = createProduct("Crème", "Avène", "Visage", "24.90", 10);
        String token = register("client@example.com");
        long addressId = createAddress(token);

        mvc.perform(post("/api/orders")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(orderBody(product.getId(), 1, false, addressId, "CARD", null)))
                .andExpect(status().isCreated());

        mvc.perform(post("/api/products/" + product.getId() + "/reviews")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(
                                Map.of("stars", 5, "content", "Excellente crème, je recommande."))))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.verified").value(true))
                .andExpect(jsonPath("$.authorName").value("Client Test"));

        Product updated = productRepository.findById(product.getId()).orElseThrow();
        assertThat(updated.getReviewCount()).isEqualTo(1);
        assertThat(updated.getRating()).isEqualByComparingTo(new BigDecimal("5.0"));
    }

    @Test
    void reviewWithoutPurchaseIsNotVerified() throws Exception {
        Product product = createProduct("Crème", "Avène", "Visage", "24.90", 10);
        String token = register("client@example.com");

        mvc.perform(post("/api/products/" + product.getId() + "/reviews")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(
                                Map.of("stars", 4, "content", "Bonne texture."))))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.verified").value(false));
    }
}
