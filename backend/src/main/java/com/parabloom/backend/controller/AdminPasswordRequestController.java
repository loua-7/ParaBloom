package com.parabloom.backend.controller;

import com.parabloom.backend.dto.AdminDtos.AdminResetPasswordRequest;
import com.parabloom.backend.dto.AdminDtos.AdminResetPasswordResult;
import com.parabloom.backend.dto.AdminDtos.CountDto;
import com.parabloom.backend.dto.AdminDtos.PasswordRequestDto;
import com.parabloom.backend.dto.ProductDtos.PageDto;
import com.parabloom.backend.service.PasswordRequestService;
import jakarta.validation.Valid;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** Forgot-password requests for the admin panel (ROLE_ADMIN only, see SecurityConfig). */
@RestController
@RequestMapping("/api/admin/password-requests")
public class AdminPasswordRequestController {

    private final PasswordRequestService service;

    public AdminPasswordRequestController(PasswordRequestService service) {
        this.service = service;
    }

    /** status = PENDING (default), DONE, DISMISSED or ALL. */
    @GetMapping
    public PageDto<PasswordRequestDto> list(
            @RequestParam(defaultValue = "PENDING") String status,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return service.list(status, page, size);
    }

    @GetMapping("/pending-count")
    public CountDto pendingCount() {
        return new CountDto(service.pendingCount());
    }

    /** Body is optional: without a newPassword a random temporary password is generated. */
    @PostMapping("/{id}/reset")
    public AdminResetPasswordResult reset(
            @PathVariable Long id,
            @Valid @RequestBody(required = false) AdminResetPasswordRequest request,
            Authentication authentication) {
        return service.reset(id, authentication.getName(), request == null ? null : request.newPassword());
    }

    @PostMapping("/{id}/dismiss")
    public PasswordRequestDto dismiss(@PathVariable Long id, Authentication authentication) {
        return service.dismiss(id, authentication.getName());
    }
}
