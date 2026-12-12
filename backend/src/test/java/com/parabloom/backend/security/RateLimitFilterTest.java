package com.parabloom.backend.security;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockFilterChain;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

class RateLimitFilterTest {

    @Test
    void rejectsRequestsOverTheLimitWithFrenchMessage() throws Exception {
        RateLimitFilter filter = new RateLimitFilter(1);
        String ip = UUID.randomUUID().toString();

        MockHttpServletResponse first = new MockHttpServletResponse();
        filter.doFilter(request(ip), first, new MockFilterChain());
        assertThat(first.getStatus()).isEqualTo(200);

        MockHttpServletResponse second = new MockHttpServletResponse();
        filter.doFilter(request(ip), second, new MockFilterChain());
        assertThat(second.getStatus()).isEqualTo(429);
        assertThat(second.getContentAsString())
                .isEqualTo("{\"error\":\"Trop de tentatives, réessayez dans une minute\"}");
    }

    @Test
    void ignoresNonCredentialRoutes() throws Exception {
        RateLimitFilter filter = new RateLimitFilter(1);
        String ip = UUID.randomUUID().toString();

        MockHttpServletResponse first = new MockHttpServletResponse();
        filter.doFilter(request("/api/products", ip), first, new MockFilterChain());
        MockHttpServletResponse second = new MockHttpServletResponse();
        filter.doFilter(request("/api/products", ip), second, new MockFilterChain());

        assertThat(first.getStatus()).isEqualTo(200);
        assertThat(second.getStatus()).isEqualTo(200);
    }

    private static MockHttpServletRequest request(String ip) {
        return request("/api/auth/login", ip);
    }

    private static MockHttpServletRequest request(String path, String ip) {
        MockHttpServletRequest request = new MockHttpServletRequest("POST", path);
        request.setRequestURI(path);
        request.setRemoteAddr(ip);
        return request;
    }
}
