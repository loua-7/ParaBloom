package com.parabloom.backend.controller;

import com.parabloom.backend.dto.ProductDtos.ProductDto;
import com.parabloom.backend.dto.UserDtos.WishlistStatus;
import com.parabloom.backend.security.CurrentUser;
import com.parabloom.backend.service.WishlistService;
import java.util.List;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/wishlist")
public class WishlistController {

    private final CurrentUser currentUser;
    private final WishlistService wishlistService;

    public WishlistController(CurrentUser currentUser, WishlistService wishlistService) {
        this.currentUser = currentUser;
        this.wishlistService = wishlistService;
    }

    @GetMapping
    public List<ProductDto> list() {
        return wishlistService.list(currentUser.get());
    }

    @GetMapping("/{productId}")
    public WishlistStatus contains(@PathVariable Long productId) {
        return wishlistService.contains(currentUser.get(), productId);
    }

    @PutMapping("/{productId}")
    public WishlistStatus add(@PathVariable Long productId) {
        return wishlistService.add(currentUser.get(), productId);
    }

    @DeleteMapping("/{productId}")
    public WishlistStatus remove(@PathVariable Long productId) {
        return wishlistService.remove(currentUser.get(), productId);
    }
}
