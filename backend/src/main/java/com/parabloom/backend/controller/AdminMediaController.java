package com.parabloom.backend.controller;

import com.parabloom.backend.dto.ProductDtos.BannerDto;
import com.parabloom.backend.exception.ApiException;
import com.parabloom.backend.dto.ProductDtos.ProductDto;
import com.parabloom.backend.model.Banner;
import com.parabloom.backend.repository.BannerRepository;
import com.parabloom.backend.service.MediaStorageService;
import com.parabloom.backend.service.ProductAdminService;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/admin")
public class AdminMediaController {

    private final MediaStorageService mediaStorageService;
    private final ProductAdminService productAdminService;
    private final BannerRepository bannerRepository;

    public AdminMediaController(MediaStorageService mediaStorageService, ProductAdminService productAdminService, BannerRepository bannerRepository) {
        this.mediaStorageService = mediaStorageService;
        this.productAdminService = productAdminService;
        this.bannerRepository = bannerRepository;
    }

    @PostMapping("/products/{id}/images")
    @ResponseStatus(HttpStatus.CREATED)
    public ProductDto uploadProductImage(@PathVariable Long id, @RequestParam("file") MultipartFile file, @RequestParam(required = false) String alt) {
        if (!productAdminService.exists(id)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "Produit introuvable");
        }
        String url = mediaStorageService.storeProductImage(file, id);
        return productAdminService.addImage(id, url, alt);
    }

    @PostMapping(value = "/banners", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public BannerDto uploadBanner(@RequestParam("file") MultipartFile file,
                                  @RequestParam String title,
                                  @RequestParam(required = false) String subtitle,
                                  @RequestParam(required = false, defaultValue = "none") String linkType,
                                  @RequestParam(required = false) String linkValue,
                                  @RequestParam(required = false, defaultValue = "0") int position,
                                  @RequestParam(required = false, defaultValue = "true") boolean active) {
        String url = mediaStorageService.storeBannerImage(file);
        Banner banner = new Banner();
        banner.setTitle(title);
        banner.setSubtitle(subtitle);
        banner.setImageUrl(url);
        banner.setLinkType(linkType);
        banner.setLinkValue(linkValue);
        banner.setPosition(position);
        banner.setActive(active);
        return BannerDto.from(bannerRepository.save(banner));
    }
}
