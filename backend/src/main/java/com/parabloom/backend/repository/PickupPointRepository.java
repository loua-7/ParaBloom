package com.parabloom.backend.repository;

import com.parabloom.backend.model.PickupPoint;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PickupPointRepository extends JpaRepository<PickupPoint, Long> {

    List<PickupPoint> findByActiveTrueOrderByCityAscNameAsc();
}
