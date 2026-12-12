package com.parabloom.backend.config;

import com.parabloom.backend.model.Address;
import com.parabloom.backend.model.Order;
import com.parabloom.backend.model.OrderItem;
import com.parabloom.backend.model.OrderStatus;
import com.parabloom.backend.model.OrderStatusHistory;
import com.parabloom.backend.model.PaymentMethod;
import com.parabloom.backend.model.Product;
import com.parabloom.backend.model.ProductVariant;
import com.parabloom.backend.model.Review;
import com.parabloom.backend.model.Role;
import com.parabloom.backend.model.User;
import com.parabloom.backend.repository.AddressRepository;
import com.parabloom.backend.repository.OrderRepository;
import com.parabloom.backend.repository.OrderStatusHistoryRepository;
import com.parabloom.backend.repository.ProductRepository;
import com.parabloom.backend.repository.ProductVariantRepository;
import com.parabloom.backend.repository.ReviewRepository;
import com.parabloom.backend.repository.UserRepository;
import com.parabloom.backend.service.OrderPricing;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Opt-in demo dataset. Enabled only with {@code DEMO_DATA=true}; the demo
 * password is a documented dummy value, never a production credential.
 *
 * <p>Idempotence: if the demo customer already exists, nothing is changed.
 * This keeps local restarts safe and avoids duplicate orders or reviews.</p>
 */
@Component
public class DemoDataBootstrap implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(DemoDataBootstrap.class);
    static final String DEMO_EMAIL = "demo@parabloom.com";
    static final String DEMO_PASSWORD = "Demo123!";
    private static final String DEMO_NAME = "Camille Demo";

    private final boolean enabled;
    private final UserRepository userRepository;
    private final AddressRepository addressRepository;
    private final ProductRepository productRepository;
    private final ProductVariantRepository variantRepository;
    private final ReviewRepository reviewRepository;
    private final OrderRepository orderRepository;
    private final OrderStatusHistoryRepository historyRepository;
    private final PasswordEncoder passwordEncoder;
    private final BigDecimal deliveryFee;
    private final BigDecimal freeDeliveryFrom;

    public DemoDataBootstrap(
            @Value("${app.demo.enabled:false}") boolean enabled,
            UserRepository userRepository,
            AddressRepository addressRepository,
            ProductRepository productRepository,
            ProductVariantRepository variantRepository,
            ReviewRepository reviewRepository,
            OrderRepository orderRepository,
            OrderStatusHistoryRepository historyRepository,
            PasswordEncoder passwordEncoder,
            @Value("${app.delivery.fee:3.00}") BigDecimal deliveryFee,
            @Value("${app.delivery.free-from:50.00}") BigDecimal freeDeliveryFrom) {
        this.enabled = enabled;
        this.userRepository = userRepository;
        this.addressRepository = addressRepository;
        this.productRepository = productRepository;
        this.variantRepository = variantRepository;
        this.reviewRepository = reviewRepository;
        this.orderRepository = orderRepository;
        this.historyRepository = historyRepository;
        this.passwordEncoder = passwordEncoder;
        this.deliveryFee = deliveryFee;
        this.freeDeliveryFrom = freeDeliveryFrom;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (!enabled) {
            return;
        }
        if (userRepository.findByEmailIgnoreCase(DEMO_EMAIL).isPresent()) {
            log.info("Demo customer already exists: {}", DEMO_EMAIL);
            return;
        }

        User demo = new User();
        demo.setName(DEMO_NAME);
        demo.setEmail(DEMO_EMAIL.toLowerCase(Locale.ROOT));
        demo.setPhone("+33 6 12 34 56 78");
        demo.setPasswordHash(passwordEncoder.encode(DEMO_PASSWORD));
        demo.setRole(Role.USER);
        demo.setActive(true);
        demo.setLoyaltyPoints(450);
        demo.setLoyaltyTier("SILVER");
        demo.setLocale("fr_FR");
        demo.setMarket("FR");
        demo = userRepository.save(demo);

        Address home = address(demo.getId(), "Domicile", "12 rue des Lilas", "75011 Paris",
                "+33 6 12 34 56 78", "75011");
        Address office = address(demo.getId(), "Bureau", "8 avenue de la République", "75011 Paris",
                "+33 6 98 76 54 32", "75011");
        addressRepository.saveAll(List.of(home, office));

        List<Product> products = productRepository.findAll().stream()
                .sorted(Comparator.comparing(Product::getId))
                .limit(2)
                .toList();
        if (products.size() < 2) {
            log.warn("Demo data skipped reviews/orders: the catalogue must be seeded first (run Flyway).");
            return;
        }
        demo.setWishlist(new HashSet<>(products.stream().map(Product::getId).toList()));
        userRepository.save(demo);

        review(products.get(0), 5, "Très agréable à utiliser, la texture est légère et le parfum discret.");
        review(products.get(1), 4, "Bon rapport qualité-prix, je recommande pour une routine simple.");

        List<Product> orderProducts = productRepository.findAll().stream()
                .sorted(Comparator.comparing(Product::getId))
                .limit(4)
                .toList();
        createOrder(demo, home, orderProducts.get(0), 2, OrderStatus.DELIVERED,
                Instant.now().minus(20, ChronoUnit.DAYS), "STANDARD");
        createOrder(demo, home, orderProducts.get(1), 1, OrderStatus.IN_DELIVERY,
                Instant.now().minus(4, ChronoUnit.DAYS), "EXPRESS");
        createOrder(demo, office, orderProducts.get(2), 1, OrderStatus.PREPARING,
                Instant.now().minus(1, ChronoUnit.DAYS), "STANDARD");
        createOrder(demo, office, orderProducts.get(3), 1, OrderStatus.CANCELLED,
                Instant.now().minus(8, ChronoUnit.DAYS), "STANDARD");

        log.info("Demo customer ready: {} (dummy password documented in README)", DEMO_EMAIL);
    }

    private Address address(Long userId, String label, String street, String city, String phone, String postcode) {
        Address address = new Address();
        address.setUserId(userId);
        address.setLabel(label);
        address.setStreet(street);
        address.setCity(city);
        address.setPhone(phone);
        address.setPostcode(postcode);
        address.setCountry("France");
        return address;
    }

    private void review(Product product, int stars, String content) {
        Review review = new Review();
        review.setProductId(product.getId());
        review.setAuthorName(DEMO_NAME);
        review.setStars(stars);
        review.setContent(content);
        review.setVerified(true);
        review.setHelpfulCount(2);
        review.setCreatedAt(Instant.now().minus(12, ChronoUnit.DAYS));
        reviewRepository.save(review);
    }

    private void createOrder(User user, Address address, Product product, int quantity,
                             OrderStatus status, Instant createdAt, String deliveryOption) {
        Optional<ProductVariant> variant = variantRepository.findByProductIdOrderByIdAsc(product.getId())
                .stream().findFirst();
        BigDecimal unitPrice = variant.map(ProductVariant::getPrice).orElse(product.getPrice());
        String size = variant.map(ProductVariant::getLabel).orElse("Taille unique");
        Long variantId = variant.map(ProductVariant::getId).orElse(null);
        String variantLabel = variant.map(ProductVariant::getLabel).orElse(null);

        OrderPricing.Totals totals = OrderPricing.totals(
                List.of(new OrderPricing.Line(unitPrice, quantity)),
                null, false, deliveryFee, freeDeliveryFrom);

        Order order = new Order();
        order.setUserId(user.getId());
        order.setCustomerName(user.getName());
        order.setCustomerEmail(user.getEmail());
        order.setCreatedAt(createdAt);
        order.setStatus(status);
        order.setPickup(false);
        order.setPaymentMethod(PaymentMethod.CARD);
        order.setDeliveryOption(deliveryOption);
        order.setShippingLabel(address.getLabel());
        order.setShippingStreet(address.getStreet());
        order.setShippingCity(address.getCity());
        order.setShippingPhone(address.getPhone());
        order.setSubtotal(totals.subtotal());
        order.setDiscount(totals.discount());
        order.setDelivery(totals.delivery());
        order.setDeliveryFee(totals.delivery());
        order.setTotal(totals.total());
        order.setVatRate(new BigDecimal("20.00"));
        order.setVatAmount(OrderPricing.vatAmount(totals.total(), new BigDecimal("20.00")));
        order.setLoyaltyPointsEarned(status == OrderStatus.CANCELLED ? 0 : totals.total().intValue());
        order.setReference("TEMP-" + java.util.UUID.randomUUID().toString().substring(0, 12));

        OrderItem item = new OrderItem();
        item.setProductId(product.getId());
        item.setProductName(product.getName());
        item.setProductSize(size);
        item.setQuantity(quantity);
        item.setUnitPrice(unitPrice);
        item.setVariantId(variantId);
        item.setVariantLabel(variantLabel);
        order.addItem(item);

        Order saved = orderRepository.save(order);
        saved.setReference(String.format("PB-DEMO-%03d", saved.getId()));
        orderRepository.saveAndFlush(saved);

        List<OrderStatus> timeline = new ArrayList<>();
        timeline.add(OrderStatus.RECEIVED);
        if (status == OrderStatus.PREPARING || status == OrderStatus.IN_DELIVERY || status == OrderStatus.DELIVERED) {
            timeline.add(OrderStatus.PREPARING);
        }
        if (status == OrderStatus.IN_DELIVERY || status == OrderStatus.DELIVERED) {
            timeline.add(OrderStatus.IN_DELIVERY);
        }
        if (status == OrderStatus.DELIVERED) {
            timeline.add(OrderStatus.DELIVERED);
        }
        if (status == OrderStatus.CANCELLED) {
            timeline.add(OrderStatus.CANCELLED);
        }
        for (int i = 0; i < timeline.size(); i++) {
            OrderStatusHistory history = new OrderStatusHistory();
            history.setOrderId(saved.getId());
            history.setStatus(timeline.get(i));
            history.setChangedAt(createdAt.plus(i, ChronoUnit.HOURS));
            historyRepository.save(history);
        }
    }
}
