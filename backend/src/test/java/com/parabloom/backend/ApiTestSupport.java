package com.parabloom.backend;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.parabloom.backend.model.Product;
import com.parabloom.backend.model.PromoCode;
import com.parabloom.backend.model.Role;
import com.parabloom.backend.model.User;
import com.parabloom.backend.repository.AddressRepository;
import com.parabloom.backend.repository.BannerRepository;
import com.parabloom.backend.repository.BrandRepository;
import com.parabloom.backend.repository.CategoryRepository;
import com.parabloom.backend.repository.NotificationRepository;
import com.parabloom.backend.repository.OrderRepository;
import com.parabloom.backend.repository.OrderStatusHistoryRepository;
import com.parabloom.backend.repository.PasswordResetRequestRepository;
import com.parabloom.backend.repository.PasswordResetTokenRepository;
import com.parabloom.backend.repository.PickupPointRepository;
import com.parabloom.backend.repository.ProductImageRepository;
import com.parabloom.backend.repository.ProductRepository;
import com.parabloom.backend.repository.ProductVariantRepository;
import com.parabloom.backend.repository.PromoCodeRepository;
import com.parabloom.backend.repository.ReviewRepository;
import com.parabloom.backend.repository.StockAuditLogRepository;
import com.parabloom.backend.repository.UserRepository;
import com.parabloom.backend.security.JwtService;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.AfterEach;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
public abstract class ApiTestSupport {

    @Autowired
    protected MockMvc mvc;

    @Autowired
    protected ObjectMapper objectMapper;

    @Autowired
    protected UserRepository userRepository;

    @Autowired
    protected ProductRepository productRepository;

    @Autowired
    protected PromoCodeRepository promoCodeRepository;

    @Autowired
    protected OrderRepository orderRepository;

    @Autowired
    protected ReviewRepository reviewRepository;

    @Autowired
    protected AddressRepository addressRepository;

    @Autowired
    protected ProductImageRepository productImageRepository;

    @Autowired
    protected ProductVariantRepository productVariantRepository;

    @Autowired
    protected BrandRepository brandRepository;

    @Autowired
    protected CategoryRepository categoryRepository;

    @Autowired
    protected BannerRepository bannerRepository;

    @Autowired
    protected NotificationRepository notificationRepository;

    @Autowired
    protected OrderStatusHistoryRepository orderStatusHistoryRepository;

    @Autowired
    protected PasswordResetTokenRepository passwordResetTokenRepository;

    @Autowired
    protected PasswordResetRequestRepository passwordResetRequestRepository;

    @Autowired
    protected PickupPointRepository pickupPointRepository;

    @Autowired
    protected StockAuditLogRepository stockAuditLogRepository;

    @Autowired
    protected PasswordEncoder passwordEncoder;

    @Autowired
    protected JwtService jwtService;

    @AfterEach
    protected void cleanDatabase() {
        reviewRepository.deleteAll();
        productImageRepository.deleteAll();
        notificationRepository.deleteAll();
        passwordResetTokenRepository.deleteAll();
        passwordResetRequestRepository.deleteAll();
        orderStatusHistoryRepository.deleteAll();
        stockAuditLogRepository.deleteAll();
        orderRepository.deleteAll();
        productVariantRepository.deleteAll();
        bannerRepository.deleteAll();
        addressRepository.deleteAll();
        promoCodeRepository.deleteAll();
        productRepository.deleteAll();
        userRepository.deleteAll();
        pickupPointRepository.deleteAll();
        brandRepository.deleteAll();
        categoryRepository.deleteAll();
    }

    protected String register(String email) throws Exception {
        String body = objectMapper.writeValueAsString(Map.of(
                "name", "Client Test",
                "email", email,
                "phone", "0600000000",
                "password", "Password123!"));
        String response = mvc.perform(post("/api/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);
        return objectMapper.readTree(response).get("token").asText();
    }

    protected User createUser(String email, Role role) {
        User user = new User();
        user.setName(role == Role.ADMIN ? "Admin Test" : "Client Test");
        user.setEmail(email.toLowerCase());
        user.setPhone("0600000000");
        user.setPasswordHash(passwordEncoder.encode("Password123!"));
        user.setRole(role);
        user.setActive(true);
        return userRepository.save(user);
    }

    protected String tokenFor(String email, Role role) {
        return jwtService.generate(createUser(email, role));
    }

    protected Product createProduct(
            String name, String brand, String category, String price, int stock, String... needs) {
        Product product = new Product();
        product.setName(name);
        product.setBrand(brand);
        product.setCategory(category);
        product.setPrice(new BigDecimal(price));
        product.setStock(stock);
        product.setDescription("Description de " + name);
        product.setNeeds(new LinkedHashSet<>(List.of(needs)));
        return productRepository.save(product);
    }

    protected PromoCode createPromo(String code, int percent) {
        PromoCode promo = new PromoCode();
        promo.setCode(code);
        promo.setDiscountPercent(percent);
        promo.setActive(true);
        return promoCodeRepository.save(promo);
    }

    protected long createAddress(String token) throws Exception {
        String body = objectMapper.writeValueAsString(Map.of(
                "label", "Maison",
                "street", "12 rue des Lilas",
                "city", "Lyon",
                "phone", "0612345678"));
        String response = mvc.perform(post("/api/addresses")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);
        return objectMapper.readTree(response).get("id").asLong();
    }

    protected JsonNode json(String response) throws Exception {
        return objectMapper.readTree(response);
    }

    protected static String bearer(String token) {
        return "Bearer " + token;
    }
}
