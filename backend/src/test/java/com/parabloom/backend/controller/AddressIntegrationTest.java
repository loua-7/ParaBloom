package com.parabloom.backend.controller;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.parabloom.backend.ApiTestSupport;
import java.util.LinkedHashMap;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;

class AddressIntegrationTest extends ApiTestSupport {

    private Map<String, Object> addressBody(Double latitude, Double longitude) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("label", "Maison");
        body.put("street", "12 rue des Lilas");
        body.put("city", "Lyon");
        body.put("phone", "0612345678");
        body.put("latitude", latitude);
        body.put("longitude", longitude);
        return body;
    }

    private String toJson(Object value) throws Exception {
        return objectMapper.writeValueAsString(value);
    }

    @Test
    void storesOptionalCoordinatesAndReturnsThem() throws Exception {
        String token = register("geo@example.com");

        String response = mvc.perform(post("/api/addresses")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(toJson(addressBody(48.8566, 2.3522))))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.latitude").value(48.8566))
                .andExpect(jsonPath("$.longitude").value(2.3522))
                .andReturn()
                .getResponse()
                .getContentAsString();

        long id = objectMapper.readTree(response).get("id").asLong();

        mvc.perform(get("/api/addresses/" + id).header("Authorization", bearer(token)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.latitude").value(48.8566))
                .andExpect(jsonPath("$.longitude").value(2.3522));
    }

    @Test
    void keepsCoordinatesOptional() throws Exception {
        String token = register("nogeo@example.com");

        mvc.perform(post("/api/addresses")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(toJson(addressBody(null, null))))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.latitude").doesNotExist())
                .andExpect(jsonPath("$.longitude").doesNotExist());
    }

    @Test
    void rejectsOutOfRangeCoordinates() throws Exception {
        String token = register("badgeo@example.com");

        mvc.perform(post("/api/addresses")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(toJson(addressBody(91.0, 2.3522))))
                .andExpect(status().isBadRequest());

        mvc.perform(post("/api/addresses")
                        .header("Authorization", bearer(token))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(toJson(addressBody(48.8566, -181.0))))
                .andExpect(status().isBadRequest());

        org.assertj.core.api.Assertions.assertThat(addressRepository.findAll()).isEmpty();
    }
}
