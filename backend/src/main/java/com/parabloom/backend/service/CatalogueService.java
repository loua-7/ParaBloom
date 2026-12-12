package com.parabloom.backend.service;

import com.parabloom.backend.dto.ProductDtos.BannerDto;
import com.parabloom.backend.dto.ProductDtos.BrandDto;
import com.parabloom.backend.dto.ProductDtos.CategoryDto;
import com.parabloom.backend.dto.ProductDtos.FacetDto;
import com.parabloom.backend.dto.ProductDtos.PageDto;
import com.parabloom.backend.dto.ProductDtos.ProductDto;
import com.parabloom.backend.dto.ProductDtos.ReviewDto;
import com.parabloom.backend.dto.ProductDtos.ReviewRequest;
import com.parabloom.backend.dto.ProductDtos.SuggestionDto;
import com.parabloom.backend.exception.ApiException;
import com.parabloom.backend.model.Banner;
import com.parabloom.backend.model.Brand;
import com.parabloom.backend.model.Category;
import com.parabloom.backend.model.Product;
import com.parabloom.backend.model.ProductImage;
import com.parabloom.backend.model.ProductVariant;
import com.parabloom.backend.model.Review;
import com.parabloom.backend.model.User;
import com.parabloom.backend.repository.BannerRepository;
import com.parabloom.backend.repository.BrandRepository;
import com.parabloom.backend.util.SearchText;
import com.parabloom.backend.repository.CategoryRepository;
import com.parabloom.backend.repository.OrderRepository;
import com.parabloom.backend.repository.ProductImageRepository;
import com.parabloom.backend.repository.ProductRepository;
import com.parabloom.backend.repository.ProductVariantRepository;
import com.parabloom.backend.repository.ReviewRepository;
import jakarta.persistence.criteria.Predicate;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.stream.Collectors;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class CatalogueService {

    private final ProductRepository productRepository;
    private final ReviewRepository reviewRepository;
    private final OrderRepository orderRepository;
    private final ProductImageRepository productImageRepository;
    private final ProductVariantRepository productVariantRepository;
    private final BrandRepository brandRepository;
    private final CategoryRepository categoryRepository;
    private final BannerRepository bannerRepository;

    public CatalogueService(
            ProductRepository productRepository,
            ReviewRepository reviewRepository,
            OrderRepository orderRepository,
            ProductImageRepository productImageRepository,
            ProductVariantRepository productVariantRepository,
            BrandRepository brandRepository,
            CategoryRepository categoryRepository,
            BannerRepository bannerRepository) {
        this.productRepository = productRepository;
        this.reviewRepository = reviewRepository;
        this.orderRepository = orderRepository;
        this.productImageRepository = productImageRepository;
        this.productVariantRepository = productVariantRepository;
        this.brandRepository = brandRepository;
        this.categoryRepository = categoryRepository;
        this.bannerRepository = bannerRepository;
    }

    @Transactional(readOnly = true)
    public List<ProductDto> search(String q, List<String> category, List<String> brands, List<String> needs,
                                   BigDecimal minPrice, BigDecimal maxPrice, Boolean inStock, String sort) {
        return search(q, category, brands, needs, minPrice, maxPrice, inStock, null, sort);
    }

    @Transactional(readOnly = true)
    public List<ProductDto> search(String q, List<String> category, List<String> brands, List<String> needs,
                                   BigDecimal minPrice, BigDecimal maxPrice, Boolean inStock,
                                   Boolean onSale, String sort) {
        List<Product> products = productRepository.findAll(
                filterSpec(q, category, brands, needs, minPrice, maxPrice, inStock, onSale), sortOf(sort));
        return toDtos(products);
    }

    /** Server-side pagination used by the infinite scroll catalogue. */
    @Transactional(readOnly = true)
    public PageDto<ProductDto> searchPage(String q, List<String> category, List<String> brands, List<String> needs,
                                          BigDecimal minPrice, BigDecimal maxPrice, Boolean inStock,
                                          Boolean onSale, String sort, int page, int size) {
        int safePage = Math.max(page, 0);
        int safeSize = Math.min(Math.max(size, 1), 48);
        Page<Product> result = productRepository.findAll(
                filterSpec(q, category, brands, needs, minPrice, maxPrice, inStock, onSale),
                PageRequest.of(safePage, safeSize, sortOf(sort)));
        return new PageDto<>(
                toDtos(result.getContent()),
                result.getNumber(),
                result.getSize(),
                result.getTotalElements(),
                result.getTotalPages(),
                result.hasNext(),
                result.isFirst(),
                result.isLast());
    }

    private Specification<Product> filterSpec(String q, List<String> category, List<String> brands,
                                              List<String> needs, BigDecimal minPrice, BigDecimal maxPrice,
                                              Boolean inStock, Boolean onSale) {
        return (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            if (q != null && !q.isBlank()) {
                // searchText is already folded (lowercase, no accents) by the
                // Product lifecycle hooks, so the query is accent-insensitive.
                String like = "%" + SearchText.fold(q) + "%";
                predicates.add(cb.like(root.get("searchText"), like));
            }
            if (category != null && !category.isEmpty()) predicates.add(root.get("category").in(category));
            if (brands != null && !brands.isEmpty()) predicates.add(root.get("brand").in(brands));
            if (needs != null && !needs.isEmpty()) { predicates.add(root.join("needs").in(needs)); query.distinct(true); }
            if (minPrice != null) predicates.add(cb.greaterThanOrEqualTo(root.<BigDecimal>get("price"), minPrice));
            if (maxPrice != null) predicates.add(cb.lessThanOrEqualTo(root.<BigDecimal>get("price"), maxPrice));
            if (Boolean.TRUE.equals(inStock)) predicates.add(cb.greaterThan(root.<Integer>get("stock"), 0));
            if (Boolean.TRUE.equals(onSale)) {
                predicates.add(cb.and(
                        cb.isNotNull(root.get("oldPrice")),
                        cb.greaterThan(root.<BigDecimal>get("oldPrice"), root.<BigDecimal>get("price"))));
            }
            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }

    /** Autocomplete payload for the search bar. */
    @Transactional(readOnly = true)
    public SuggestionDto suggestions(String q, int requestedLimit) {
        int limit = Math.min(Math.max(requestedLimit, 1), 12);
        if (q == null || q.isBlank()) {
            return new SuggestionDto(List.of(), List.of(), List.of());
        }
        String needle = SearchText.fold(q);
        List<Product> allProducts = productRepository.findAll();
        List<Product> products = productRepository.findAll(
                filterSpec(q, null, null, null, null, null, null, null),
                PageRequest.of(0, limit, sortOf("popular"))).getContent();

        Set<String> brandNames = new LinkedHashSet<>();
        brandRepository.findAll(Sort.by("name")).forEach(brand -> {
            if (SearchText.fold(brand.getName()).contains(needle)) brandNames.add(brand.getName());
        });
        allProducts.forEach(product -> {
            if (SearchText.fold(product.getBrand()).contains(needle)) brandNames.add(product.getBrand());
        });
        List<BrandDto> brands = brandNames.stream().limit(limit)
                .map(name -> brandRepository.findByNameIgnoreCase(name)
                        .map(BrandDto::from)
                        .orElseGet(() -> new BrandDto(null, name, slugify(name), null, null)))
                .toList();

        Set<String> categoryNames = new LinkedHashSet<>();
        categoryRepository.findAll(Sort.by("name")).forEach(category -> {
            if (SearchText.fold(category.getName()).contains(needle)) categoryNames.add(category.getName());
        });
        allProducts.forEach(product -> {
            if (SearchText.fold(product.getCategory()).contains(needle)) categoryNames.add(product.getCategory());
        });
        List<CategoryDto> categories = categoryNames.stream().limit(limit)
                .map(name -> categoryRepository.findByNameIgnoreCase(name)
                        .map(CategoryDto::from)
                        .orElseGet(() -> new CategoryDto(null, name, slugify(name), null, null)))
                .toList();

        return new SuggestionDto(toDtos(products), brands, categories);
    }

    /** Global facet counts used to display how many products each filter holds. */
    @Transactional(readOnly = true)
    public FacetDto facets() {
        List<Product> products = productRepository.findAll();
        Map<String, Long> categories = new TreeMap<>();
        Map<String, Long> brands = new TreeMap<>();
        Map<String, Long> needs = new TreeMap<>();
        long onSale = 0;
        long inStock = 0;
        for (Product product : products) {
            categories.merge(product.getCategory(), 1L, Long::sum);
            brands.merge(product.getBrand(), 1L, Long::sum);
            product.getNeeds().forEach(need -> needs.merge(need, 1L, Long::sum));
            if (product.getOldPrice() != null && product.getOldPrice().compareTo(product.getPrice()) > 0) onSale++;
            if (product.getStock() > 0) inStock++;
        }
        return new FacetDto(products.size(), onSale, inStock, categories, brands, needs);
    }

    @Transactional(readOnly = true)
    public BrandDto brandBySlug(String slug) {
        return brandRepository.findBySlug(slug)
                .map(BrandDto::from)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Marque introuvable"));
    }

    @Transactional(readOnly = true)
    public CategoryDto categoryBySlug(String slug) {
        return categoryRepository.findBySlug(slug)
                .map(CategoryDto::from)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Catégorie introuvable"));
    }

    private static String slugify(String value) {
        return value.toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9]+", "-")
                .replaceAll("(^-|-$)", "");
    }

    @Transactional(readOnly = true)
    public ProductDto get(Long id) {
        Product product = find(id);
        return ProductDto.from(product, images(id), variants(id));
    }

    @Transactional(readOnly = true)
    public List<BrandDto> brandDtos() {
        return brandRepository.findAll(Sort.by("name")).stream().map(BrandDto::from).toList();
    }

    @Transactional(readOnly = true)
    public List<String> brands() {
        List<String> fromTable = brandRepository.findAll(Sort.by("name")).stream().map(Brand::getName).toList();
        return fromTable.isEmpty() ? productRepository.findDistinctBrands() : fromTable;
    }

    @Transactional(readOnly = true)
    public List<CategoryDto> categories() {
        return categoryRepository.findAll(Sort.by("name")).stream().map(CategoryDto::from).toList();
    }

    @Transactional(readOnly = true)
    public List<BannerDto> banners() {
        return bannerRepository.findByActiveTrueOrderByPositionAscIdAsc().stream().map(BannerDto::from).toList();
    }

    @Transactional(readOnly = true)
    public List<ProductDto> related(Long id) {
        Product product = find(id);
        List<Product> products = productRepository.findByCategoryIgnoreCaseAndIdNot(
                product.getCategory(), id, PageRequest.of(0, 6, Sort.by(Sort.Direction.DESC, "rating")));
        return toDtos(products);
    }

    @Transactional(readOnly = true)
    public List<ReviewDto> reviews(Long productId) {
        return reviews(productId, "recent");
    }

    @Transactional(readOnly = true)
    public List<ReviewDto> reviews(Long productId, String sort) {
        find(productId);
        List<Review> reviews = new ArrayList<>(reviewRepository.findByProductIdOrderByCreatedAtDesc(productId));
        Comparator<Review> comparator = switch (sort == null ? "recent" : sort) {
            case "rating" -> Comparator
                    .comparingInt(Review::getStars).reversed()
                    .thenComparing(Review::getCreatedAt, Comparator.reverseOrder());
            case "helpful" -> Comparator
                    .comparingInt(Review::getHelpfulCount).reversed()
                    .thenComparing(Review::getCreatedAt, Comparator.reverseOrder());
            default -> Comparator.comparing(Review::getCreatedAt, Comparator.reverseOrder());
        };
        reviews.sort(comparator);
        return reviews.stream().map(ReviewDto::from).toList();
    }

    @Transactional
    public ReviewDto markHelpful(Long productId, Long reviewId) {
        find(productId);
        Review review = reviewRepository.findById(reviewId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Avis introuvable"));
        if (!productId.equals(review.getProductId())) {
            throw new ApiException(HttpStatus.NOT_FOUND, "Avis introuvable");
        }
        review.setHelpfulCount(review.getHelpfulCount() + 1);
        reviewRepository.save(review);
        return ReviewDto.from(review);
    }

    @Transactional
    public ReviewDto addReview(User user, Long productId, ReviewRequest request) {
        Product product = find(productId);
        Review review = new Review();
        review.setProductId(productId);
        review.setAuthorName(user.getName());
        review.setStars(request.stars());
        review.setContent(request.content().trim());
        review.setVerified(orderRepository.countPurchases(user.getId(), productId) > 0);
        review.setCreatedAt(Instant.now());
        reviewRepository.saveAndFlush(review);

        long count = reviewRepository.countByProductId(productId);
        Double average = reviewRepository.averageStars(productId);
        product.setReviewCount((int) count);
        product.setRating(BigDecimal.valueOf(average == null ? 0 : average).setScale(1, RoundingMode.HALF_UP));
        productRepository.save(product);
        return ReviewDto.from(review);
    }

    public Product find(Long id) {
        return productRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Produit introuvable"));
    }

    private List<ProductDto> toDtos(List<Product> products) {
        if (products.isEmpty()) return List.of();
        List<Long> ids = products.stream().map(Product::getId).toList();
        Map<Long, List<ProductImage>> imagesByProduct = productImageRepository.findAllByProductIdIn(ids).stream()
                .collect(Collectors.groupingBy(ProductImage::getProductId));
        Map<Long, List<ProductVariant>> variantsByProduct = productVariantRepository.findAllByProductIdIn(ids).stream()
                .collect(Collectors.groupingBy(ProductVariant::getProductId));
        return products.stream().map(p -> ProductDto.from(
                p,
                imagesByProduct.getOrDefault(p.getId(), List.of()).stream().sorted((a,b)->Integer.compare(a.getPosition(), b.getPosition())).toList(),
                variantsByProduct.getOrDefault(p.getId(), List.of()).stream().sorted((a,b)->Long.compare(a.getId(), b.getId())).toList()
        )).toList();
    }

    private List<ProductImage> images(Long productId) { return productImageRepository.findByProductIdOrderByPositionAscIdAsc(productId); }
    private List<ProductVariant> variants(Long productId) { return productVariantRepository.findByProductIdOrderByIdAsc(productId); }

    private static Sort sortOf(String sort) {
        if (sort == null) return Sort.by(Sort.Order.desc("rating"), Sort.Order.desc("reviewCount"));
        return switch (sort) {
            case "newest" -> Sort.by(Sort.Order.desc("id"));
            case "priceAsc" -> Sort.by(Sort.Order.asc("price"));
            case "priceDesc" -> Sort.by(Sort.Order.desc("price"));
            default -> Sort.by(Sort.Order.desc("rating"), Sort.Order.desc("reviewCount"));
        };
    }
}
