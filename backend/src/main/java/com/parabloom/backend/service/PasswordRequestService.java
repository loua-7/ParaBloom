package com.parabloom.backend.service;

import com.parabloom.backend.dto.AdminDtos.AdminResetPasswordResult;
import com.parabloom.backend.dto.AdminDtos.PasswordRequestDto;
import com.parabloom.backend.dto.ProductDtos.PageDto;
import com.parabloom.backend.exception.ApiException;
import com.parabloom.backend.model.PasswordResetRequest;
import com.parabloom.backend.model.ResetRequestStatus;
import com.parabloom.backend.model.User;
import com.parabloom.backend.repository.PasswordResetRequestRepository;
import com.parabloom.backend.repository.PasswordResetTokenRepository;
import com.parabloom.backend.repository.UserRepository;
import java.security.SecureRandom;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Forgot-password requests that an administrator handles from the admin panel.
 * The public endpoint records a request (one open request per account); the admin then
 * sets a new password, which is shown once so it can be given to the customer.
 */
@Service
public class PasswordRequestService {
    private static final Logger log = LoggerFactory.getLogger(PasswordRequestService.class);
    private static final String LETTERS = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz";
    private static final String DIGITS = "23456789";
    private static final int TEMPORARY_LENGTH = 10;
    private static final SecureRandom RANDOM = new SecureRandom();

    private final PasswordResetRequestRepository requests;
    private final UserRepository users;
    private final PasswordResetTokenRepository tokens;
    private final PasswordEncoder passwordEncoder;

    public PasswordRequestService(
            PasswordResetRequestRepository requests,
            UserRepository users,
            PasswordResetTokenRepository tokens,
            PasswordEncoder passwordEncoder) {
        this.requests = requests;
        this.users = users;
        this.tokens = tokens;
        this.passwordEncoder = passwordEncoder;
    }

    /** Called when a customer submits the forgot-password form for an existing account. */
    @Transactional
    public void record(User user) {
        PasswordResetRequest request = requests
                .findFirstByEmailIgnoreCaseAndStatus(user.getEmail(), ResetRequestStatus.PENDING)
                .orElseGet(() -> {
                    PasswordResetRequest created = new PasswordResetRequest();
                    created.setEmail(user.getEmail());
                    created.setStatus(ResetRequestStatus.PENDING);
                    created.setRequestCount(0);
                    return created;
                });
        request.setUserId(user.getId());
        request.setRequestedAt(Instant.now());
        request.setRequestCount(request.getRequestCount() + 1);
        requests.save(request);
    }

    @Transactional(readOnly = true)
    public PageDto<PasswordRequestDto> list(String status, int page, int size) {
        PageRequest pageable = PageRequest.of(
                Math.max(page, 0),
                Math.min(Math.max(size, 1), 100),
                Sort.by(Sort.Direction.DESC, "requestedAt"));
        Page<PasswordResetRequest> result = status == null || status.isBlank() || status.equalsIgnoreCase("ALL")
                ? requests.findAll(pageable)
                : requests.findByStatus(parseStatus(status), pageable);

        List<Long> userIds = result.getContent().stream()
                .map(PasswordResetRequest::getUserId)
                .filter(Objects::nonNull)
                .distinct()
                .toList();
        Map<Long, User> usersById = users.findAllById(userIds).stream()
                .collect(Collectors.toMap(User::getId, Function.identity()));

        List<PasswordRequestDto> content = result.getContent().stream()
                .map(request -> toDto(request, request.getUserId() == null ? null : usersById.get(request.getUserId())))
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

    @Transactional(readOnly = true)
    public long pendingCount() {
        return requests.countByStatus(ResetRequestStatus.PENDING);
    }

    /**
     * Sets a new password for the account behind the request. When the admin does not type one,
     * a random temporary password is generated. The password is returned only in this response.
     */
    @Transactional
    public AdminResetPasswordResult reset(Long id, String adminEmail, String requestedPassword) {
        PasswordResetRequest request = find(id);
        if (request.getStatus() != ResetRequestStatus.PENDING) {
            throw new ApiException(HttpStatus.CONFLICT, "Cette demande a déjà été traitée");
        }
        User user = request.getUserId() == null
                ? null
                : users.findById(request.getUserId()).orElse(null);
        if (user == null || !user.isActive()) {
            throw new ApiException(HttpStatus.NOT_FOUND, "Le compte de cette demande n'existe plus");
        }

        boolean generated = requestedPassword == null || requestedPassword.isBlank();
        String password = generated ? generatePassword() : requestedPassword;
        user.setPasswordHash(passwordEncoder.encode(password));
        users.save(user);
        // Old e-mail links must not work any more once the admin has set a password.
        tokens.deleteByUserId(user.getId());

        request.setStatus(ResetRequestStatus.DONE);
        request.setHandledAt(Instant.now());
        request.setHandledBy(adminEmail);
        requests.save(request);
        log.info("Password reset by administrator for request {}", id);
        return new AdminResetPasswordResult(password, generated, toDto(request, user));
    }

    @Transactional
    public PasswordRequestDto dismiss(Long id, String adminEmail) {
        PasswordResetRequest request = find(id);
        if (request.getStatus() != ResetRequestStatus.PENDING) {
            throw new ApiException(HttpStatus.CONFLICT, "Cette demande a déjà été traitée");
        }
        request.setStatus(ResetRequestStatus.DISMISSED);
        request.setHandledAt(Instant.now());
        request.setHandledBy(adminEmail);
        requests.save(request);
        User user = request.getUserId() == null ? null : users.findById(request.getUserId()).orElse(null);
        return toDto(request, user);
    }

    private PasswordResetRequest find(Long id) {
        return requests.findById(id)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Demande introuvable"));
    }

    private static ResetRequestStatus parseStatus(String status) {
        try {
            return ResetRequestStatus.valueOf(status.trim().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException ex) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Statut invalide");
        }
    }

    private static PasswordRequestDto toDto(PasswordResetRequest request, User user) {
        return new PasswordRequestDto(
                request.getId(),
                request.getUserId(),
                request.getEmail(),
                user == null ? null : user.getName(),
                user != null && user.isActive(),
                request.getRequestedAt(),
                request.getStatus().name(),
                request.getHandledAt(),
                request.getHandledBy(),
                request.getRequestCount());
    }

    /** 10 characters without look-alikes (no 0/O, 1/l/I), always with a letter and a digit. */
    static String generatePassword() {
        String all = LETTERS + DIGITS;
        List<Character> chars = new ArrayList<>();
        chars.add(LETTERS.charAt(RANDOM.nextInt(LETTERS.length())));
        chars.add(DIGITS.charAt(RANDOM.nextInt(DIGITS.length())));
        while (chars.size() < TEMPORARY_LENGTH) {
            chars.add(all.charAt(RANDOM.nextInt(all.length())));
        }
        Collections.shuffle(chars, RANDOM);
        StringBuilder builder = new StringBuilder();
        for (char c : chars) {
            builder.append(c);
        }
        return builder.toString();
    }
}
