package com.parabloom.backend.service;

import com.parabloom.backend.dto.AuthDtos.AuthResponse;
import com.parabloom.backend.dto.AuthDtos.LoginRequest;
import com.parabloom.backend.dto.AuthDtos.RegisterRequest;
import com.parabloom.backend.dto.UserDtos.MessageResponse;
import com.parabloom.backend.dto.UserDtos.UserDto;
import com.parabloom.backend.exception.ApiException;
import com.parabloom.backend.model.PasswordResetToken;
import com.parabloom.backend.model.Role;
import com.parabloom.backend.model.User;
import com.parabloom.backend.repository.PasswordResetTokenRepository;
import com.parabloom.backend.repository.UserRepository;
import com.parabloom.backend.security.JwtService;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.HexFormat;
import java.util.Locale;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AuthService {

    private static final Logger log = LoggerFactory.getLogger(AuthService.class);
    private static final long RESET_MINUTES = 30;

    private final UserRepository userRepository;
    private final PasswordResetTokenRepository resetTokenRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final MailService mailService;
    private final PasswordRequestService passwordRequestService;

    public AuthService(
            UserRepository userRepository,
            PasswordResetTokenRepository resetTokenRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService,
            MailService mailService,
            PasswordRequestService passwordRequestService) {
        this.userRepository = userRepository;
        this.resetTokenRepository = resetTokenRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.mailService = mailService;
        this.passwordRequestService = passwordRequestService;
    }

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        String email = normalizeEmail(request.email());
        if (userRepository.existsByEmailIgnoreCase(email)) {
            throw new ApiException(HttpStatus.CONFLICT, "Un compte existe déjà avec cet e-mail");
        }
        User user = new User();
        user.setName(request.name().trim());
        user.setEmail(email);
        user.setPhone(blankToNull(request.phone()));
        user.setPasswordHash(passwordEncoder.encode(request.password()));
        user.setRole(Role.USER);
        user.setActive(true);
        userRepository.save(user);
        return new AuthResponse(jwtService.generate(user), UserDto.from(user));
    }

    @Transactional(readOnly = true)
    public AuthResponse login(LoginRequest request) {
        User user = userRepository.findByEmailIgnoreCase(normalizeEmail(request.email()))
                .orElseThrow(AuthService::invalidCredentials);
        if (!user.isActive() || !passwordEncoder.matches(request.password(), user.getPasswordHash())) {
            throw invalidCredentials();
        }
        return new AuthResponse(jwtService.generate(user), UserDto.from(user));
    }

    /**
     * A single-use token is stored hashed, so a database leak cannot be used to
     * reset passwords. The response is always identical to avoid enumerating
     * accounts.
     */
    @Transactional
    public MessageResponse forgotPassword(String email) {
        userRepository.findByEmailIgnoreCase(normalizeEmail(email)).ifPresent(user -> {
            if (user.isActive()) {
                // Also visible to administrators in the admin panel (tab "Demandes").
                passwordRequestService.record(user);
            }
            String raw = UUID.randomUUID().toString().replace("-", "");
            PasswordResetToken token = new PasswordResetToken();
            token.setUserId(user.getId());
            token.setTokenHash(hash(raw));
            token.setExpiresAt(Instant.now().plus(RESET_MINUTES, ChronoUnit.MINUTES));
            token.setUsed(false);
            token.setCreatedAt(Instant.now());
            resetTokenRepository.save(token);
            mailService.sendHtml(user.getEmail(), "Réinitialiser votre mot de passe ParaBloom",
                    MailTemplates.passwordReset(user.getName(), mailService.resetLink(raw)));
        });
        log.info("Forgot-password request processed");
        return new MessageResponse(
                "Si un compte existe pour cet e-mail, un lien de réinitialisation vous a été envoyé.");
    }

    @Transactional
    public MessageResponse resetPassword(String rawToken, String newPassword) {
        PasswordResetToken token = resetTokenRepository.findByTokenHash(hash(rawToken.trim()))
                .orElseThrow(() -> new ApiException(HttpStatus.BAD_REQUEST, "Lien de réinitialisation invalide"));
        if (token.isUsed() || token.getExpiresAt().isBefore(Instant.now())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Ce lien a expiré, demandez-en un nouveau");
        }
        User user = userRepository.findById(token.getUserId())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Compte introuvable"));
        user.setPasswordHash(passwordEncoder.encode(newPassword));
        userRepository.save(user);
        token.setUsed(true);
        resetTokenRepository.save(token);
        return new MessageResponse("Votre mot de passe a été mis à jour");
    }

    private static ApiException invalidCredentials() {
        return new ApiException(HttpStatus.UNAUTHORIZED, "E-mail ou mot de passe incorrect");
    }

    static String normalizeEmail(String email) {
        return email == null ? "" : email.trim().toLowerCase(Locale.ROOT);
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }

    private static String hash(String value) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            return HexFormat.of().formatHex(digest.digest(value.getBytes(StandardCharsets.UTF_8)));
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException(ex);
        }
    }
}
