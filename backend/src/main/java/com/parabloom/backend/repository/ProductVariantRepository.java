package com.parabloom.backend.repository;
import com.parabloom.backend.model.ProductVariant;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
public interface ProductVariantRepository extends JpaRepository<ProductVariant, Long> {
    List<ProductVariant> findByProductIdOrderByIdAsc(Long productId);
    List<ProductVariant> findAllByProductIdIn(List<Long> productIds);
    Optional<ProductVariant> findByIdAndProductId(Long id, Long productId);
    void deleteByProductId(Long productId);
}
