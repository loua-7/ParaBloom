package com.parabloom.backend.controller;

import com.parabloom.backend.dto.OrderDtos.OrderDto;
import com.parabloom.backend.dto.OrderDtos.ReorderItem;
import com.parabloom.backend.security.CurrentUser;
import com.parabloom.backend.service.OrderService;
import java.util.List;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/orders")
public class OrderController {

    private final CurrentUser currentUser;
    private final OrderService orderService;

    public OrderController(CurrentUser currentUser, OrderService orderService) {
        this.currentUser = currentUser;
        this.orderService = orderService;
    }

    @PostMapping
    @org.springframework.web.bind.annotation.ResponseStatus(HttpStatus.CREATED)
    public OrderDto create(@jakarta.validation.Valid @org.springframework.web.bind.annotation.RequestBody com.parabloom.backend.dto.OrderDtos.CreateOrderRequest request) {
        return orderService.create(currentUser.get(), request);
    }

    @GetMapping
    public List<OrderDto> list() {
        return orderService.forUser(currentUser.get().getId());
    }

    @GetMapping("/{id}")
    public OrderDto get(@PathVariable Long id) {
        return orderService.getForUser(currentUser.get().getId(), id);
    }

    @PostMapping("/{id}/cancel")
    public OrderDto cancel(@PathVariable Long id) {
        return orderService.cancel(currentUser.get(), id);
    }

    @GetMapping("/{id}/reorder")
    public List<ReorderItem> reorder(@PathVariable Long id) {
        return orderService.reorder(currentUser.get(), id);
    }

    @GetMapping("/{id}/invoice")
    public ResponseEntity<byte[]> invoice(@PathVariable Long id) {
        byte[] pdf = orderService.invoice(currentUser.get(), id);
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"facture-parabloom.pdf\"")
                .contentType(MediaType.APPLICATION_PDF)
                .body(pdf);
    }

    @GetMapping("/essentials")
    public List<ReorderItem> essentials() {
        return orderService.essentials(currentUser.get());
    }
}
