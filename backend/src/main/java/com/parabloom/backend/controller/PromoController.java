package com.parabloom.backend.controller;

import com.parabloom.backend.dto.ProductDtos.PromoValidationRequest;
import com.parabloom.backend.dto.ProductDtos.PromoValidationResponse;
import com.parabloom.backend.service.PromoService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/promo")
public class PromoController {

    private final PromoService promoService;

    public PromoController(PromoService promoService) {
        this.promoService = promoService;
    }

    @PostMapping("/validate")
    public PromoValidationResponse validate(@Valid @RequestBody PromoValidationRequest request) {
        return promoService.validate(request.code());
    }
}
