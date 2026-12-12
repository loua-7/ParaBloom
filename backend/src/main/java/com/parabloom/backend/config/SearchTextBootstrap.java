package com.parabloom.backend.config;

import com.parabloom.backend.model.Product;
import com.parabloom.backend.repository.ProductRepository;
import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Fills {@code products.search_text} for rows that predate the accent-folding
 * column. New or updated products are handled by the entity lifecycle hooks.
 */
@Component
public class SearchTextBootstrap implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(SearchTextBootstrap.class);

    private final ProductRepository productRepository;

    public SearchTextBootstrap(ProductRepository productRepository) {
        this.productRepository = productRepository;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        List<Product> missing = productRepository.findAll().stream()
                .filter(product -> product.getSearchText() == null)
                .toList();
        if (missing.isEmpty()) {
            return;
        }
        missing.forEach(Product::refreshSearchText);
        productRepository.saveAll(missing);
        log.info("Indexed {} products for accent-insensitive search", missing.size());
    }
}
