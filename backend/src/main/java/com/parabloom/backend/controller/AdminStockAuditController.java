package com.parabloom.backend.controller;

import com.parabloom.backend.dto.ProductDtos.PageDto;
import com.parabloom.backend.dto.ProductDtos.StockAuditDto;
import com.parabloom.backend.service.StockAuditService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/admin/stock-audit")
public class AdminStockAuditController {

    private final StockAuditService stockAuditService;

    public AdminStockAuditController(StockAuditService stockAuditService) {
        this.stockAuditService = stockAuditService;
    }

    @GetMapping
    public PageDto<StockAuditDto> latest(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "50") int size) {
        return stockAuditService.latest(page, size);
    }
}
