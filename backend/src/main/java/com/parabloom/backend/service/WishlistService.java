package com.parabloom.backend.service;

import com.parabloom.backend.dto.ProductDtos.ProductDto;
import com.parabloom.backend.dto.UserDtos.WishlistStatus;
import com.parabloom.backend.exception.ApiException;
import com.parabloom.backend.model.User;
import com.parabloom.backend.repository.ProductRepository;
import com.parabloom.backend.repository.UserRepository;
import java.util.Comparator;
import java.util.List;
import java.util.Set;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class WishlistService {

    private final ProductRepository productRepository;
    private final UserRepository userRepository;

    public WishlistService(ProductRepository productRepository, UserRepository userRepository) {
        this.productRepository = productRepository;
        this.userRepository = userRepository;
    }

    @Transactional(readOnly = true)
    public List<ProductDto> list(User user) {
        Set<Long> wishlist = managed(user).getWishlist();
        if (wishlist.isEmpty()) {
            return List.of();
        }
        return productRepository.findAllById(wishlist).stream()
                .map(ProductDto::from)
                .sorted(Comparator.comparing(ProductDto::name))
                .toList();
    }

    @Transactional(readOnly = true)
    public WishlistStatus contains(User user, Long productId) {
        return new WishlistStatus(managed(user).getWishlist().contains(productId));
    }

    @Transactional
    public WishlistStatus add(User user, Long productId) {
        if (!productRepository.existsById(productId)) {
            throw new ApiException(HttpStatus.NOT_FOUND, "Produit introuvable");
        }
        User managed = managed(user);
        managed.getWishlist().add(productId);
        userRepository.save(managed);
        return new WishlistStatus(true);
    }

    @Transactional
    public WishlistStatus remove(User user, Long productId) {
        User managed = managed(user);
        managed.getWishlist().remove(productId);
        userRepository.save(managed);
        return new WishlistStatus(false);
    }

    /**
     * The authenticated user is resolved outside the service transaction, so it
     * arrives detached and its lazy wishlist cannot be initialised. Re-loading
     * the row inside the transaction gives a managed entity.
     */
    private User managed(User user) {
        return userRepository.findById(user.getId())
                .orElseThrow(() -> new ApiException(HttpStatus.UNAUTHORIZED, "Session expirée"));
    }
}
