package com.parabloom.backend.controller;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.parabloom.backend.ApiTestSupport;
import com.parabloom.backend.model.Brand;
import com.parabloom.backend.model.Category;
import com.parabloom.backend.model.Product;
import java.math.BigDecimal;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;

class SearchIntegrationTest extends ApiTestSupport {

    @Test
    void paginatesSearchResultsWithMetadata() throws Exception {
        for (int i = 1; i <= 15; i++) {
            createProduct("Produit " + i, "Marque " + (i % 3), "Visage", "10.00", 5);
        }

        mvc.perform(get("/api/products/page").param("size", "5").param("page", "0"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content.length()").value(5))
                .andExpect(jsonPath("$.totalElements").value(15))
                .andExpect(jsonPath("$.totalPages").value(3))
                .andExpect(jsonPath("$.hasNext").value(true))
                .andExpect(jsonPath("$.first").value(true));

        mvc.perform(get("/api/products/page").param("size", "5").param("page", "2"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content.length()").value(5))
                .andExpect(jsonPath("$.hasNext").value(false))
                .andExpect(jsonPath("$.last").value(true));
    }

    @Test
    void exposesFacetsAndFiltersOnSaleItems() throws Exception {
        Product full = createProduct("Crème", "Marque A", "Visage", "20.00", 5);
        Product sale = createProduct("Sérum", "Marque B", "Corps", "15.00", 0);
        sale.setOldPrice(new BigDecimal("25.00"));
        productRepository.save(sale);

        mvc.perform(get("/api/products/facets"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.total").value(2))
                .andExpect(jsonPath("$.onSale").value(1))
                .andExpect(jsonPath("$.inStock").value(1))
                .andExpect(jsonPath("$.categories.Visage").value(1));

        mvc.perform(get("/api/products/page").param("onSale", "true"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].name").value("Sérum"));

        mvc.perform(get("/api/products/page").param("inStock", "true"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].name").value(full.getName()));
    }

    @Test
    void suggestsProductsBrandsAndCategories() throws Exception {
        createProduct("Sérum éclat", "Luméa Skin", "Visage", "24.90", 8);
        Brand brand = new Brand();
        brand.setName("Luméa Skin");
        brand.setSlug("lumea-skin");
        brandRepository.save(brand);
        Category category = new Category();
        category.setName("Visage");
        category.setSlug("visage");
        categoryRepository.save(category);

        mvc.perform(get("/api/suggestions").param("q", "lum"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.brands.length()").value(1))
                .andExpect(jsonPath("$.brands[0].name").value("Luméa Skin"))
                .andExpect(jsonPath("$.products.length()").value(1))
                .andExpect(jsonPath("$.products[0].category").value("Visage"));

        mvc.perform(get("/api/suggestions").param("q", "visa"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.categories.length()").value(1))
                .andExpect(jsonPath("$.categories[0].slug").value("visage"));

        mvc.perform(get("/api/suggestions").param("q", ""))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.products.length()").value(0))
                .andExpect(jsonPath("$.brands.length()").value(0));
    }

    @Test
    void searchIgnoresAccentsAndCase() throws Exception {
        createProduct("Sérum éclat", "Luméa Skin", "Visage", "24.90", 8);
        createProduct("Crème hydratante", "Auréliane", "Corps", "18.50", 5);

        mvc.perform(get("/api/products").param("q", "serum"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].name").value("Sérum éclat"));

        mvc.perform(get("/api/products").param("q", "SÉRUM ÉCLAT"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1));

        mvc.perform(get("/api/products").param("q", "creme hydratante"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].name").value("Crème hydratante"));

        mvc.perform(get("/api/products/page").param("q", "lumea"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].brand").value("Luméa Skin"));
    }

    @Test
    void suggestionsIgnoreAccentsAndCase() throws Exception {
        createProduct("Sérum éclat", "Luméa Skin", "Visage", "24.90", 8);
        Brand brand = new Brand();
        brand.setName("Luméa Skin");
        brand.setSlug("lumea-skin");
        brandRepository.save(brand);
        Category category = new Category();
        category.setName("Visage");
        category.setSlug("visage");
        categoryRepository.save(category);

        mvc.perform(get("/api/suggestions").param("q", "LUMÉA"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.brands.length()").value(1))
                .andExpect(jsonPath("$.brands[0].name").value("Luméa Skin"));

        mvc.perform(get("/api/suggestions").param("q", "serum"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.products.length()").value(1))
                .andExpect(jsonPath("$.products[0].name").value("Sérum éclat"));
    }

    @Test
    void returnsBrandAndCategoryDetailBySlug() throws Exception {
        Brand brand = new Brand();
        brand.setName("Auréliane");
        brand.setSlug("aureliane");
        brandRepository.save(brand);
        Category category = new Category();
        category.setName("Corps");
        category.setSlug("corps");
        categoryRepository.save(category);

        mvc.perform(get("/api/brands/aureliane"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value("Auréliane"));
        mvc.perform(get("/api/categories/corps"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value("Corps"));
        mvc.perform(get("/api/brands/inconnue"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Marque introuvable"));
    }

    @Test
    void sortsReviewsAndPersistsHelpfulVotes() throws Exception {
        Product product = createProduct("Sérum", "Luméa", "Visage", "19.90", 4);
        String token = register("avis@parabloom.test");

        mvc.perform(post("/api/products/" + product.getId() + "/reviews")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("stars", 4, "content", "Très bon produit"))))
                .andExpect(status().isCreated());
        String response = mvc.perform(post("/api/products/" + product.getId() + "/reviews")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("stars", 2, "content", "Moyen"))))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();

        long latestId = json(response).get("id").asLong();

        mvc.perform(get("/api/products/" + product.getId() + "/reviews").param("sort", "rating"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].stars").value(4));

        mvc.perform(post("/api/products/" + product.getId() + "/reviews/" + latestId + "/helpful")
                        .header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.helpfulCount").value(1));

        mvc.perform(get("/api/products/" + product.getId() + "/reviews").param("sort", "helpful"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].helpfulCount").value(1))
                .andExpect(jsonPath("$[0].content").value("Moyen"));
    }

    @Test
    void helpfulVoteRequiresAuthentication() throws Exception {
        Product product = createProduct("Crème", "Marque", "Visage", "10.00", 3);
        mvc.perform(post("/api/products/" + product.getId() + "/reviews/1/helpful"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void suggestionAndBrandEndpointsStayPublic() throws Exception {
        mvc.perform(get("/api/suggestions").param("q", "x")).andExpect(status().isOk());
        mvc.perform(get("/api/brands/detailed")).andExpect(status().isOk());
        mvc.perform(get("/api/categories")).andExpect(status().isOk());
    }
}
