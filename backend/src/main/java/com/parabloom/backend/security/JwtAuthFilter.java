package com.parabloom.backend.security;

import com.parabloom.backend.model.User;
import com.parabloom.backend.repository.UserRepository;
import io.jsonwebtoken.JwtException;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import org.springframework.http.HttpHeaders;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.web.filter.OncePerRequestFilter;

/**
 * Stateless JWT authentication. This filter is instantiated by
 * {@code SecurityConfig} (not a @Component) so Spring Boot does not register it
 * a second time as a servlet filter.
 */
public class JwtAuthFilter extends OncePerRequestFilter {

    private final JwtService jwtService;
    private final UserRepository userRepository;

    public JwtAuthFilter(JwtService jwtService, UserRepository userRepository) {
        this.jwtService = jwtService;
        this.userRepository = userRepository;
    }

    @Override
    protected void doFilterInternal(
            HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {

        String header = request.getHeader(HttpHeaders.AUTHORIZATION);
        String token = header != null && header.startsWith("Bearer ") ? header.substring(7).trim() : null;
        // Browsers cannot attach an Authorization header to a plain download
        // link, so invoice and export links may pass the same short-lived JWT
        // as `access_token`. The header always wins when both are present.
        if (token == null || token.isEmpty()) {
            String queryToken = request.getParameter("access_token");
            token = queryToken == null ? null : queryToken.trim();
        }
        if (token != null
                && !token.isEmpty()
                && SecurityContextHolder.getContext().getAuthentication() == null) {
            try {
                String email = jwtService.subject(token);
                userRepository.findByEmailIgnoreCase(email)
                        .filter(User::isActive)
                        .ifPresent(user -> {
                            var authorities = List.of(
                                    new SimpleGrantedAuthority("ROLE_" + user.getRole().name()));
                            var authentication = new UsernamePasswordAuthenticationToken(
                                    user.getEmail(), null, authorities);
                            authentication.setDetails(
                                    new WebAuthenticationDetailsSource().buildDetails(request));
                            SecurityContextHolder.getContext().setAuthentication(authentication);
                        });
            } catch (JwtException | IllegalArgumentException ex) {
                SecurityContextHolder.clearContext();
            }
        }

        filterChain.doFilter(request, response);
    }
}
