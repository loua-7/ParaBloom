package com.parabloom.backend.controller;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.parabloom.backend.ApiTestSupport;
import com.parabloom.backend.model.Role;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;

class PasswordRequestIntegrationTest extends ApiTestSupport {

    private String admin() {
        return tokenFor("admin@example.com", Role.ADMIN);
    }

    private void forgot(String email) throws Exception {
        mvc.perform(post("/api/auth/forgot-password")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("email", email))))
                .andExpect(status().isOk());
    }

    private int loginStatus(String email, String password) throws Exception {
        return mvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("email", email, "password", password))))
                .andReturn()
                .getResponse()
                .getStatus();
    }

    private long firstRequestId(String adminToken, String status) throws Exception {
        String response = mvc.perform(get("/api/admin/password-requests?status=" + status)
                        .header("Authorization", bearer(adminToken)))
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);
        return json(response).get("content").get(0).get("id").asLong();
    }

    @Test
    void forgotPasswordShowsUpForAdminWhoSetsANewPassword() throws Exception {
        createUser("client@example.com", Role.USER);
        String admin = admin();

        forgot("client@example.com");
        forgot("client@example.com");

        mvc.perform(get("/api/admin/password-requests").header("Authorization", bearer(admin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].email").value("client@example.com"))
                .andExpect(jsonPath("$.content[0].status").value("PENDING"))
                .andExpect(jsonPath("$.content[0].requestCount").value(2));
        mvc.perform(get("/api/admin/password-requests/pending-count").header("Authorization", bearer(admin)))
                .andExpect(jsonPath("$.count").value(1));

        long id = firstRequestId(admin, "PENDING");
        mvc.perform(post("/api/admin/password-requests/" + id + "/reset")
                        .header("Authorization", bearer(admin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"newPassword\":\"NewPass2026\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.temporaryPassword").value("NewPass2026"))
                .andExpect(jsonPath("$.generated").value(false))
                .andExpect(jsonPath("$.request.status").value("DONE"));

        assertThat(loginStatus("client@example.com", "NewPass2026")).isEqualTo(200);
        assertThat(loginStatus("client@example.com", "Password123!")).isEqualTo(401);

        // a request can only be handled once
        mvc.perform(post("/api/admin/password-requests/" + id + "/reset")
                        .header("Authorization", bearer(admin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{}"))
                .andExpect(status().isConflict());

        mvc.perform(get("/api/admin/password-requests").header("Authorization", bearer(admin)))
                .andExpect(jsonPath("$.totalElements").value(0));
        mvc.perform(get("/api/admin/password-requests?status=DONE").header("Authorization", bearer(admin)))
                .andExpect(jsonPath("$.totalElements").value(1))
                .andExpect(jsonPath("$.content[0].handledBy").value("admin@example.com"));
    }

    @Test
    void generatedTemporaryPasswordWorks() throws Exception {
        createUser("client@example.com", Role.USER);
        String admin = admin();
        forgot("client@example.com");
        long id = firstRequestId(admin, "PENDING");

        String response = mvc.perform(post("/api/admin/password-requests/" + id + "/reset")
                        .header("Authorization", bearer(admin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.generated").value(true))
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);
        String temporary = json(response).get("temporaryPassword").asText();

        assertThat(temporary).hasSize(10).matches(".*[A-Za-z].*").matches(".*\\d.*");
        assertThat(loginStatus("client@example.com", temporary)).isEqualTo(200);
    }

    @Test
    void unknownEmailCreatesNoRequest() throws Exception {
        forgot("nobody@example.com");
        assertThat(passwordResetRequestRepository.count()).isZero();
    }

    @Test
    void weakPasswordIsRejectedAndRequestStaysOpen() throws Exception {
        createUser("client@example.com", Role.USER);
        String admin = admin();
        forgot("client@example.com");
        long id = firstRequestId(admin, "PENDING");

        mvc.perform(post("/api/admin/password-requests/" + id + "/reset")
                        .header("Authorization", bearer(admin))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"newPassword\":\"short\"}"))
                .andExpect(status().isBadRequest());

        mvc.perform(get("/api/admin/password-requests/pending-count").header("Authorization", bearer(admin)))
                .andExpect(jsonPath("$.count").value(1));
    }

    @Test
    void adminCanDismissAndCustomersCannotSeeRequests() throws Exception {
        createUser("client@example.com", Role.USER);
        String admin = admin();
        String customer = tokenFor("other@example.com", Role.USER);
        forgot("client@example.com");
        long id = firstRequestId(admin, "PENDING");

        mvc.perform(get("/api/admin/password-requests").header("Authorization", bearer(customer)))
                .andExpect(status().isForbidden());
        mvc.perform(post("/api/admin/password-requests/" + id + "/reset")
                        .header("Authorization", bearer(customer))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{}"))
                .andExpect(status().isForbidden());

        mvc.perform(post("/api/admin/password-requests/" + id + "/dismiss").header("Authorization", bearer(admin)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("DISMISSED"));
        assertThat(loginStatus("client@example.com", "Password123!")).isEqualTo(200);
    }
}
