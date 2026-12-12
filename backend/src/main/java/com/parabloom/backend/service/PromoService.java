package com.parabloom.backend.service;

import com.parabloom.backend.dto.ProductDtos.PromoValidationResponse;
import com.parabloom.backend.model.PromoCode;
import com.parabloom.backend.repository.PromoCodeRepository;
import java.util.Locale;
import java.util.Optional;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class PromoService {

    private final PromoCodeRepository promoCodeRepository;

    public PromoService(PromoCodeRepository promoCodeRepository) {
        this.promoCodeRepository = promoCodeRepository;
    }

    /** Instant validation for the cart: never throws, returns a French message. */
    @Transactional(readOnly = true)
    public PromoValidationResponse validate(String rawCode) {
        String code = rawCode == null ? "" : rawCode.trim().toUpperCase(Locale.ROOT);
        Optional<PromoCode> promo = promoCodeRepository.findByCodeIgnoreCaseAndActiveTrue(code);
        if (promo.isPresent()) {
            return new PromoValidationResponse(
                    true, promo.get().getCode(), promo.get().getDiscountPercent(), "Code promo appliqué");
        }
        return new PromoValidationResponse(false, code, null, "Code promo invalide ou expiré");
    }
}
