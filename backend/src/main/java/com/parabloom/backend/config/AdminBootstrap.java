package com.parabloom.backend.config;

import com.parabloom.backend.model.Role;
import com.parabloom.backend.model.User;
import com.parabloom.backend.repository.UserRepository;
import java.util.Locale;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Creates (or refreshes) the administrator account from environment variables.
 * The password is never hard-coded and never logged; when ADMIN_PASSWORD is
 * empty the bootstrap is skipped with a warning.
 */
@Component
public class AdminBootstrap implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(AdminBootstrap.class);

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final String adminEmail;
    private final String adminPassword;

    public AdminBootstrap(
            UserRepository userRepository,
            PasswordEncoder passwordEncoder,
            @Value("${app.admin.email:admin@parabloom.com}") String adminEmail,
            @Value("${app.admin.password:}") String adminPassword) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.adminEmail = adminEmail;
        this.adminPassword = adminPassword;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (adminPassword == null || adminPassword.isBlank()) {
            log.warn("ADMIN_PASSWORD is not set: no administrator account was created. "
                    + "Set ADMIN_EMAIL and ADMIN_PASSWORD (see .env.example).");
            return;
        }
        if (adminPassword.length() < 8) {
            log.warn("ADMIN_PASSWORD is shorter than 8 characters: administrator account not created.");
            return;
        }

        String email = adminEmail.trim().toLowerCase(Locale.ROOT);
        User admin = userRepository.findByEmailIgnoreCase(email).orElseGet(User::new);
        admin.setName("Administration ParaBloom");
        admin.setEmail(email);
        admin.setPhone(null);
        admin.setRole(Role.ADMIN);
        admin.setActive(true);
        if (admin.getPasswordHash() == null || !passwordEncoder.matches(adminPassword, admin.getPasswordHash())) {
            admin.setPasswordHash(passwordEncoder.encode(adminPassword));
        }
        userRepository.save(admin);
        log.info("Administrator account ready: {}", email);
    }
}
