package com.parabloom.backend.repository;
import com.parabloom.backend.model.Banner;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
public interface BannerRepository extends JpaRepository<Banner, Long> {
    List<Banner> findByActiveTrueOrderByPositionAscIdAsc();
}
