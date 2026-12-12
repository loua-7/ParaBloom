package com.parabloom.backend.service;

import com.parabloom.backend.dto.OrderDtos.CreateOrderRequest;
import com.parabloom.backend.dto.OrderDtos.HistoryDto;
import com.parabloom.backend.dto.OrderDtos.OrderDto;
import com.parabloom.backend.dto.OrderDtos.OrderItemDto;
import com.parabloom.backend.dto.OrderDtos.OrderItemRequest;
import com.parabloom.backend.dto.OrderDtos.ReorderItem;
import com.parabloom.backend.dto.OrderDtos.ShippingDto;
import com.parabloom.backend.dto.ProductDtos.PageDto;
import com.parabloom.backend.exception.ApiException;
import com.parabloom.backend.model.Address;
import com.parabloom.backend.model.Notification;
import com.parabloom.backend.model.Order;
import com.parabloom.backend.model.OrderItem;
import com.parabloom.backend.model.OrderStatus;
import com.parabloom.backend.model.OrderStatusHistory;
import com.parabloom.backend.model.PaymentMethod;
import com.parabloom.backend.model.Product;
import com.parabloom.backend.model.ProductVariant;
import com.parabloom.backend.model.PromoCode;
import com.parabloom.backend.model.User;
import com.parabloom.backend.repository.AddressRepository;
import com.parabloom.backend.repository.NotificationRepository;
import com.parabloom.backend.repository.OrderRepository;
import com.parabloom.backend.repository.OrderStatusHistoryRepository;
import com.parabloom.backend.repository.ProductRepository;
import com.parabloom.backend.repository.ProductVariantRepository;
import com.parabloom.backend.repository.PromoCodeRepository;
import com.parabloom.backend.repository.UserRepository;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class OrderService {

    private final OrderRepository orderRepository;
    private final ProductRepository productRepository;
    private final AddressRepository addressRepository;
    private final PromoCodeRepository promoCodeRepository;
    private final ProductVariantRepository productVariantRepository;
    private final OrderStatusHistoryRepository historyRepository;
    private final NotificationRepository notificationRepository;
    private final UserRepository userRepository;
    private final MailService mailService;
    private final InvoiceService invoiceService;
    private final StockAuditService stockAuditService;
    private final BigDecimal deliveryFee;
    private final BigDecimal freeDeliveryFrom;

    public OrderService(
            OrderRepository orderRepository,
            ProductRepository productRepository,
            AddressRepository addressRepository,
            PromoCodeRepository promoCodeRepository,
            ProductVariantRepository productVariantRepository,
            OrderStatusHistoryRepository historyRepository,
            NotificationRepository notificationRepository,
            UserRepository userRepository,
            MailService mailService,
            InvoiceService invoiceService,
            StockAuditService stockAuditService,
            @Value("${app.delivery.fee}") BigDecimal deliveryFee,
            @Value("${app.delivery.free-from}") BigDecimal freeDeliveryFrom,
            @Value("${app.market:FR}") String market) {
        this.orderRepository = orderRepository;
        this.productRepository = productRepository;
        this.addressRepository = addressRepository;
        this.promoCodeRepository = promoCodeRepository;
        this.productVariantRepository = productVariantRepository;
        this.historyRepository = historyRepository;
        this.notificationRepository = notificationRepository;
        this.userRepository = userRepository;
        this.mailService = mailService;
        this.invoiceService = invoiceService;
        this.stockAuditService = stockAuditService;
        this.deliveryFee = deliveryFee;
        this.freeDeliveryFrom = marketThreshold(market, freeDeliveryFrom);
    }

    /**
     * The catalogue is stored in euros. UK (30 GBP) and TN (150 TND) thresholds
     * are converted back with the same demo rates used by the Flutter client,
     * so the order total and the cart estimate always agree.
     */
    private static BigDecimal marketThreshold(String market, BigDecimal fallback) {
        String code = market == null ? "FR" : market.trim().toUpperCase();
        return switch (code) {
            case "UK" -> new BigDecimal("30").divide(new BigDecimal("0.86"), 4, RoundingMode.HALF_UP);
            case "TN" -> new BigDecimal("150").divide(new BigDecimal("3.35"), 4, RoundingMode.HALF_UP);
            default -> fallback;
        };
    }

    @Transactional
    public OrderDto create(User user, CreateOrderRequest request) {
        PaymentMethod paymentMethod = parsePaymentMethod(request.paymentMethod());
        boolean pickup = Boolean.TRUE.equals(request.pickup());
        String deliveryOption = pickup ? "PICKUP" : normalizeDeliveryOption(request.deliveryOption());

        Order order = new Order();
        order.setUserId(user.getId());
        order.setCustomerName(user.getName());
        order.setCustomerEmail(user.getEmail());
        order.setCreatedAt(Instant.now());
        order.setStatus(OrderStatus.RECEIVED);
        order.setPickup(pickup);
        order.setPaymentMethod(paymentMethod);
        order.setDeliveryOption(deliveryOption);
        order.setOrderNotes(request.orderNotes() == null || request.orderNotes().isBlank() ? null : request.orderNotes().trim());
        order.setPickupPointId(request.pickupPointId());
        order.setPickupPointName(request.pickupPointName());

        List<OrderPricing.Line> lines = new ArrayList<>();
        for (OrderItemRequest item : request.items()) {
            Product product = productRepository.findForUpdate(item.productId())
                    .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Produit introuvable : " + item.productId()));

            String size = item.size().trim();
            BigDecimal unitPrice = product.getPrice();
            Long variantId = null;
            String variantLabel = null;
            if (item.variantId() != null) {
                ProductVariant variant = productVariantRepository.findByIdAndProductId(item.variantId(), product.getId())
                        .orElseThrow(() -> new ApiException(HttpStatus.BAD_REQUEST, "Variante invalide pour " + product.getName()));
                if (variant.getStock() < item.quantity()) {
                    throw new ApiException(HttpStatus.CONFLICT, "Stock insuffisant pour " + product.getName() + " (" + variant.getLabel() + ")");
                }
                variant.setStock(variant.getStock() - item.quantity());
                size = variant.getLabel();
                unitPrice = variant.getPrice();
                variantId = variant.getId();
                variantLabel = variant.getLabel();
                stockAuditService.record(product.getId(), variant.getId(), -item.quantity(),
                        variant.getStock(), "ORDER_CREATED");
            } else {
                if (product.getStock() < item.quantity()) {
                    throw new ApiException(HttpStatus.CONFLICT, "Stock insuffisant pour " + product.getName());
                }
                product.setStock(product.getStock() - item.quantity());
                stockAuditService.record(product.getId(), null, -item.quantity(),
                        product.getStock(), "ORDER_CREATED");
            }

            OrderItem orderItem = new OrderItem();
            orderItem.setProductId(product.getId());
            orderItem.setProductName(product.getName());
            orderItem.setProductSize(size);
            orderItem.setQuantity(item.quantity());
            orderItem.setUnitPrice(unitPrice);
            orderItem.setVariantId(variantId);
            orderItem.setVariantLabel(variantLabel);
            order.addItem(orderItem);

            lines.add(new OrderPricing.Line(unitPrice, item.quantity()));
        }

        Integer promoPercent = null;
        if (request.promoCode() != null && !request.promoCode().isBlank()) {
            PromoCode promo = promoCodeRepository.findByCodeIgnoreCaseAndActiveTrue(request.promoCode().trim())
                    .orElseThrow(() -> new ApiException(HttpStatus.BAD_REQUEST, "Code promo invalide"));
            if (promo.getUserId() != null && !promo.getUserId().equals(user.getId())) {
                throw new ApiException(HttpStatus.BAD_REQUEST, "Code promo invalide");
            }
            promoPercent = promo.getDiscountPercent();
            order.setPromoCode(promo.getCode());
        }

        if (!pickup) {
            if (request.addressId() == null) {
                throw new ApiException(HttpStatus.BAD_REQUEST, "Adresse de livraison requise");
            }
            Address address = addressRepository.findByIdAndUserId(request.addressId(), user.getId())
                    .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Adresse introuvable"));
            order.setShippingLabel(address.getLabel());
            order.setShippingStreet(address.getStreet());
            order.setShippingCity(address.getCity());
            order.setShippingPhone(address.getPhone());
        }

        BigDecimal configuredFee = deliveryFee;
        if ("EXPRESS".equals(deliveryOption) && !pickup) {
            configuredFee = deliveryFee.add(new BigDecimal("4.90"));
        }
        OrderPricing.Totals totals = OrderPricing.totals(lines, promoPercent, pickup, configuredFee, freeDeliveryFrom);
        order.setSubtotal(totals.subtotal());
        order.setDiscount(totals.discount());
        order.setDelivery(totals.delivery());
        order.setTotal(totals.total());
        order.setDeliveryFee(totals.delivery());
        BigDecimal vatRate = new BigDecimal("20.00");
        order.setVatRate(vatRate);
        order.setVatAmount(OrderPricing.vatAmount(totals.total(), vatRate));
        int earned = totals.total().intValue();
        order.setLoyaltyPointsEarned(earned);

        order.setReference("TEMP-" + java.util.UUID.randomUUID().toString().substring(0, 12));
        Order saved = orderRepository.save(order);
        saved.setReference(reference(saved));
        orderRepository.saveAndFlush(saved);

        addHistory(saved, OrderStatus.RECEIVED);
        notify(saved, OrderStatus.RECEIVED);
        mailService.sendHtml(saved.getCustomerEmail(), "Votre commande ParaBloom " + saved.getReference(),
                MailTemplates.orderConfirmation(saved));

        user.setLoyaltyPoints(user.getLoyaltyPoints() + earned);
        user.setLoyaltyTier(tierFor(user.getLoyaltyPoints()));
        userRepository.save(user);
        return toDto(saved, false);
    }

    @Transactional(readOnly = true)
    public List<OrderDto> forUser(Long userId) {
        return orderRepository.findByUserIdOrderByCreatedAtDesc(userId).stream()
                .map(order -> toDto(order, false)).toList();
    }

    @Transactional(readOnly = true)
    public OrderDto getForUser(Long userId, Long orderId) {
        return orderRepository.findByIdAndUserId(orderId, userId).map(order -> toDto(order, false))
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Commande introuvable"));
    }

    @Transactional(readOnly = true)
    public List<OrderDto> all() {
        return orderRepository.findAllByOrderByCreatedAtDesc().stream().map(this::toDto).toList();
    }

    /** Paginated, searchable order list used by the admin panel. */
    @Transactional(readOnly = true)
    public PageDto<OrderDto> allPage(int page, int size, String status, String query) {
        int safePage = Math.max(page, 0);
        int safeSize = Math.min(Math.max(size, 1), 100);
        Specification<Order> spec = orderSpec(status, query);
        Page<Order> result = orderRepository.findAll(
                spec, PageRequest.of(safePage, safeSize, Sort.by(Sort.Direction.DESC, "createdAt")));
        return new PageDto<>(
                result.getContent().stream().map(this::toDto).toList(),
                result.getNumber(),
                result.getSize(),
                result.getTotalElements(),
                result.getTotalPages(),
                result.hasNext(),
                result.isFirst(),
                result.isLast());
    }

    @Transactional(readOnly = true)
    public OrderDto adminGet(Long orderId) {
        return orderRepository.findById(orderId).map(this::toDto)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Commande introuvable"));
    }

    @Transactional
    public OrderDto updateAdminNotes(Long orderId, String notes) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Commande introuvable"));
        order.setAdminNotes(notes == null || notes.isBlank() ? null : notes.trim());
        orderRepository.save(order);
        return toDto(order);
    }

    /** CSV export with a semicolon separator, ready for French Excel. */
    @Transactional(readOnly = true)
    public String exportCsv(String status, String query) {
        List<Order> orders = orderRepository.findAll(
                orderSpec(status, query), Sort.by(Sort.Direction.DESC, "createdAt"));
        DateTimeFormatter date = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm").withZone(ZoneOffset.UTC);
        StringBuilder csv = new StringBuilder();
        csv.append("Référence;Date;Client;E-mail;Statut;Paiement;Réception;Sous-total;Remise;Livraison;TVA;Total;Points;Note client;Note interne\r\n");
        for (Order order : orders) {
            csv.append(csvCell(order.getReference())).append(';')
                    .append(csvCell(date.format(order.getCreatedAt()))).append(';')
                    .append(csvCell(order.getCustomerName())).append(';')
                    .append(csvCell(order.getCustomerEmail())).append(';')
                    .append(csvCell(order.getStatus().name())).append(';')
                    .append(csvCell(order.getPaymentMethod().name())).append(';')
                    .append(csvCell(order.getDeliveryOption())).append(';')
                    .append(csvCell(order.getSubtotal().toPlainString())).append(';')
                    .append(csvCell(order.getDiscount().toPlainString())).append(';')
                    .append(csvCell(order.getDelivery().toPlainString())).append(';')
                    .append(csvCell(order.getVatAmount().toPlainString())).append(';')
                    .append(csvCell(order.getTotal().toPlainString())).append(';')
                    .append(order.getLoyaltyPointsEarned()).append(';')
                    .append(csvCell(order.getOrderNotes())).append(';')
                    .append(csvCell(order.getAdminNotes())).append("\r\n");
        }
        return csv.toString();
    }

    private static String csvCell(String value) {
        if (value == null) {
            return "\"\"";
        }
        return "\"" + value.replace("\"", "\"\"") + "\"";
    }

    private static Specification<Order> orderSpec(String status, String query) {
        return (root, criteriaQuery, cb) -> {
            List<jakarta.persistence.criteria.Predicate> predicates = new ArrayList<>();
            if (status != null && !status.isBlank()) {
                predicates.add(cb.equal(root.get("status"), parseStatus(status)));
            }
            if (query != null && !query.isBlank()) {
                String like = "%" + query.trim().toLowerCase(Locale.ROOT) + "%";
                predicates.add(cb.or(
                        cb.like(cb.lower(root.get("reference")), like),
                        cb.like(cb.lower(root.get("customerName")), like),
                        cb.like(cb.lower(root.get("customerEmail")), like)));
            }
            return cb.and(predicates.toArray(new jakarta.persistence.criteria.Predicate[0]));
        };
    }

    @Transactional
    public OrderDto updateStatus(Long orderId, String rawStatus) {
        return updateStatus(orderId, rawStatus, null);
    }

    @Transactional
    public OrderDto updateStatus(Long orderId, String rawStatus, String note) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Commande introuvable"));
        OrderStatus next = parseStatus(rawStatus);
        if (order.getStatus() == OrderStatus.CANCELLED) {
            throw new ApiException(HttpStatus.CONFLICT, "Cette commande a été annulée");
        }
        if (note != null && !note.isBlank()) {
            appendAdminNote(order, next.name() + " : " + note.trim());
        }
        if (next == OrderStatus.CANCELLED) {
            return cancelInternal(order, true);
        }
        order.setStatus(next);
        orderRepository.save(order);
        addHistory(order, next);
        notify(order, next);
        mailService.sendHtml(order.getCustomerEmail(), "Votre commande " + order.getReference() + " évolue",
                MailTemplates.statusChanged(order, next));
        return toDto(order);
    }

    private static void appendAdminNote(Order order, String line) {
        String stamp = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm")
                .withZone(ZoneOffset.UTC).format(Instant.now());
        String entry = "[" + stamp + "] " + line;
        order.setAdminNotes(order.getAdminNotes() == null || order.getAdminNotes().isBlank()
                ? entry
                : order.getAdminNotes() + "\n" + entry);
    }

    @Transactional
    public OrderDto cancel(User user, Long orderId) {
        Order order = orderRepository.findByIdAndUserId(orderId, user.getId())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Commande introuvable"));
        return cancelInternal(order, false);
    }

    private OrderDto cancelInternal(Order order, boolean includeAdminNotes) {
        if (!order.getStatus().cancellable()) {
            throw new ApiException(HttpStatus.CONFLICT, "La commande ne peut plus être annulée");
        }
        for (OrderItem item : order.getItems()) {
            if (item.getVariantId() != null) {
                productVariantRepository.findById(item.getVariantId()).ifPresent(variant -> {
                    variant.setStock(variant.getStock() + item.getQuantity());
                    stockAuditService.record(item.getProductId(), variant.getId(), item.getQuantity(),
                            variant.getStock(), "ORDER_CANCELLED");
                });
            } else {
                productRepository.findById(item.getProductId()).ifPresent(product -> {
                    product.setStock(product.getStock() + item.getQuantity());
                    stockAuditService.record(product.getId(), null, item.getQuantity(),
                            product.getStock(), "ORDER_CANCELLED");
                });
            }
        }
        userRepository.findById(order.getUserId()).ifPresent(customer -> {
            customer.setLoyaltyPoints(Math.max(0, customer.getLoyaltyPoints() - order.getLoyaltyPointsEarned()));
            customer.setLoyaltyTier(tierFor(customer.getLoyaltyPoints()));
            userRepository.save(customer);
        });
        order.setStatus(OrderStatus.CANCELLED);
        orderRepository.save(order);
        addHistory(order, OrderStatus.CANCELLED);
        notify(order, OrderStatus.CANCELLED);
        mailService.sendHtml(order.getCustomerEmail(), "Votre commande " + order.getReference() + " est annulée",
                MailTemplates.statusChanged(order, OrderStatus.CANCELLED));
        return toDto(order, includeAdminNotes);
    }

    @Transactional(readOnly = true)
    public List<ReorderItem> reorder(User user, Long orderId) {
        Order order = orderRepository.findByIdAndUserId(orderId, user.getId())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Commande introuvable"));
        List<ReorderItem> items = new ArrayList<>();
        for (OrderItem item : order.getItems()) {
            Product product = productRepository.findById(item.getProductId()).orElse(null);
            if (product == null) {
                continue;
            }
            int stock = product.getStock();
            if (item.getVariantId() != null) {
                stock = productVariantRepository.findById(item.getVariantId()).map(ProductVariant::getStock).orElse(0);
            }
            items.add(new ReorderItem(product.getId(), item.getVariantId(), product.getName(),
                    item.getProductSize(), item.getQuantity(), item.getUnitPrice(), stock));
        }
        return items;
    }

    @Transactional(readOnly = true)
    public List<ReorderItem> essentials(User user) {
        List<Object[]> rows = orderRepository.findFrequentProducts(user.getId());
        List<ReorderItem> items = new ArrayList<>();
        for (Object[] row : rows) {
            Long productId = ((Number) row[0]).longValue();
            Product product = productRepository.findById(productId).orElse(null);
            if (product == null) {
                continue;
            }
            items.add(new ReorderItem(product.getId(), null, product.getName(), "",
                    1, product.getPrice(), product.getStock()));
            if (items.size() == 8) {
                break;
            }
        }
        return items;
    }

    @Transactional(readOnly = true)
    public byte[] invoice(User user, Long orderId) {
        Order order = orderRepository.findByIdAndUserId(orderId, user.getId())
                .orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "Commande introuvable"));
        return invoiceService.invoice(order);
    }

    private void addHistory(Order order, OrderStatus status) {
        OrderStatusHistory history = new OrderStatusHistory();
        history.setOrderId(order.getId());
        history.setStatus(status);
        history.setChangedAt(Instant.now());
        historyRepository.save(history);
    }

    private void notify(Order order, OrderStatus status) {
        Notification notification = new Notification();
        notification.setUserId(order.getUserId());
        notification.setOrderId(order.getId());
        notification.setType("ORDER_STATUS");
        notification.setStatus(status.name());
        notification.setReference(order.getReference());
        notification.setCreatedAt(Instant.now());
        notificationRepository.save(notification);
    }

    private static String tierFor(int points) {
        if (points >= 800) return "GOLD";
        if (points >= 300) return "SILVER";
        return "BRONZE";
    }

    private static String reference(Order order) {
        int year = order.getCreatedAt().atZone(ZoneOffset.UTC).getYear();
        return String.format("PB-%d%03d", year, order.getId());
    }

    private static PaymentMethod parsePaymentMethod(String raw) {
        try { return PaymentMethod.valueOf(raw.trim().toUpperCase(Locale.ROOT)); }
        catch (IllegalArgumentException ex) { throw new ApiException(HttpStatus.BAD_REQUEST, "Mode de paiement invalide"); }
    }

    private static OrderStatus parseStatus(String raw) {
        try { return OrderStatus.valueOf(raw.trim().toUpperCase(Locale.ROOT)); }
        catch (IllegalArgumentException ex) { throw new ApiException(HttpStatus.BAD_REQUEST, "Statut de commande invalide"); }
    }

    private static String normalizeDeliveryOption(String raw) {
        if (raw == null || raw.isBlank()) return "STANDARD";
        String v = raw.trim().toUpperCase(Locale.ROOT);
        return switch (v) { case "STANDARD", "EXPRESS", "PICKUP" -> v; default -> "STANDARD"; };
    }

    private OrderDto toDto(Order order) {
        return toDto(order, true);
    }

    /**
     * Customer-facing responses never include the internal admin notes; only
     * the admin endpoints pass {@code true}.
     */
    private OrderDto toDto(Order order, boolean includeAdminNotes) {
        List<OrderItemDto> items = order.getItems().stream()
                .map(item -> new OrderItemDto(
                        item.getProductId(), item.getVariantId(), item.getProductName(), item.getProductSize(),
                        item.getQuantity(), item.getUnitPrice(),
                        item.getUnitPrice().multiply(BigDecimal.valueOf(item.getQuantity()))))
                .toList();
        List<HistoryDto> history = historyRepository.findByOrderIdOrderByChangedAtAsc(order.getId()).stream()
                .map(entry -> new HistoryDto(entry.getStatus().name(), entry.getChangedAt()))
                .toList();
        ShippingDto shipping = order.isPickup() ? null : new ShippingDto(order.getShippingLabel(), order.getShippingStreet(), order.getShippingCity(), order.getShippingPhone());
        return new OrderDto(
                order.getId(), order.getReference(), order.getCreatedAt(), order.getStatus().name(), order.getStatus().step(),
                order.isPickup(), order.getPaymentMethod().name(), order.getDeliveryOption(),
                order.getSubtotal(), order.getDiscount(), order.getDelivery(), order.getVatAmount(), order.getVatRate(), order.getTotal(),
                order.getPromoCode(), shipping, order.getCustomerName(), order.getCustomerEmail(),
                order.getOrderNotes(), order.getLoyaltyPointsEarned(), items,
                history, order.getStatus().cancellable(), order.getPickupPointName(),
                includeAdminNotes ? order.getAdminNotes() : null);
    }
}
