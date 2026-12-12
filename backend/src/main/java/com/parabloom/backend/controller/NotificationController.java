package com.parabloom.backend.controller;

import com.parabloom.backend.dto.OrderDtos.NotificationDto;
import com.parabloom.backend.model.Notification;
import com.parabloom.backend.repository.NotificationRepository;
import com.parabloom.backend.security.CurrentUser;
import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/notifications")
public class NotificationController {

    private final CurrentUser currentUser;
    private final NotificationRepository notificationRepository;

    public NotificationController(CurrentUser currentUser, NotificationRepository notificationRepository) {
        this.currentUser = currentUser;
        this.notificationRepository = notificationRepository;
    }

    @GetMapping
    public List<NotificationDto> list() {
        return notificationRepository.findByUserIdOrderByCreatedAtDesc(currentUser.get().getId()).stream()
                .map(NotificationController::toDto)
                .toList();
    }

    @GetMapping("/count")
    public long unreadCount() {
        return notificationRepository.countByUserIdAndReadAtIsNull(currentUser.get().getId());
    }

    @PostMapping("/read")
    public long markAllRead() {
        notificationRepository.markAllRead(currentUser.get().getId(), java.time.Instant.now());
        return 0;
    }

    private static NotificationDto toDto(Notification notification) {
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
