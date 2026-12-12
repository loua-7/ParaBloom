package com.parabloom.backend.controller;

import com.parabloom.backend.dto.ProductDtos.BannerDto;
import com.parabloom.backend.dto.ProductDtos.BrandDto;
import com.parabloom.backend.dto.ProductDtos.CategoryDto;
import com.parabloom.backend.dto.ProductDtos.FacetDto;
import com.parabloom.backend.dto.ProductDtos.PageDto;
import com.parabloom.backend.dto.ProductDtos.ProductDto;
import com.parabloom.backend.dto.ProductDtos.ReviewDto;
import com.parabloom.backend.dto.ProductDtos.SuggestionDto;
import com.parabloom.backend.service.CatalogueService;
import java.math.BigDecimal;
import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api")
public class ProductController {

    private final CatalogueService catalogueService;

    public ProductController(CatalogueService catalogueService) {
        this.catalogueService = catalogueService;
    }

    @GetMapping("/products")
    public List<ProductDto> search(
            @RequestParam(required = false) String q,
            @RequestParam(required = false) List<String> category,
            @RequestParam(required = false) List<String> brand,
            @RequestParam(required = false) List<String> need,
            @RequestParam(required = false) BigDecimal minPrice,
            @RequestParam(required = false) BigDecimal maxPrice,
            @RequestParam(required = false) Boolean inStock,
            @RequestParam(required = false) Boolean onSale,
            @RequestParam(defaultValue = "popular") String sort) {
        return catalogueService.search(q, category, brand, need, minPrice, maxPrice, inStock, onSale, sort);
    }

    /** Paginated search used by the catalogue infinite scroll. */
    @GetMapping("/products/page")
    public PageDto<ProductDto> page(
            @RequestParam(required = false) String q,
            @RequestParam(required = false) List<String> category,
            @RequestParam(required = false) List<String> brand,
            @RequestParam(required = false) List<String> need,
            @RequestParam(required = false) BigDecimal minPrice,
            @RequestParam(required = false) BigDecimal maxPrice,
            @RequestParam(required = false) Boolean inStock,
            @RequestParam(required = false) Boolean onSale,
            @RequestParam(defaultValue = "popular") String sort,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "12") int size) {
        return catalogueService.searchPage(q, category, brand, need, minPrice, maxPrice, inStock, onSale,
                sort, page, size);
    }

    /** Autocomplete suggestions for products, brands and categories. */
    @GetMapping("/suggestions")
    public SuggestionDto suggestions(@RequestParam(required = false) String q,
                                     @RequestParam(defaultValue = "6") int limit) {
        return catalogueService.suggestions(q, limit);
    }

    /** Counts displayed next to the catalogue filters. */
    @GetMapping("/products/facets")
    public FacetDto facets() { return catalogueService.facets(); }

    @GetMapping("/products/{id}")
    public ProductDto get(@PathVariable Long id) { return catalogueService.get(id); }

    /** Backwards-compatible string list used by catalogue filters. */
    @GetMapping("/brands")
    public List<String> brands() { return catalogueService.brands(); }

    @GetMapping("/brands/detailed")
    public List<BrandDto> brandDetails() { return catalogueService.brandDtos(); }

    @GetMapping("/brands/{slug}")
    public BrandDto brand(@PathVariable String slug) { return catalogueService.brandBySlug(slug); }

    @GetMapping("/categories")
    public List<CategoryDto> categories() { return catalogueService.categories(); }

    @GetMapping("/categories/{slug}")
    public CategoryDto category(@PathVariable String slug) { return catalogueService.categoryBySlug(slug); }

    @GetMapping("/banners")
    public List<BannerDto> banners() { return catalogueService.banners(); }

    @GetMapping("/products/{id}/related")
    public List<ProductDto> related(@PathVariable Long id) { return catalogueService.related(id); }

    @GetMapping("/products/{id}/reviews")
    public List<ReviewDto> reviews(@PathVariable Long id,
                                   @RequestParam(defaultValue = "recent") String sort) {
        return catalogueService.reviews(id, sort);
    }
}
