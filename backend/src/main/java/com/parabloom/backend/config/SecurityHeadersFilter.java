package com.parabloom.backend.config;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

/** Adds security headers and public cache headers for static catalogue data. */
@Component
public class SecurityHeadersFilter extends OncePerRequestFilter {

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.setHeader("X-Frame-Options", "DENY");
        response.setHeader("Referrer-Policy", "strict-origin-when-cross-origin");
        // geolocation=(self) lets the Flutter web checkout use the browser
        // location prompt; camera and microphone stay disabled.
        response.setHeader("Permissions-Policy", "camera=(), microphone=(), geolocation=(self)");
        response.setHeader("X-XSS-Protection", "0");
        if (request.getRequestURI().startsWith("/media/")) {
            response.setHeader("Content-Security-Policy", "default-src 'none'; img-src 'self'; style-src 'unsafe-inline'");
        }
        String path = request.getRequestURI();
        if ("GET".equalsIgnoreCase(request.getMethod())
                && (path.startsWith("/api/products") || path.startsWith("/api/brands")
                || path.startsWith("/api/categories") || path.startsWith("/api/banners")
                || path.startsWith("/api/pickup-points"))) {
            response.setHeader("Cache-Control", "public, max-age=60, must-revalidate");
        }
        chain.doFilter(request, response);
    }
}
