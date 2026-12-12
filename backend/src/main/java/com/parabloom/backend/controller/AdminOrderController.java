package com.parabloom.backend.controller;

import com.parabloom.backend.dto.OrderDtos.AdminNotesRequest;
import com.parabloom.backend.dto.OrderDtos.OrderDto;
import com.parabloom.backend.dto.OrderDtos.StatusRequest;
import com.parabloom.backend.dto.ProductDtos.PageDto;
import com.parabloom.backend.service.OrderService;
import jakarta.validation.Valid;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.List;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/admin/orders")
public class AdminOrderController {

    private final OrderService orderService;

    public AdminOrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    @GetMapping
    public List<OrderDto> list() {
        return orderService.all();
    }

    @GetMapping("/page")
    public PageDto<OrderDto> page(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String q) {
        return orderService.allPage(page, size, status, q);
    }

    @GetMapping("/{id}")
    public OrderDto get(@PathVariable Long id) {
        return orderService.adminGet(id);
    }

    /** CSV download used by the admin panel. */
    @GetMapping("/export")
    public ResponseEntity<byte[]> export(
            @RequestParam(required = false) String status,
            @RequestParam(required = false) String q) {
        String csv = "\uFEFF" + orderService.exportCsv(status, q);
        String filename = "parabloom-commandes-" + LocalDate.now() + ".csv";
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + filename + "\"")
                .contentType(MediaType.parseMediaType("text/csv; charset=UTF-8"))
                .body(csv.getBytes(StandardCharsets.UTF_8));
    }

    @PatchMapping("/{id}/status")
    public OrderDto updateStatus(@PathVariable Long id, @Valid @RequestBody StatusRequest request) {
        return orderService.updateStatus(id, request.status(), request.note());
    }

    @PatchMapping("/{id}/notes")
    public OrderDto updateNotes(@PathVariable Long id, @Valid @RequestBody AdminNotesRequest request) {
        return orderService.updateAdminNotes(id, request.notes());
    }
}
