package com.example.projektplaner.controllertest;

import com.example.projektplaner.controller.UserController;
import com.example.projektplaner.dto.UserDto;
import com.example.projektplaner.service.UserService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.beans.factory.annotation.Autowired;
import org.hamcrest.Matchers;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.FilterType;
import jakarta.persistence.EntityNotFoundException;

import java.util.List;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.when;
import static org.mockito.Mockito.doThrow;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/**
 * Testklasse für {@link UserController}, die das Verhalten der REST-Endpunkte
 * mit Hilfe von MockMvc und einem gemockten UserService testet.
 * Security-Filter werden explizit ausgeschlossen.
 */
@WebMvcTest(controllers = UserController.class, excludeFilters = {
    @ComponentScan.Filter(type = FilterType.ASSIGNABLE_TYPE, classes = com.example.projektplaner.security.JwtFilter.class)
})
@Import(UserControllerTest.MockConfig.class)
@AutoConfigureMockMvc(addFilters = false)
public class UserControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private UserService userService; // Wird durch MockConfig gemockt

    @Autowired
    private ObjectMapper objectMapper;

    private UserDto sampleUser;

    @BeforeEach
    void setUp() {
        sampleUser = new UserDto();
        sampleUser.setId(1L);
        sampleUser.setVorname("Max");
        sampleUser.setNachname("Mustermann");
        sampleUser.setEmail("max@example.com");
    }

    @TestConfiguration
    static class MockConfig {
        @Bean
        public UserService userService() {
            return Mockito.mock(UserService.class);
        }
    }

    /**
     * Test für den GET-Endpunkt /api/users
     * Erwartet eine Liste mit einem Element.
     */
    @Test
    @DisplayName("GET /api/users gibt Liste mit einem User zurück")
    void testGetAllUsers() throws Exception {
        when(userService.getAllUsers()).thenReturn(List.of(sampleUser));

        mockMvc.perform(get("/api/users"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", Matchers.hasSize(1)))
                .andExpect(jsonPath("$[0].vorname").value("Max"));
    }

    /**
     * Test für den GET-Endpunkt /api/users/{id}
     * Erwartet Rückgabe eines konkreten UserDto.
     */
    @Test
    @DisplayName("GET /api/users/{id} gibt spezifisches UserDto zurück")
    void testGetUserById() throws Exception {
        when(userService.getUserById(1L)).thenReturn(sampleUser);

        mockMvc.perform(get("/api/users/1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.vorname").value("Max"));
    }

    /**
     * Testet, dass GET /api/users/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("GET /api/users/{id} gibt 404 bei nicht existierender ID zurück")
    void testGetUserById_notFound() throws Exception {
        when(userService.getUserById(999L)).thenThrow(new jakarta.persistence.EntityNotFoundException("User nicht gefunden"));
        mockMvc.perform(get("/api/users/999"))
                .andExpect(status().isNotFound());
    }

    /**
     * Test für den POST-Endpunkt /api/users
     * Erwartet erfolgreiche Erstellung und Rückgabe des Objekts.
     */
    @Test
    @DisplayName("POST /api/users erstellt neuen User und gibt ihn zurück")
    void testCreateUser() throws Exception {
        when(userService.createUser(any(UserDto.class))).thenReturn(sampleUser);

        mockMvc.perform(post("/api/users")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(sampleUser)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.vorname").value("Max"));
    }

    /**
     * Testet, dass POST /api/users mit ungültigen Daten (fehlende Pflichtfelder) einen 400-Status zurückgibt.
     */
    @Test
    @DisplayName("POST /api/users gibt 400 bei ungültigen Daten zurück")
    void testCreateUser_invalidData() throws Exception {
        UserDto invalidUser = new UserDto(); // kein Vorname, kein Nachname, keine Email
        mockMvc.perform(post("/api/users")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(invalidUser)))
                .andExpect(status().isBadRequest());
    }

    /**
     * Test für den DELETE-Endpunkt /api/users/{id}
     * Erwartet Status 200 OK bei erfolgreichem Löschen.
     */
    @Test
    @DisplayName("DELETE /api/users/{id} löscht User ohne Fehler")
    void testDeleteUser() throws Exception {
        doNothing().when(userService).deleteUser(1L);

        mockMvc.perform(delete("/api/users/1"))
                .andExpect(status().isOk());
    }

    /**
     * Testet, dass DELETE /api/users/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("DELETE /api/users/{id} gibt 404 bei nicht existierender ID zurück")
    void testDeleteUser_notFound() throws Exception {
        doThrow(new jakarta.persistence.EntityNotFoundException("User nicht gefunden")).when(userService).deleteUser(999L);
        mockMvc.perform(delete("/api/users/999"))
                .andExpect(status().isNotFound());
    }
} 