package com.parabloom.backend.repository;
import com.parabloom.backend.model.ProductImage;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
public interface ProductImageRepository extends JpaRepository<ProductImage, Long> {
    List<ProductImage> findByProductIdOrderByPositionAscIdAsc(Long productId);
    List<ProductImage> findAllByProductIdIn(List<Long> productIds);
    void deleteByProductId(Long productId);
}
