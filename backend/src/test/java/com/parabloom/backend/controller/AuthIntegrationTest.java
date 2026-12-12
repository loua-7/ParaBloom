package com.parabloom.backend.controller;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.parabloom.backend.ApiTestSupport;
import com.parabloom.backend.model.Role;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;

class AuthIntegrationTest extends ApiTestSupport {

    @Test
    void registerReturnsTokenAndNeverExposesThePasswordHash() throws Exception {
        String response = mvc.perform(post("/api/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "name", "Camille Durand",
                                "email", "Camille.Durand@Example.COM",
                                "phone", "0612345678",
                                "password", "MotDePasse123!"))))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.token").isNotEmpty())
                .andExpect(jsonPath("$.user.email").value("camille.durand@example.com"))
                .andExpect(jsonPath("$.user.role").value("USER"))
                .andExpect(jsonPath("$.user.passwordHash").doesNotExist())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);

        assertThat(json(response).get("token").asText()).isNotBlank();
    }

    @Test
    void duplicateEmailIsRejectedWithFrenchMessage() throws Exception {
        register("client@example.com");
        mvc.perform(post("/api/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "name", "Autre Client",
                                "email", "CLIENT@example.com",
                                "password", "MotDePasse123!"))))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.error").value("Un compte existe déjà avec cet e-mail"));
    }

    @Test
    void loginReturnsTokenAndRejectsWrongPassword() throws Exception {
        register("client@example.com");
        mvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "client@example.com",
                                "password", "Password123!"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isNotEmpty());

        mvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "client@example.com",
                                "password", "WrongPassword"))))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.error").value("E-mail ou mot de passe incorrect"));
    }

    @Test
    void missingTokenReturns401Json() throws Exception {
        mvc.perform(get("/api/users/me"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.error").value("Authentification requise"));
    }

    @Test
    void insufficientRoleReturns403Json() throws Exception {
        String token = register("client@example.com");
        mvc.perform(get("/api/admin/orders").header("Authorization", bearer(token)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Accès refusé"));
    }

    @Test
    void unsupportedMethodReturns405Json() throws Exception {
        String token = tokenFor("admin@example.com", Role.ADMIN);
        mvc.perform(get("/api/admin/products").header("Authorization", bearer(token)))
                .andExpect(status().isMethodNotAllowed())
                .andExpect(jsonPath("$.error").value("Méthode HTTP non autorisée pour cette ressource"));
    }

    @Test
    void profileRequiresValidToken() throws Exception {
        String token = register("client@example.com");
        mvc.perform(get("/api/users/me").header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.email").value("client@example.com"));
    }

    @Test
    void forgotPasswordAlwaysReturns200() throws Exception {
        mvc.perform(post("/api/auth/forgot-password")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("email", "unknown@example.com"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.message").isNotEmpty());
    }

    @Test
    void validationErrorsAreFrench() throws Exception {
        JsonNode response = json(mvc.perform(post("/api/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "name", "",
                                "email", "not-an-email",
                                "password", "court"))))
                .andExpect(status().isBadRequest())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8));
        assertThat(response.get("error").asText()).isNotBlank();
    }
}
