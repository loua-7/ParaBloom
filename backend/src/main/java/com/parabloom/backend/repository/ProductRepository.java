package com.parabloom.backend.repository;

import com.parabloom.backend.model.Product;
import jakarta.persistence.LockModeType;
import java.util.List;
import java.util.Optional;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface ProductRepository extends JpaRepository<Product, Long>, JpaSpecificationExecutor<Product> {

    /**
     * Row-level lock used when an order is created so two concurrent checkouts
     * cannot sell the same stock twice.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select p from Product p where p.id = :id")
    Optional<Product> findForUpdate(@Param("id") Long id);

    @Query("select distinct p.brand from Product p order by p.brand")
    List<String> findDistinctBrands();

    List<Product> findByCategoryIgnoreCaseAndIdNot(String category, Long id, Pageable pageable);

    long countByBrandId(Long brandId);

    long countByCategoryId(Long categoryId);

    @Modifying(clearAutomatically = true)
    @Query("update Product p set p.brandId = null where p.brandId = :id")
    int clearBrandReference(@Param("id") Long id);

    @Modifying(clearAutomatically = true)
    @Query("update Product p set p.categoryId = null where p.categoryId = :id")
    int clearCategoryReference(@Param("id") Long id);

    @Modifying(clearAutomatically = true)
    @Query("update Product p set p.brandId = :brandId, p.brand = :brand where lower(p.brand) = lower(:brand)")
    int renameBrandReferences(@Param("brand") String brand, @Param("brandId") Long brandId);

    @Modifying(clearAutomatically = true)
    @Query("update Product p set p.categoryId = :categoryId, p.category = :category where lower(p.category) = lower(:category)")
    int renameCategoryReferences(@Param("category") String category, @Param("categoryId") Long categoryId);
}
