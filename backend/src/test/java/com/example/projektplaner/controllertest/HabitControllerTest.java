package com.example.projektplaner.controllertest;

import com.example.projektplaner.controller.HabitController;
import com.example.projektplaner.dto.HabitDto;
import com.example.projektplaner.service.HabitService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.beans.factory.annotation.Autowired;
import org.hamcrest.Matchers;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.FilterType;

import java.util.List;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.when;
import static org.mockito.Mockito.doThrow;
import static org.mockito.ArgumentMatchers.eq;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/**
 * Minimalistische Testklasse für {@link HabitController} ohne Security-Kontext.
 * Testet nur die REST-Endpunkte mit MockMvc und gemocktem HabitService.
 */
@WebMvcTest(controllers = HabitController.class, excludeFilters = {
    @ComponentScan.Filter(type = FilterType.ASSIGNABLE_TYPE, classes = com.example.projektplaner.security.JwtFilter.class)
}) // JwtFilter wird komplett aus dem Test-Kontext ausgeschlossen
@Import(HabitControllerTest.MockConfig.class)
@AutoConfigureMockMvc(addFilters = false) // Keine Security-Filter
public class HabitControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private HabitService habitService; // Wird durch MockConfig gemockt

    @Autowired
    private ObjectMapper objectMapper;

    private HabitDto sampleHabit;

    private final String username = "testuser";
    private final java.security.Principal principal = () -> username;

    /**
     * Initialisiert ein Beispiel-Habit-Objekt vor jedem Testlauf.
     */
    @BeforeEach
    void setUp() {
        sampleHabit = new HabitDto();
        sampleHabit.setId(1L);
        sampleHabit.setTitle("Test Habit");        // Wichtig: Feld heißt "title"
        sampleHabit.setDescription("Beschreibung");
        sampleHabit.setStreak(5);                   // Setze alle Felder, die im DTO existieren
        sampleHabit.setXp(10);
    }

    /**
     * Testkonfiguration zur Bereitstellung gemockter Beans.
     * Hier werden JwtUtil und HabitService als Mocks bereitgestellt,
     * da @MockBean in Spring Boot 3.4 als veraltet gilt.
     */
    @TestConfiguration
    static class MockConfig {
        @Bean
        public HabitService habitService() {
            return Mockito.mock(HabitService.class);  // Mock des Services, sonst NullPointer
        }
    }

    /**
     * Test für den GET-Endpunkt /api/habits
     * Erwartet eine Liste mit einem Element.
     */
    @Test
    @DisplayName("GET /api/habits gibt Liste mit einem Habit zurück")
    void testGetAllHabits() throws Exception {
        when(habitService.getAllHabitsForUser(username)).thenReturn(List.of(sampleHabit));

        mockMvc.perform(get("/api/habits").principal(principal))
                .andExpect(status().isOk())
                // Prüfe, dass ein Array mit genau einem Element zurückkommt
                .andExpect(jsonPath("$", Matchers.hasSize(1)))
                .andExpect(jsonPath("$[0].title").value("Test Habit"))
                .andExpect(jsonPath("$[0].streak").value(5))
                .andExpect(jsonPath("$[0].xp").value(10));
    }

    /**
     * Test für den GET-Endpunkt /api/habits/{id}
     * Erwartet Rückgabe eines konkreten HabitDto.
     */
    @Test
    @DisplayName("GET /api/habits/{id} gibt spezifisches HabitDto zurück")
    void testGetHabitById() throws Exception {
        when(habitService.getHabitById(1L, username)).thenReturn(sampleHabit);

        mockMvc.perform(get("/api/habits/1").principal(principal))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Test Habit"))
                .andExpect(jsonPath("$.streak").value(5))
                .andExpect(jsonPath("$.xp").value(10));
    }

    /**
     * Testet, dass GET /api/habits/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("GET /api/habits/{id} gibt 404 bei nicht existierender ID zurück")
    void testGetHabitById_notFound() throws Exception {
        when(habitService.getHabitById(999L, username)).thenThrow(new RuntimeException("Habit nicht gefunden"));
        mockMvc.perform(get("/api/habits/999").principal(principal))
                .andExpect(status().isNotFound());
    }

    /**
     * Test für den POST-Endpunkt /api/habits
     * Erwartet erfolgreiche Erstellung und Rückgabe des Objekts.
     */
    @Test
    @DisplayName("POST /api/habits erstellt neues Habit und gibt es zurück")
    void testCreateHabit() throws Exception {
        when(habitService.createHabit(any(HabitDto.class), eq(username))).thenReturn(sampleHabit);

        mockMvc.perform(post("/api/habits")
                        .principal(principal)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(sampleHabit)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.title").value("Test Habit"))
                .andExpect(jsonPath("$.streak").value(5))
                .andExpect(jsonPath("$.xp").value(10));
    }

    /**
     * Testet, dass POST /api/habits mit ungültigen Daten (fehlende Pflichtfelder) einen 400-Status zurückgibt.
     */
    @Test
    @DisplayName("POST /api/habits gibt 400 bei ungültigen Daten zurück")
    void testCreateHabit_invalidData() throws Exception {
        HabitDto invalidHabit = new HabitDto();
        mockMvc.perform(post("/api/habits")
                        .principal(principal)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(invalidHabit)))
                .andExpect(status().isBadRequest());
    }

    /**
     * Test für den DELETE-Endpunkt /api/habits/{id}
     * Erwartet Status 200 OK bei erfolgreichem Löschen.
     */
    @Test
    @DisplayName("DELETE /api/habits/{id} löscht Habit ohne Fehler")
    void testDeleteHabit() throws Exception {
        doNothing().when(habitService).deleteHabit(1L, username);

        mockMvc.perform(delete("/api/habits/1").principal(principal))
                .andExpect(status().isOk());
    }

    /**
     * Testet, dass DELETE /api/habits/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("DELETE /api/habits/{id} gibt 404 bei nicht existierender ID zurück")
    void testDeleteHabit_notFound() throws Exception {
        doThrow(new RuntimeException("Habit nicht gefunden")).when(habitService).deleteHabit(999L, username);
        mockMvc.perform(delete("/api/habits/999").principal(principal))
                .andExpect(status().isNotFound());
    }
}

