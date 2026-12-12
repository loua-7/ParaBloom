package com.parabloom.backend.repository;

import com.parabloom.backend.model.Order;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface OrderRepository extends JpaRepository<Order, Long>, JpaSpecificationExecutor<Order> {

    List<Order> findByUserIdOrderByCreatedAtDesc(Long userId);

    Optional<Order> findByIdAndUserId(Long id, Long userId);

    List<Order> findAllByOrderByCreatedAtDesc();

    @Query("select count(oi) from Order o join o.items oi where o.userId = :userId and oi.productId = :productId")
    long countPurchases(@Param("userId") Long userId, @Param("productId") Long productId);

    /** Product ids the customer buys most, used by "Mes essentiels". */
    @Query("""
            select oi.productId, sum(oi.quantity) as total
            from Order o join o.items oi
            where o.userId = :userId and o.status <> com.parabloom.backend.model.OrderStatus.CANCELLED
            group by oi.productId
            order by total desc
            """)
    List<Object[]> findFrequentProducts(@Param("userId") Long userId);

    @Query("""
            select coalesce(sum(o.total), 0)
            from Order o
            where o.status <> com.parabloom.backend.model.OrderStatus.CANCELLED
              and o.createdAt >= :from
            """)
    BigDecimal sumSalesSince(@Param("from") Instant from);

    @Query("select count(o) from Order o where o.createdAt >= :from")
    long countSince(@Param("from") Instant from);

    @Query("select o.status, count(o) from Order o group by o.status")
    List<Object[]> countGroupedByStatus();

    /** Best sellers across every non-cancelled order. */
    @Query("""
            select oi.productId, sum(oi.quantity), sum(oi.quantity * oi.unitPrice)
            from Order o join o.items oi
            where o.status <> com.parabloom.backend.model.OrderStatus.CANCELLED
            group by oi.productId
            order by sum(oi.quantity) desc
            """)
    List<Object[]> findTopProducts(Pageable pageable);
}
