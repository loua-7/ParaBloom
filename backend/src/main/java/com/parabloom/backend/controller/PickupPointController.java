package com.parabloom.backend.controller;

import com.parabloom.backend.dto.OrderDtos.PickupPointDto;
import com.parabloom.backend.repository.PickupPointRepository;
import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/pickup-points")
public class PickupPointController {

    private final PickupPointRepository pickupPointRepository;

    public PickupPointController(PickupPointRepository pickupPointRepository) {
        this.pickupPointRepository = pickupPointRepository;
    }

    @GetMapping
    public List<PickupPointDto> list() {
        return pickupPointRepository.findByActiveTrueOrderByCityAscNameAsc().stream()
                .map(point -> new PickupPointDto(
                        point.getId(),
                        point.getName(),
                        point.getAddress(),
                        point.getCity(),
                        point.getPostcode(),
                        point.getHours()))
                .toList();
    }
}
