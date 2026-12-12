package com.parabloom.backend.controller;

import com.parabloom.backend.dto.OrderDtos.LoyaltyDto;
import com.parabloom.backend.dto.OrderDtos.RedeemRequest;
import com.parabloom.backend.security.CurrentUser;
import com.parabloom.backend.service.LoyaltyService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/loyalty")
public class LoyaltyController {

    private final CurrentUser currentUser;
    private final LoyaltyService loyaltyService;

    public LoyaltyController(CurrentUser currentUser, LoyaltyService loyaltyService) {
        this.currentUser = currentUser;
        this.loyaltyService = loyaltyService;
    }

    @GetMapping
    public LoyaltyDto loyalty() {
        return loyaltyService.loyalty(currentUser.get());
    }

    @PostMapping("/redeem")
    public LoyaltyDto redeem(@Valid @RequestBody RedeemRequest request) {
        return loyaltyService.redeem(currentUser.get(), request.points());
    }
}
