package com.parabloom.backend.service;

import com.parabloom.backend.dto.OrderDtos.LoyaltyDto;
import com.parabloom.backend.dto.OrderDtos.LoyaltyRewardDto;
import com.parabloom.backend.exception.ApiException;
import com.parabloom.backend.model.PromoCode;
import com.parabloom.backend.model.User;
import com.parabloom.backend.repository.PromoCodeRepository;
import com.parabloom.backend.repository.UserRepository;
import java.util.List;
import java.util.Locale;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class LoyaltyService {

    private static final List<Reward> REWARDS = List.of(
            new Reward(200, 5),
            new Reward(500, 10),
            new Reward(1000, 20));

    private final UserRepository userRepository;
    private final PromoCodeRepository promoCodeRepository;

    public LoyaltyService(UserRepository userRepository, PromoCodeRepository promoCodeRepository) {
        this.userRepository = userRepository;
        this.promoCodeRepository = promoCodeRepository;
    }

    @Transactional(readOnly = true)
    public LoyaltyDto loyalty(User user) {
        return new LoyaltyDto(
                user.getLoyaltyPoints(),
                user.getLoyaltyTier(),
                nextTier(user.getLoyaltyPoints()),
                REWARDS.stream()
                        .map(reward -> new LoyaltyRewardDto(label(reward), reward.percent(), reward.points()))
                        .toList(),
                null);
    }

    @Transactional
    public LoyaltyDto redeem(User user, int points) {
        Reward reward = REWARDS.stream().filter(item -> item.points() == points).findFirst()
                .orElseThrow(() -> new ApiException(HttpStatus.BAD_REQUEST, "Palier de fidélité inconnu"));
        if (user.getLoyaltyPoints() < points) {
            throw new ApiException(HttpStatus.CONFLICT, "Vous n'avez pas assez de points");
        }
        PromoCode promo = new PromoCode();
        promo.setCode("FID-" + UUID.randomUUID().toString().substring(0, 6).toUpperCase(Locale.ROOT));
        promo.setDiscountPercent(reward.percent());
        promo.setActive(true);
        promo.setUserId(user.getId());
        promo.setPointsCost(points);
        promoCodeRepository.save(promo);

        user.setLoyaltyPoints(user.getLoyaltyPoints() - points);
        user.setLoyaltyTier(tierFor(user.getLoyaltyPoints()));
        userRepository.save(user);
        LoyaltyDto account = loyalty(user);
        return new LoyaltyDto(account.points(), account.tier(), account.nextTierPoints(),
                account.rewards(), promo.getCode());
    }

    private static String label(Reward reward) {
        return "-" + reward.percent() + "%";
    }

    private static int nextTier(int points) {
        if (points < 300) return 300 - points;
        if (points < 800) return 800 - points;
        return 0;
    }

    private static String tierFor(int points) {
        if (points >= 800) return "GOLD";
        if (points >= 300) return "SILVER";
        return "BRONZE";
    }

    private record Reward(int points, int percent) {
    }
}
