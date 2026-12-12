package com.parabloom.backend.service;

import com.parabloom.backend.dto.AdminDtos.BannerRequest;
import com.parabloom.backend.dto.AdminDtos.BrandRequest;
import com.parabloom.backend.dto.AdminDtos.CategoryRequest;
import com.parabloom.backend.dto.AdminDtos.PromoCodeDto;
import com.parabloom.backend.dto.AdminDtos.PromoCodeRequest;
import com.parabloom.backend.dto.ProductDtos.BannerDto;
import com.parabloom.backend.dto.ProductDtos.BrandDto;
import com.parabloom.backend.dto.ProductDtos.CategoryDto;
import com.parabloom.backend.dto.ProductDtos.PageDto;
import com.parabloom.backend.exception.ApiException;
import com.parabloom.backend.model.Banner;
import com.parabloom.backend.model.Brand;
import com.parabloom.backend.model.Category;
import com.parabloom.backend.model.PromoCode;
import com.parabloom.backend.repository.BannerRepository;
import com.parabloom.backend.repository.BrandRepository;
import com.parabloom.backend.repository.CategoryRepository;
import com.parabloom.backend.repository.ProductRepository;
import com.parabloom.backend.repository.PromoCodeRepository;
import com.parabloom.backend.repository.UserRepository;
import java.util.List;
import java.util.Locale;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** CRUD used by the brands, categories, banners and promo-code admin screens. */
@Service
public class AdminCatalogueService {

    private final BrandRepository brandRepository;
    private final CategoryRepository categoryRepository;
    private final BannerRepository bannerRepository;
    private final PromoCodeRepository promoCodeRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;

    public AdminCatalogueService(
            BrandRepository brandRepository,
            CategoryRepository categoryRepository,
            BannerRepository bannerRepository,
            PromoCodeRepository promoCodeRepository,
            ProductRepository productRepository,
            UserRepository userRepository) {
        this.brandRepository = brandRepository;
        this.categoryRepository = categoryRepository;
        this.bannerRepository = bannerRepository;
        this.promoCodeRepository = promoCodeRepository;
        this.productRepository = productRepository;
        this.userRepository = userRepository;
    }

    /* ---------- Brands ---------- */

    @Transactional(readOnly = true)
    public PageDto<BrandDto> brands(int page, int size, String query) {
        List<BrandDto> all = brandRepository.findAll(Sort.by("name")).stream()
                .filter(brand -> matches(query, brand.getName(), brand.getSlug(), brand.getDescription()))
                .map(BrandDto::from)
                .toList();
        return slice(all, page, size);
    }

    @Transactional
    public BrandDto createBrand(BrandRequest request) {
        String name = request.name().trim();
        String slug = slug(request.slug(), name);
        if (brandRepository.existsByNameIgnoreCase(name)) {
            throw new ApiException(HttpStatus.CONFLICT, "Cette marque existe déjà");
        }
        if (brandRepository.existsBySlug(slug)) {
            throw new ApiException(HttpStatus.CONFLICT, "Cet identifiant URL est déjà utilisé");
        }
        Brand brand = new Brand();
        apply(brand, request, name, slug);
        return BrandDto.from(brandRepository.save(brand));
    }

    @Transactional
    public BrandDto updateBrand(Long id, BrandRequest request) {
        Brand brand = brandRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Marque introuvable"));
        String name = request.name().trim();
        String slug = slug(request.slug(), name);
        if (brandRepository.existsByNameIgnoreCaseAndIdNot(name, id)) {
            throw new ApiException(HttpStatus.CONFLICT, "Cette marque existe déjà");
        }
        if (brandRepository.existsBySlugAndIdNot(slug, id)) {
            throw new ApiException(HttpStatus.CONFLICT, "Cet identifiant URL est déjà utilisé");
        }
        String previousName = brand.getName();
        apply(brand, request, name, slug);
        Brand saved = brandRepository.save(brand);
        if (!previousName.equalsIgnoreCase(name)) {
            productRepository.renameBrandReferences(name, id);
        }
        return BrandDto.from(saved);
    }

    @Transactional
    public void deleteBrand(Long id) {
        Brand brand = brandRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Marque introuvable"));
        productRepository.clearBrandReference(id);
        brandRepository.delete(brand);
    }

    /* ---------- Categories ---------- */

    @Transactional(readOnly = true)
    public PageDto<CategoryDto> categories(int page, int size, String query) {
        List<CategoryDto> all = categoryRepository.findAll(Sort.by("name")).stream()
                .filter(category -> matches(query, category.getName(), category.getSlug(), category.getDescription()))
                .map(CategoryDto::from)
                .toList();
        return slice(all, page, size);
    }

    @Transactional
    public CategoryDto createCategory(CategoryRequest request) {
        String name = request.name().trim();
        String slug = slug(request.slug(), name);
        if (categoryRepository.existsByNameIgnoreCase(name)) {
            throw new ApiException(HttpStatus.CONFLICT, "Cette catégorie existe déjà");
        }
        if (categoryRepository.existsBySlug(slug)) {
            throw new ApiException(HttpStatus.CONFLICT, "Cet identifiant URL est déjà utilisé");
        }
        Category category = new Category();
        apply(category, request, name, slug);
        return CategoryDto.from(categoryRepository.save(category));
    }

    @Transactional
    public CategoryDto updateCategory(Long id, CategoryRequest request) {
        Category category = categoryRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Catégorie introuvable"));
        String name = request.name().trim();
        String slug = slug(request.slug(), name);
        if (categoryRepository.existsByNameIgnoreCaseAndIdNot(name, id)) {
            throw new ApiException(HttpStatus.CONFLICT, "Cette catégorie existe déjà");
        }
        if (categoryRepository.existsBySlugAndIdNot(slug, id)) {
            throw new ApiException(HttpStatus.CONFLICT, "Cet identifiant URL est déjà utilisé");
        }
        String previousName = category.getName();
        apply(category, request, name, slug);
        Category saved = categoryRepository.save(category);
        if (!previousName.equalsIgnoreCase(name)) {
            productRepository.renameCategoryReferences(name, id);
        }
        return CategoryDto.from(saved);
    }

    @Transactional
    public void deleteCategory(Long id) {
        Category category = categoryRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Catégorie introuvable"));
        productRepository.clearCategoryReference(id);
        categoryRepository.delete(category);
    }

    /* ---------- Banners ---------- */

    @Transactional(readOnly = true)
    public PageDto<BannerDto> banners(int page, int size) {
        List<BannerDto> all = bannerRepository.findAll(Sort.by("position").ascending().and(Sort.by("id")))
                .stream().map(BannerDto::from).toList();
        return slice(all, page, size);
    }

    @Transactional
    public BannerDto createBanner(BannerRequest request) {
        Banner banner = new Banner();
        apply(banner, request);
        return BannerDto.from(bannerRepository.save(banner));
    }

    @Transactional
    public BannerDto updateBanner(Long id, BannerRequest request) {
        Banner banner = bannerRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Bannière introuvable"));
        apply(banner, request);
        return BannerDto.from(bannerRepository.save(banner));
    }

    @Transactional
    public BannerDto setBannerActive(Long id, boolean active) {
        Banner banner = bannerRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Bannière introuvable"));
        banner.setActive(active);
        return BannerDto.from(bannerRepository.save(banner));
    }

    @Transactional
    public void deleteBanner(Long id) {
        Banner banner = bannerRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Bannière introuvable"));
        bannerRepository.delete(banner);
    }

    /* ---------- Promo codes ---------- */

    @Transactional(readOnly = true)
    public PageDto<PromoCodeDto> promoCodes(int page, int size, String query) {
        List<PromoCodeDto> all = promoCodeRepository.findAll(Sort.by("code")).stream()
                .filter(promo -> matches(query, promo.getCode()))
                .map(PromoCodeDto::from)
                .toList();
        return slice(all, page, size);
    }

    @Transactional
    public PromoCodeDto createPromoCode(PromoCodeRequest request) {
        String code = normalizeCode(request.code());
        if (promoCodeRepository.existsByCodeIgnoreCase(code)) {
            throw new ApiException(HttpStatus.CONFLICT, "Ce code promo existe déjà");
        }
        validateUser(request.userId());
        PromoCode promo = new PromoCode();
        apply(promo, request, code);
        return PromoCodeDto.from(promoCodeRepository.save(promo));
    }

    @Transactional
    public PromoCodeDto updatePromoCode(Long id, PromoCodeRequest request) {
        PromoCode promo = promoCodeRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Code promo introuvable"));
        String code = normalizeCode(request.code());
        if (promoCodeRepository.existsByCodeIgnoreCaseAndIdNot(code, id)) {
            throw new ApiException(HttpStatus.CONFLICT, "Ce code promo existe déjà");
        }
        validateUser(request.userId());
        apply(promo, request, code);
        return PromoCodeDto.from(promoCodeRepository.save(promo));
    }

    @Transactional
    public void deletePromoCode(Long id) {
        PromoCode promo = promoCodeRepository.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Code promo introuvable"));
        promoCodeRepository.delete(promo);
    }

    /* ---------- Helpers ---------- */

    private static void apply(Brand brand, BrandRequest request, String name, String slug) {
        brand.setName(name);
        brand.setSlug(slug);
        brand.setLogoUrl(blankToNull(request.logoUrl()));
        brand.setDescription(blankToNull(request.description()));
    }

    private static void apply(Category category, CategoryRequest request, String name, String slug) {
        category.setName(name);
        category.setSlug(slug);
        category.setImageUrl(blankToNull(request.imageUrl()));
        category.setDescription(blankToNull(request.description()));
    }

    private static void apply(Banner banner, BannerRequest request) {
        banner.setTitle(request.title().trim());
        banner.setSubtitle(blankToNull(request.subtitle()));
        banner.setImageUrl(request.imageUrl().trim());
        banner.setLinkType(request.linkType() == null || request.linkType().isBlank()
                ? "none" : request.linkType().trim().toLowerCase(Locale.ROOT));
        banner.setLinkValue(blankToNull(request.linkValue()));
        banner.setPosition(request.position() == null ? 0 : request.position());
        banner.setActive(request.active() == null || request.active());
    }

    private static void apply(PromoCode promo, PromoCodeRequest request, String code) {
        promo.setCode(code);
        promo.setDiscountPercent(request.discountPercent());
        promo.setActive(request.active() == null || request.active());
        promo.setUserId(request.userId());
        promo.setPointsCost(request.pointsCost() == null ? 0 : request.pointsCost());
    }

    private void validateUser(Long userId) {
        if (userId != null && !userRepository.existsById(userId)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Client introuvable");
        }
    }

    private static String normalizeCode(String raw) {
        return raw.trim().toUpperCase(Locale.ROOT);
    }

    private static String slug(String provided, String fallback) {
        String value = provided == null || provided.isBlank() ? slugify(fallback) : provided.trim();
        return slugify(value);
    }

    private static String slugify(String value) {
        return value.toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9]+", "-")
                .replaceAll("(^-|-$)", "");
    }

    private static boolean matches(String query, String... values) {
        if (query == null || query.isBlank()) {
            return true;
        }
        String needle = query.trim().toLowerCase(Locale.ROOT);
        for (String value : values) {
            if (value != null && value.toLowerCase(Locale.ROOT).contains(needle)) {
                return true;
            }
        }
        return false;
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }

    private static <T> PageDto<T> slice(List<T> all, int page, int size) {
        int safePage = Math.max(page, 0);
        int safeSize = Math.min(Math.max(size, 1), 100);
        int from = Math.min(safePage * safeSize, all.size());
        int to = Math.min(from + safeSize, all.size());
        int totalPages = safeSize == 0 ? 0 : (all.size() + safeSize - 1) / safeSize;
        return new PageDto<>(
                all.subList(from, to),
                safePage,
                safeSize,
                all.size(),
                totalPages,
                to < all.size(),
                safePage == 0,
                to >= all.size());
    }
}
