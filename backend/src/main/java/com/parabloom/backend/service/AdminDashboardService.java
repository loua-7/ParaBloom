package com.parabloom.backend.service;

import com.parabloom.backend.dto.AdminDtos.DashboardDto;
import com.parabloom.backend.dto.AdminDtos.LowStockDto;
import com.parabloom.backend.dto.AdminDtos.TopProductDto;
import com.parabloom.backend.model.OrderStatus;
import com.parabloom.backend.model.Product;
import com.parabloom.backend.repository.OrderRepository;
import com.parabloom.backend.repository.ProductRepository;
import java.math.BigDecimal;
import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Aggregates the numbers shown on the admin dashboard. */
@Service
public class AdminDashboardService {

    static final int LOW_STOCK_THRESHOLD = 5;

    private final OrderRepository orderRepository;
    private final ProductRepository productRepository;

    public AdminDashboardService(OrderRepository orderRepository, ProductRepository productRepository) {
        this.orderRepository = orderRepository;
        this.productRepository = productRepository;
    }

    @Transactional(readOnly = true)
    public DashboardDto dashboard() {
        LocalDate today = LocalDate.now(ZoneOffset.UTC);
        Instant startOfDay = today.atStartOfDay().toInstant(ZoneOffset.UTC);
        Instant startOfWeek = today.with(DayOfWeek.MONDAY).atStartOfDay().toInstant(ZoneOffset.UTC);
        Instant startOfMonth = today.withDayOfMonth(1).atStartOfDay().toInstant(ZoneOffset.UTC);

        Map<String, Long> byStatus = new LinkedHashMap<>();
        for (OrderStatus status : OrderStatus.values()) {
            byStatus.put(status.name(), 0L);
        }
        for (Object[] row : orderRepository.countGroupedByStatus()) {
            byStatus.put(((OrderStatus) row[0]).name(), ((Number) row[1]).longValue());
        }

        List<Product> products = productRepository.findAll();
        List<LowStockDto> lowStock = new ArrayList<>();
        for (Product product : products) {
            if (product.getStock() <= LOW_STOCK_THRESHOLD) {
                lowStock.add(new LowStockDto(product.getId(), product.getName(), product.getBrand(),
                        product.getStock(), LOW_STOCK_THRESHOLD));
            }
        }
        lowStock.sort((a, b) -> Integer.compare(a.stock(), b.stock()));

        List<TopProductDto> topProducts = new ArrayList<>();
        for (Object[] row : orderRepository.findTopProducts(PageRequest.of(0, 5))) {
            Long productId = ((Number) row[0]).longValue();
            long quantity = ((Number) row[1]).longValue();
            BigDecimal revenue = (BigDecimal) row[2];
            Product product = productRepository.findById(productId).orElse(null);
            topProducts.add(new TopProductDto(productId,
                    product == null ? "Produit supprimé" : product.getName(),
                    product == null ? "—" : product.getBrand(),
                    quantity, revenue));
        }

        return new DashboardDto(
                orderRepository.sumSalesSince(startOfDay),
                orderRepository.sumSalesSince(startOfWeek),
                orderRepository.sumSalesSince(startOfMonth),
                orderRepository.countSince(startOfDay),
                orderRepository.countSince(startOfWeek),
                orderRepository.countSince(startOfMonth),
                orderRepository.count(),
                productRepository.count(),
                lowStock.size(),
                byStatus,
                topProducts,
                lowStock.stream().limit(12).toList());
    }
}
