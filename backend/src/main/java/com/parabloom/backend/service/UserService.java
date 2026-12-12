package com.parabloom.backend.service;

import com.parabloom.backend.dto.AuthDtos.AuthResponse;
import com.parabloom.backend.dto.OrderDtos.GdprExport;
import com.parabloom.backend.dto.OrderDtos.NotificationDto;
import com.parabloom.backend.dto.UserDtos.AddressDto;
import com.parabloom.backend.dto.UserDtos.ChangePasswordRequest;
import com.parabloom.backend.dto.UserDtos.MessageResponse;
import com.parabloom.backend.dto.UserDtos.UpdateProfileRequest;
import com.parabloom.backend.dto.UserDtos.UserDto;
import com.parabloom.backend.exception.ApiException;
import com.parabloom.backend.model.Notification;
import com.parabloom.backend.model.User;
import com.parabloom.backend.repository.AddressRepository;
import com.parabloom.backend.repository.NotificationRepository;
import com.parabloom.backend.repository.PasswordResetTokenRepository;
import com.parabloom.backend.repository.PromoCodeRepository;
import com.parabloom.backend.repository.UserRepository;
import com.parabloom.backend.security.JwtService;
import java.time.Instant;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final AddressRepository addressRepository;
    private final NotificationRepository notificationRepository;
    private final PasswordResetTokenRepository resetTokenRepository;
    private final PromoCodeRepository promoCodeRepository;
    private final OrderService orderService;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public UserService(
            UserRepository userRepository,
            AddressRepository addressRepository,
            NotificationRepository notificationRepository,
            PasswordResetTokenRepository resetTokenRepository,
            PromoCodeRepository promoCodeRepository,
            OrderService orderService,
            PasswordEncoder passwordEncoder,
            JwtService jwtService) {
        this.userRepository = userRepository;
        this.addressRepository = addressRepository;
        this.notificationRepository = notificationRepository;
        this.resetTokenRepository = resetTokenRepository;
        this.promoCodeRepository = promoCodeRepository;
        this.orderService = orderService;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    /** RGPD data portability: a machine-readable snapshot of the account. */
    @Transactional(readOnly = true)
    public GdprExport export(User user) {
        return new GdprExport(
                Instant.now().toString(),
                UserDto.from(user),
                orderService.forUser(user.getId()),
                addressRepository.findByUserIdOrderByIdAsc(user.getId()).stream().map(AddressDto::from).toList(),
                notificationRepository.findByUserIdOrderByCreatedAtDesc(user.getId()).stream()
                        .map(UserService::toNotificationDto).toList());
    }

    /**
     * The JWT subject is the e-mail, so changing it invalidates the current token:
     * a fresh token is returned to the client.
     */
    @Transactional
    public AuthResponse updateProfile(User user, UpdateProfileRequest request) {
        String email = AuthService.normalizeEmail(request.email());
        if (!email.equals(user.getEmail()) && userRepository.existsByEmailIgnoreCase(email)) {
            throw new ApiException(HttpStatus.CONFLICT, "Un compte existe déjà avec cet e-mail");
        }
        user.setName(request.name().trim());
        user.setEmail(email);
        user.setPhone(request.phone() == null || request.phone().isBlank() ? null : request.phone().trim());
        userRepository.save(user);
        return new AuthResponse(jwtService.generate(user), UserDto.from(user));
    }

    @Transactional
    public MessageResponse changePassword(User user, ChangePasswordRequest request) {
        if (!passwordEncoder.matches(request.currentPassword(), user.getPasswordHash())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Le mot de passe actuel est incorrect");
        }
        if (request.currentPassword().equals(request.newPassword())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Le nouveau mot de passe doit être différent");
        }
        user.setPasswordHash(passwordEncoder.encode(request.newPassword()));
        userRepository.save(user);
        return new MessageResponse("Mot de passe mis à jour");
    }

    /**
     * RGPD: anonymise the account but keeps the orders (legal / accounting
     * history). The e-mail is replaced and the hash randomised, so the account
     * cannot be logged into again.
     */
    @Transactional
    public MessageResponse deleteAccount(User user) {
        User managed = userRepository.findById(user.getId())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Compte introuvable"));
        addressRepository.deleteByUserId(managed.getId());
        notificationRepository.deleteByUserId(managed.getId());
        resetTokenRepository.deleteByUserId(managed.getId());
        promoCodeRepository.deleteByUserId(managed.getId());
        managed.getWishlist().clear();
        managed.setName("Compte supprimé");
        managed.setEmail("supprime-" + managed.getId() + "-" + UUID.randomUUID() + "@parabloom.invalid");
        managed.setPhone(null);
        managed.setPasswordHash(passwordEncoder.encode(UUID.randomUUID().toString()));
        managed.setActive(false);
        userRepository.save(managed);
        return new MessageResponse("Votre compte a été supprimé");
    }

    private static NotificationDto toNotificationDto(Notification notification) {
        return new NotificationDto(
                notification.getId(),
                notification.getType(),
                notification.getStatus(),
                notification.getReference(),
                notification.getOrderId(),
                notification.getCreatedAt(),
                notification.getReadAt() != null);
    }
}
