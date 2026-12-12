package com.parabloom.backend.repository;

import com.parabloom.backend.model.Review;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface ReviewRepository extends JpaRepository<Review, Long> {

    List<Review> findByProductIdOrderByCreatedAtDesc(Long productId);

    long countByProductId(Long productId);

    @Query("select coalesce(avg(r.stars), 0) from Review r where r.productId = :productId")
    Double averageStars(@Param("productId") Long productId);
}
