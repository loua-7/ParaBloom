package com.parabloom.backend.controller;

import com.parabloom.backend.dto.AdminDtos.BannerRequest;
import com.parabloom.backend.dto.AdminDtos.BrandRequest;
import com.parabloom.backend.dto.AdminDtos.CategoryRequest;
import com.parabloom.backend.dto.AdminDtos.PromoCodeDto;
import com.parabloom.backend.dto.AdminDtos.PromoCodeRequest;
import com.parabloom.backend.dto.ProductDtos.BannerDto;
import com.parabloom.backend.dto.ProductDtos.BrandDto;
import com.parabloom.backend.dto.ProductDtos.CategoryDto;
import com.parabloom.backend.dto.ProductDtos.PageDto;
import com.parabloom.backend.service.AdminCatalogueService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/admin")
public class AdminCatalogueController {

    private final AdminCatalogueService catalogueService;

    public AdminCatalogueController(AdminCatalogueService catalogueService) {
        this.catalogueService = catalogueService;
    }

    /* ---------- Brands ---------- */

    @GetMapping("/brands")
    public PageDto<BrandDto> brands(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String q) {
        return catalogueService.brands(page, size, q);
    }

    @PostMapping("/brands")
    @ResponseStatus(HttpStatus.CREATED)
    public BrandDto createBrand(@Valid @RequestBody BrandRequest request) {
        return catalogueService.createBrand(request);
    }

    @PutMapping("/brands/{id}")
    public BrandDto updateBrand(@PathVariable Long id, @Valid @RequestBody BrandRequest request) {
        return catalogueService.updateBrand(id, request);
    }

    @DeleteMapping("/brands/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteBrand(@PathVariable Long id) {
        catalogueService.deleteBrand(id);
    }

    /* ---------- Categories ---------- */

    @GetMapping("/categories")
    public PageDto<CategoryDto> categories(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String q) {
        return catalogueService.categories(page, size, q);
    }

    @PostMapping("/categories")
    @ResponseStatus(HttpStatus.CREATED)
    public CategoryDto createCategory(@Valid @RequestBody CategoryRequest request) {
        return catalogueService.createCategory(request);
    }

    @PutMapping("/categories/{id}")
    public CategoryDto updateCategory(@PathVariable Long id, @Valid @RequestBody CategoryRequest request) {
        return catalogueService.updateCategory(id, request);
    }

    @DeleteMapping("/categories/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteCategory(@PathVariable Long id) {
        catalogueService.deleteCategory(id);
    }

    /* ---------- Banners ---------- */

    @GetMapping("/banners")
    public PageDto<BannerDto> banners(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return catalogueService.banners(page, size);
    }

    @PostMapping(value = "/banners", consumes = MediaType.APPLICATION_JSON_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public BannerDto createBanner(@Valid @RequestBody BannerRequest request) {
        return catalogueService.createBanner(request);
    }

    @PutMapping("/banners/{id}")
    public BannerDto updateBanner(@PathVariable Long id, @Valid @RequestBody BannerRequest request) {
        return catalogueService.updateBanner(id, request);
    }

    @PatchMapping("/banners/{id}/active")
    public BannerDto setBannerActive(@PathVariable Long id, @RequestParam boolean active) {
        return catalogueService.setBannerActive(id, active);
    }

    @DeleteMapping("/banners/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteBanner(@PathVariable Long id) {
        catalogueService.deleteBanner(id);
    }

    /* ---------- Promo codes ---------- */

    @GetMapping("/promo-codes")
    public PageDto<PromoCodeDto> promoCodes(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(required = false) String q) {
        return catalogueService.promoCodes(page, size, q);
    }

    @PostMapping("/promo-codes")
    @ResponseStatus(HttpStatus.CREATED)
    public PromoCodeDto createPromoCode(@Valid @RequestBody PromoCodeRequest request) {
        return catalogueService.createPromoCode(request);
    }

    @PutMapping("/promo-codes/{id}")
    public PromoCodeDto updatePromoCode(@PathVariable Long id, @Valid @RequestBody PromoCodeRequest request) {
        return catalogueService.updatePromoCode(id, request);
    }

    @DeleteMapping("/promo-codes/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deletePromoCode(@PathVariable Long id) {
        catalogueService.deletePromoCode(id);
    }
}
