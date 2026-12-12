package com.parabloom.backend.controller;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.parabloom.backend.ApiTestSupport;
import com.parabloom.backend.model.Product;
import com.parabloom.backend.model.Role;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;

class AdminIntegrationTest extends ApiTestSupport {

    private String admin() {
        return tokenFor("admin@example.com", Role.ADMIN);
    }

    private String order(String token, Long productId, int quantity) throws Exception {
        String body = objectMapper.writeValueAsString(Map.of(
                "items", List.of(Map.of(
                        "productId", productId,
                        "size", "50 ml",
                        "quantity", quantity)),
                "pickup", true,
                "paymentMethod", "COD"));
        return mvc.perform(post("/api/orders")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);
    }

    @Test
    void dashboardReportsSalesStatusTopProductsAndLowStock() throws Exception {
        Product product = createProduct("Sérum éclat", "Luméa", "Visage", "25.00", 2);
        createProduct("Crème riche", "Auréliane", "Visage", "18.00", 40);
        String client = register("client@example.com");
        String reference = json(order(client, product.getId(), 1)).get("reference").asText();

        mvc.perform(get("/api/admin/dashboard").header("Authorization", bearer(admin())))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.ordersToday").value(1))
                .andExpect(jsonPath("$.totalOrders").value(1))
                .andExpect(jsonPath("$.ordersByStatus.RECEIVED").value(1))
                .andExpect(jsonPath("$.totalProducts").value(2))
                .andExpect(jsonPath("$.lowStockCount").value(1))
                .andExpect(jsonPath("$.topProducts[0].productId").value(product.getId()))
                .andExpect(jsonPath("$.topProducts[0].quantity").value(1))
                .andExpect(jsonPath("$.lowStock[0].name").value("Sérum éclat"));
        assertThat(reference).startsWith("PB-");
    }

    @Test
    void managesBrandsCategoriesAndPromoCodes() throws Exception {
        String token = admin();

        mvc.perform(post("/api/admin/brands")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"name\":\"Nova Skin\",\"description\":\"Marque test\"}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.name").value("Nova Skin"))
                .andExpect(jsonPath("$.slug").value("nova-skin"));

        mvc.perform(get("/api/admin/brands?q=nova").header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1));

        JsonNode brand = json(mvc.perform(get("/api/admin/brands").header("Authorization", bearer(token)))
                .andReturn().getResponse().getContentAsString(StandardCharsets.UTF_8)).get("content").get(0);
        long brandId = brand.get("id").asLong();

        mvc.perform(put("/api/admin/brands/" + brandId)
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"name\":\"Nova Skin Lab\",\"slug\":\"nova-skin-lab\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value("Nova Skin Lab"));

        mvc.perform(post("/api/admin/categories")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"name\":\"Cheveux\"}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.slug").value("cheveux"));

        mvc.perform(post("/api/admin/promo-codes")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"code\":\"admin10\",\"discountPercent\":10,\"active\":true}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.code").value("ADMIN10"));

        mvc.perform(get("/api/admin/promo-codes").header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1));

        long promoId = json(mvc.perform(get("/api/admin/promo-codes").header("Authorization", bearer(token)))
                .andReturn().getResponse().getContentAsString(StandardCharsets.UTF_8)).get("content").get(0).get("id").asLong();

        mvc.perform(put("/api/admin/promo-codes/" + promoId)
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"code\":\"ADMIN10\",\"discountPercent\":15,\"active\":false}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.discountPercent").value(15))
                .andExpect(jsonPath("$.active").value(false));

        mvc.perform(delete("/api/admin/promo-codes/" + promoId).header("Authorization", bearer(token)))
                .andExpect(status().isNoContent());
        mvc.perform(delete("/api/admin/brands/" + brandId).header("Authorization", bearer(token)))
                .andExpect(status().isNoContent());
    }

    @Test
    void paginatesOrdersAddsNotesAndExportsCsv() throws Exception {
        Product product = createProduct("Gel doux", "Auréliane", "Hygiène", "9.00", 20);
        String client = register("client@example.com");
        String first = json(order(client, product.getId(), 1)).get("reference").asText();
        json(order(client, product.getId(), 2));
        String token = admin();

        mvc.perform(get("/api/admin/orders/page?page=0&size=1").header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(2))
                .andExpect(jsonPath("$.hasNext").value(true))
                .andExpect(jsonPath("$.content.length()").value(1));

        mvc.perform(get("/api/admin/orders/page?q=" + first).header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].reference").value(first));

        Long orderId = json(mvc.perform(get("/api/admin/orders/page?q=" + first)
                        .header("Authorization", bearer(token)))
                .andReturn().getResponse().getContentAsString(StandardCharsets.UTF_8)).get("content").get(0).get("id").asLong();

        mvc.perform(patch("/api/admin/orders/" + orderId + "/notes")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"notes\":\"Client à rappeler avant expédition\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.adminNotes").value("Client à rappeler avant expédition"));

        mvc.perform(get("/api/orders/" + orderId).header("Authorization", bearer(client)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.adminNotes").value(org.hamcrest.Matchers.nullValue()));

        mvc.perform(get("/api/admin/orders/export").header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(header().string("Content-Disposition",
                        org.hamcrest.Matchers.containsString("parabloom-commandes-")))
                .andExpect(result -> assertThat(result.getResponse().getContentType())
                        .contains("text/csv"))
                .andExpect(result -> assertThat(result.getResponse().getContentAsString(StandardCharsets.UTF_8))
                        .contains(first)
                        .contains("Client à rappeler"));
    }

    @Test
    void paginatesAndFiltersAdminProducts() throws Exception {
        createProduct("Sérum A", "Luméa", "Visage", "20.00", 4);
        createProduct("Sérum B", "Luméa", "Visage", "25.00", 7);
        createProduct("Gel C", "Auréliane", "Hygiène", "9.00", 10);
        String token = admin();

        mvc.perform(get("/api/admin/products/page?size=2").header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(3))
                .andExpect(jsonPath("$.totalPages").value(2))
                .andExpect(jsonPath("$.hasNext").value(true));

        mvc.perform(get("/api/admin/products/page?q=gel").header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].name").value("Gel C"));
    }

    @Test
    void regularUserIsForbiddenFromAdminRoutes() throws Exception {
        String client = register("client@example.com");
        mvc.perform(get("/api/admin/dashboard").header("Authorization", bearer(client)))
                .andExpect(status().isForbidden());
        mvc.perform(get("/api/admin/orders").header("Authorization", bearer(client)))
                .andExpect(status().isForbidden());
        mvc.perform(get("/api/admin/brands").header("Authorization", bearer(client)))
                .andExpect(status().isForbidden());
        mvc.perform(post("/api/admin/promo-codes")
                        .header("Authorization", bearer(client))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"code\":\"HACK\",\"discountPercent\":90}"))
                .andExpect(status().isForbidden());
    }

    @Test
    void publicCatalogueCarriesCacheAndSecurityHeaders() throws Exception {
        createProduct("Sérum", "Luméa", "Visage", "20.00", 4);
        mvc.perform(get("/api/products"))
                .andExpect(status().isOk())
                .andExpect(header().string("Cache-Control", org.hamcrest.Matchers.containsString("max-age")))
                .andExpect(header().string("X-Content-Type-Options", "nosniff"))
                .andExpect(header().string("X-Frame-Options", "DENY"))
                .andExpect(header().exists("ETag"));
    }
}
