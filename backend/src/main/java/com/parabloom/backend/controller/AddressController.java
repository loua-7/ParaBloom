package com.parabloom.backend.controller;

import com.parabloom.backend.dto.UserDtos.AddressDto;
import com.parabloom.backend.dto.UserDtos.AddressRequest;
import com.parabloom.backend.security.CurrentUser;
import com.parabloom.backend.service.AddressService;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/addresses")
public class AddressController {

    private final CurrentUser currentUser;
    private final AddressService addressService;

    public AddressController(CurrentUser currentUser, AddressService addressService) {
        this.currentUser = currentUser;
        this.addressService = addressService;
    }

    @GetMapping
    public List<AddressDto> list() {
        return addressService.list(currentUser.get());
    }

    @GetMapping("/{id}")
    public AddressDto get(@PathVariable Long id) {
        return addressService.get(currentUser.get(), id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public AddressDto create(@Valid @RequestBody AddressRequest request) {
        return addressService.create(currentUser.get(), request);
    }

    @PutMapping("/{id}")
    public AddressDto update(@PathVariable Long id, @Valid @RequestBody AddressRequest request) {
        return addressService.update(currentUser.get(), id, request);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Long id) {
        addressService.delete(currentUser.get(), id);
    }
}
