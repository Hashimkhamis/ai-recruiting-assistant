package com.example.projektplaner.controllertest;

import com.example.projektplaner.controller.SubtaskController;
import com.example.projektplaner.dto.SubtaskDto;
import com.example.projektplaner.service.SubtaskService;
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

import java.util.List;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.when;
import static org.mockito.Mockito.doThrow;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/**
 * Testklasse für {@link SubtaskController}, die das Verhalten der REST-Endpunkte
 * mit Hilfe von MockMvc und einem gemockten SubtaskService testet.
 * Security-Filter werden explizit ausgeschlossen.
 */
@WebMvcTest(controllers = SubtaskController.class, excludeFilters = {
    @ComponentScan.Filter(type = FilterType.ASSIGNABLE_TYPE, classes = com.example.projektplaner.security.JwtFilter.class)
})
@Import(SubtaskControllerTest.MockConfig.class)
@AutoConfigureMockMvc(addFilters = false)
public class SubtaskControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private SubtaskService subtaskService; // Wird durch MockConfig gemockt

    @Autowired
    private ObjectMapper objectMapper;

    private SubtaskDto sampleSubtask;

    @BeforeEach
    void setUp() {
        sampleSubtask = new SubtaskDto();
        sampleSubtask.setId(1L);
        sampleSubtask.setTitle("Test Subtask");
        sampleSubtask.setDescription("Beschreibung");
        sampleSubtask.setStatus("TODO");
    }

    @TestConfiguration
    static class MockConfig {
        @Bean
        public SubtaskService subtaskService() {
            return Mockito.mock(SubtaskService.class);
        }
    }

    /**
     * Test für den GET-Endpunkt /api/subtasks
     * Erwartet eine Liste mit einem Element.
     */
    @Test
    @DisplayName("GET /api/subtasks gibt Liste mit einer Subtask zurück")
    void testGetAllSubtasks() throws Exception {
        when(subtaskService.getAllSubtasks()).thenReturn(List.of(sampleSubtask));

        mockMvc.perform(get("/api/subtasks"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", Matchers.hasSize(1)))
                .andExpect(jsonPath("$[0].title").value("Test Subtask"));
    }

    /**
     * Test für den GET-Endpunkt /api/subtasks/{id}
     * Erwartet Rückgabe eines konkreten SubtaskDto.
     */
    @Test
    @DisplayName("GET /api/subtasks/{id} gibt spezifisches SubtaskDto zurück")
    void testGetSubtaskById() throws Exception {
        when(subtaskService.getSubtaskById(1L)).thenReturn(sampleSubtask);

        mockMvc.perform(get("/api/subtasks/1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Test Subtask"));
    }

    /**
     * Testet, dass GET /api/subtasks/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("GET /api/subtasks/{id} gibt 404 bei nicht existierender ID zurück")
    void testGetSubtaskById_notFound() throws Exception {
        when(subtaskService.getSubtaskById(999L)).thenReturn(null);
        mockMvc.perform(get("/api/subtasks/999"))
                .andExpect(status().isNotFound());
    }

    /**
     * Test für den POST-Endpunkt /api/subtasks
     * Erwartet erfolgreiche Erstellung und Rückgabe des Objekts.
     */
    @Test
    @DisplayName("POST /api/subtasks erstellt neue Subtask und gibt sie zurück")
    void testCreateSubtask() throws Exception {
        when(subtaskService.createSubtask(any(SubtaskDto.class))).thenReturn(sampleSubtask);

        mockMvc.perform(post("/api/subtasks")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(sampleSubtask)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Test Subtask"));
    }

    /**
     * Testet, dass POST /api/subtasks mit ungültigen Daten (fehlende Pflichtfelder) einen 400-Status zurückgibt.
     */
    @Test
    @DisplayName("POST /api/subtasks gibt 400 bei ungültigen Daten zurück")
    void testCreateSubtask_invalidData() throws Exception {
        SubtaskDto invalidSubtask = new SubtaskDto(); // kein Titel, keine Beschreibung, kein Status
        mockMvc.perform(post("/api/subtasks")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(invalidSubtask)))
                .andExpect(status().isBadRequest());
    }

    /**
     * Test für den DELETE-Endpunkt /api/subtasks/{id}
     * Erwartet Status 200 OK bei erfolgreichem Löschen.
     */
    @Test
    @DisplayName("DELETE /api/subtasks/{id} löscht Subtask ohne Fehler")
    void testDeleteSubtask() throws Exception {
        doNothing().when(subtaskService).deleteSubtask(1L);

        mockMvc.perform(delete("/api/subtasks/1"))
                .andExpect(status().isOk());
    }

    /**
     * Testet, dass DELETE /api/subtasks/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("DELETE /api/subtasks/{id} gibt 404 bei nicht existierender ID zurück")
    void testDeleteSubtask_notFound() throws Exception {
        doThrow(new RuntimeException("Subtask nicht gefunden")).when(subtaskService).deleteSubtask(999L);
        mockMvc.perform(delete("/api/subtasks/999"))
                .andExpect(status().isNotFound());
    }
} 