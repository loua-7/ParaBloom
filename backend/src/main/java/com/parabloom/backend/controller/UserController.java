package com.parabloom.backend.controller;

import com.parabloom.backend.dto.AuthDtos.AuthResponse;
import com.parabloom.backend.dto.OrderDtos.GdprExport;
import com.parabloom.backend.dto.UserDtos.ChangePasswordRequest;
import com.parabloom.backend.dto.UserDtos.MessageResponse;
import com.parabloom.backend.dto.UserDtos.UpdateProfileRequest;
import com.parabloom.backend.dto.UserDtos.UserDto;
import com.parabloom.backend.security.CurrentUser;
import com.parabloom.backend.service.UserService;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/users/me")
public class UserController {

    private final CurrentUser currentUser;
    private final UserService userService;

    public UserController(CurrentUser currentUser, UserService userService) {
        this.currentUser = currentUser;
        this.userService = userService;
    }

    @GetMapping
    public UserDto me() {
        return UserDto.from(currentUser.get());
    }

    /** Returns a new token because the e-mail is the JWT subject. */
    @PutMapping
    public AuthResponse update(@Valid @RequestBody UpdateProfileRequest request) {
        return userService.updateProfile(currentUser.get(), request);
    }

    @PutMapping("/password")
    public MessageResponse changePassword(@Valid @RequestBody ChangePasswordRequest request) {
        return userService.changePassword(currentUser.get(), request);
    }

    @GetMapping("/export")
    public GdprExport export() {
        return userService.export(currentUser.get());
    }

    @DeleteMapping
    public MessageResponse deleteAccount() {
        return userService.deleteAccount(currentUser.get());
    }
}
