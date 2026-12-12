package com.parabloom.backend.service;

import com.parabloom.backend.dto.ProductDtos.ProductDto;
import com.parabloom.backend.dto.ProductDtos.PageDto;
import com.parabloom.backend.dto.ProductDtos.VariantRequest;
import com.parabloom.backend.dto.ProductDtos.ProductRequest;
import com.parabloom.backend.exception.ApiException;
import com.parabloom.backend.model.Brand;
import com.parabloom.backend.model.Category;
import com.parabloom.backend.model.Product;
import com.parabloom.backend.model.ProductImage;
import com.parabloom.backend.model.ProductVariant;
import com.parabloom.backend.repository.BrandRepository;
import com.parabloom.backend.repository.CategoryRepository;
import com.parabloom.backend.repository.ProductImageRepository;
import com.parabloom.backend.repository.ProductRepository;
import com.parabloom.backend.repository.ProductVariantRepository;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ProductAdminService {

    private final ProductRepository productRepository;
    private final ProductImageRepository productImageRepository;
    private final ProductVariantRepository productVariantRepository;
    private final BrandRepository brandRepository;
    private final CategoryRepository categoryRepository;
    private final StockAuditService stockAuditService;

    public ProductAdminService(ProductRepository productRepository, ProductImageRepository productImageRepository,
                               ProductVariantRepository productVariantRepository, BrandRepository brandRepository,
                               CategoryRepository categoryRepository, StockAuditService stockAuditService) {
        this.productRepository = productRepository;
        this.productImageRepository = productImageRepository;
        this.productVariantRepository = productVariantRepository;
        this.brandRepository = brandRepository;
        this.categoryRepository = categoryRepository;
        this.stockAuditService = stockAuditService;
    }

    @Transactional
    public ProductDto create(ProductRequest request) {
        Product product = new Product();
        apply(product, request);
        product.setRating(BigDecimal.ZERO);
        product.setReviewCount(0);
        Product saved = productRepository.save(product);
        replaceVariants(saved.getId(), request);
        return toDto(saved.getId());
    }

    @Transactional
    public ProductDto update(Long id, ProductRequest request) {
        Product product = find(id);
        int previousStock = product.getStock();
        apply(product, request);
        productRepository.save(product);
        stockAuditService.record(id, null, product.getStock() - previousStock, product.getStock(), "PRODUCT_UPDATED");
        replaceVariants(id, request);
        return toDto(id);
    }

    @Transactional
    public void delete(Long id) {
        productImageRepository.deleteByProductId(id);
        productVariantRepository.deleteByProductId(id);
        productRepository.delete(find(id));
    }

    @Transactional
    public ProductDto updateStock(Long id, int stock) {
        Product product = find(id);
        int previousStock = product.getStock();
        product.setStock(stock);
        productRepository.save(product);
        stockAuditService.record(id, null, stock - previousStock, stock, "ADMIN_ADJUSTMENT");
        return toDto(id);
    }

    public boolean exists(Long id) { return productRepository.existsById(id); }

    /** Paginated product list used by the admin catalogue screen. */
    @Transactional(readOnly = true)
    public PageDto<ProductDto> page(int page, int size, String query, String category) {
        int safePage = Math.max(page, 0);
        int safeSize = Math.min(Math.max(size, 1), 100);
        String needle = query == null ? null : query.trim().toLowerCase(Locale.ROOT);
        Specification<Product> spec = (root, criteriaQuery, cb) -> {
            List<jakarta.persistence.criteria.Predicate> predicates = new ArrayList<>();
            if (needle != null && !needle.isBlank()) {
                String like = "%" + needle + "%";
                predicates.add(cb.or(
                        cb.like(cb.lower(root.get("name")), like),
                        cb.like(cb.lower(root.get("brand")), like),
                        cb.like(cb.lower(root.get("category")), like)));
            }
            if (category != null && !category.isBlank()) {
                predicates.add(cb.equal(root.get("category"), category));
            }
            return cb.and(predicates.toArray(new jakarta.persistence.criteria.Predicate[0]));
        };
        Page<Product> result = productRepository.findAll(
                spec, PageRequest.of(safePage, safeSize, Sort.by(Sort.Direction.DESC, "id")));
        List<Long> ids = result.getContent().stream().map(Product::getId).toList();
        Map<Long, List<ProductImage>> imagesByProduct = ids.isEmpty() ? Map.of()
                : productImageRepository.findAllByProductIdIn(ids).stream()
                        .collect(Collectors.groupingBy(ProductImage::getProductId));
        Map<Long, List<ProductVariant>> variantsByProduct = ids.isEmpty() ? Map.of()
                : productVariantRepository.findAllByProductIdIn(ids).stream()
                        .collect(Collectors.groupingBy(ProductVariant::getProductId));
        List<ProductDto> content = result.getContent().stream()
                .map(product -> ProductDto.from(
                        product,
                        imagesByProduct.getOrDefault(product.getId(), List.of()).stream()
                                .sorted((a, b) -> Integer.compare(a.getPosition(), b.getPosition())).toList(),
                        variantsByProduct.getOrDefault(product.getId(), List.of()).stream()
                                .sorted((a, b) -> Long.compare(a.getId(), b.getId())).toList()))
                .toList();
        return new PageDto<>(
                content,
                result.getNumber(),
                result.getSize(),
                result.getTotalElements(),
                result.getTotalPages(),
                result.hasNext(),
                result.isFirst(),
                result.isLast());
    }

    @Transactional
    public ProductDto addImage(Long id, String url, String alt) {
        Product product = find(id);
        List<ProductImage> existing = productImageRepository.findByProductIdOrderByPositionAscIdAsc(id);
        ProductImage image = new ProductImage();
        image.setProductId(id);
        image.setUrl(url);
        image.setAlt(alt == null || alt.isBlank() ? product.getName() : alt.trim());
        image.setPosition(existing.size());
        image.setKind("gallery");
        productImageRepository.save(image);
        if (product.getImageUrl() == null || product.getImageUrl().isBlank()) {
            product.setImageUrl(url);
            productRepository.save(product);
        }
        return toDto(id);
    }

    private ProductDto toDto(Long id) {
        Product product = find(id);
        return ProductDto.from(product,
                productImageRepository.findByProductIdOrderByPositionAscIdAsc(id),
                productVariantRepository.findByProductIdOrderByIdAsc(id));
    }

    private Product find(Long id) {
        return productRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Produit introuvable"));
    }

    private void replaceVariants(Long productId, ProductRequest request) {
        if (request.variants() == null) return;
        productVariantRepository.deleteByProductId(productId);
        productVariantRepository.flush();
        for (VariantRequest vr : request.variants()) {
            if (vr == null || vr.label() == null || vr.label().isBlank()) continue;
            if (vr.sku() == null || vr.sku().isBlank()) {
                throw new ApiException(HttpStatus.BAD_REQUEST, "La référence (SKU) de chaque variante est obligatoire");
            }
            ProductVariant v = new ProductVariant();
            v.setProductId(productId);
            v.setLabel(vr.label().trim());
            v.setPrice(vr.price());
            v.setOldPrice(vr.oldPrice());
            v.setStock(vr.stock());
            v.setSku(vr.sku().trim());
            productVariantRepository.save(v);
        }
    }

    private void apply(Product product, ProductRequest request) {
        if (request.oldPrice() != null && request.oldPrice().compareTo(request.price()) <= 0) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "L'ancien prix doit être supérieur au prix actuel");
        }
        String brand = request.brand().trim();
        String category = request.category().trim();
        product.setName(request.name().trim());
        product.setBrand(brand);
        product.setCategory(category);
        product.setBrandId(brandRepository.findByNameIgnoreCase(brand).map(Brand::getId).orElse(null));
        product.setCategoryId(categoryRepository.findByNameIgnoreCase(category).map(Category::getId).orElse(null));
        product.setPrice(request.price());
        product.setOldPrice(request.oldPrice());
        product.setStock(request.stock());
        product.setDescription(blankToNull(request.description()));
        product.setDescriptionEn(blankToNull(request.descriptionEn()));
        product.setIngredients(blankToNull(request.ingredients()));
        product.setUsageAdvice(blankToNull(request.usageAdvice()));
        product.setPrecautions(blankToNull(request.precautions()));
        product.setImageUrl(blankToNull(request.imageUrl()));
        product.setVatRate(request.vatRate() == null ? new BigDecimal("20.00") : request.vatRate());
        product.setLoyaltyPoints(request.loyaltyPoints() == null ? 0 : request.loyaltyPoints());
        product.setFeatured(Boolean.TRUE.equals(request.featured()));
        product.setNew(Boolean.TRUE.equals(request.isNew()));
        product.setSlug(blankToNull(request.slug()));
        Set<String> needs = new LinkedHashSet<>();
        if (request.needs() != null) for (String need : request.needs()) if (need != null && !need.isBlank()) needs.add(need.trim());
        product.setNeeds(needs);
    }

    private static String blankToNull(String s) { return s == null || s.isBlank() ? null : s.trim(); }
}
