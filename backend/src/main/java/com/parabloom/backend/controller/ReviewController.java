package com.parabloom.backend.controller;

import com.parabloom.backend.dto.ProductDtos.ReviewDto;
import com.parabloom.backend.dto.ProductDtos.ReviewRequest;
import com.parabloom.backend.security.CurrentUser;
import com.parabloom.backend.service.CatalogueService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/products/{id}/reviews")
public class ReviewController {

    private final CurrentUser currentUser;
    private final CatalogueService catalogueService;

    public ReviewController(CurrentUser currentUser, CatalogueService catalogueService) {
        this.currentUser = currentUser;
        this.catalogueService = catalogueService;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ReviewDto add(@PathVariable Long id, @Valid @RequestBody ReviewRequest request) {
        return catalogueService.addReview(currentUser.get(), id, request);
    }

    /** One authenticated "helpful" vote per tap; the count is persisted. */
    @PostMapping("/{reviewId}/helpful")
    public ReviewDto helpful(@PathVariable Long id, @PathVariable Long reviewId) {
        currentUser.get();
        return catalogueService.markHelpful(id, reviewId);
    }
}
