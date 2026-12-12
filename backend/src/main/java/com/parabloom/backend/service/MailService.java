package com.parabloom.backend.service;

import com.parabloom.backend.model.Order;
import com.parabloom.backend.model.OrderStatus;
import jakarta.mail.internet.MimeMessage;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

/**
 * Sends transactional HTML e-mails. In development the SMTP host is MailHog,
 * so every message is visible at http://localhost:8025. Failures never break
 * a business transaction: they are only logged.
 */
@Service
public class MailService {

    private static final Logger log = LoggerFactory.getLogger(MailService.class);

    private final JavaMailSender mailSender;
    private final String from;
    private final boolean enabled;
    private final String publicBaseUrl;

    public MailService(
            JavaMailSender mailSender,
            @Value("${app.mail.from:no-reply@parabloom.local}") String from,
            @Value("${app.mail.enabled:true}") boolean enabled,
            @Value("${app.mail.public-url:http://localhost:8080}") String publicBaseUrl) {
        this.mailSender = mailSender;
        this.from = from;
        this.enabled = enabled;
        this.publicBaseUrl = publicBaseUrl;
    }

    public String resetLink(String token) {
        return publicBaseUrl + "/reset-password?token=" + token;
    }

    public void sendHtml(String to, String subject, String html) {
        if (!enabled) {
            log.info("Mail disabled, skipping '{}' to {}", subject, to);
            return;
        }
        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, "UTF-8");
            helper.setFrom(from);
            helper.setTo(to);
            helper.setSubject(subject);
            helper.setText(html, true);
            mailSender.send(message);
            log.info("Mail '{}' sent to {}", subject, to);
        } catch (Exception ex) {
            log.warn("Could not send mail '{}' to {}: {}", subject, to, ex.getMessage());
        }
    }
}
