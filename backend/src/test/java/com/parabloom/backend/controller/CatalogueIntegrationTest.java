package com.parabloom.backend.controller;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.parabloom.backend.ApiTestSupport;
import com.parabloom.backend.model.Product;
import java.nio.charset.StandardCharsets;
import org.junit.jupiter.api.Test;

class CatalogueIntegrationTest extends ApiTestSupport {

    @Test
    void filtersByCategorySearchNeedPriceAndStock() throws Exception {
        createProduct("Crème hydratante visage", "Avène", "Visage", "24.90", 10, "Peau sèche");
        createProduct("Sérum anti-âge", "La Roche-Posay", "Visage", "39.90", 0, "Anti-âge");
        createProduct("Gel douche", "Bioderma", "Hygiène", "8.50", 50, "Sans parabène");

        mvc.perform(get("/api/products").param("category", "Visage"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2));

        mvc.perform(get("/api/products").param("q", "roche"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].brand").value("La Roche-Posay"));

        mvc.perform(get("/api/products").param("need", "Anti-âge"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].name").value("Sérum anti-âge"));

        mvc.perform(get("/api/products").param("minPrice", "20").param("maxPrice", "30"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1));

        mvc.perform(get("/api/products").param("inStock", "true").param("category", "Visage"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].inStock").value(true));
    }

    @Test
    void sortsByPriceAndReturnsBrands() throws Exception {
        createProduct("B", "Marque B", "Visage", "30.00", 5);
        createProduct("A", "Marque A", "Visage", "10.00", 5);

        mvc.perform(get("/api/products").param("sort", "priceAsc"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].price").value(10.00))
                .andExpect(jsonPath("$[1].price").value(30.00));

        mvc.perform(get("/api/products").param("sort", "priceDesc"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].price").value(30.00));

        mvc.perform(get("/api/brands"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(2));
    }

    @Test
    void relatedProductsShareTheCategory() throws Exception {
        Product visage = createProduct("Crème", "Avène", "Visage", "24.90", 10);
        createProduct("Sérum", "La Roche-Posay", "Visage", "39.90", 10);
        createProduct("Gel", "Bioderma", "Hygiène", "8.50", 10);

        String response = mvc.perform(get("/api/products/" + visage.getId() + "/related"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);
        assertThat(json(response).get(0).get("category").asText()).isEqualTo("Visage");
    }

    @Test
    void unknownProductReturnsFrench404() throws Exception {
        mvc.perform(get("/api/products/9999"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Produit introuvable"));
    }
}
