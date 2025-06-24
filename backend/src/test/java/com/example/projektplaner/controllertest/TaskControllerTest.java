package com.example.projektplaner.controllertest;

import com.example.projektplaner.controller.TaskController;
import com.example.projektplaner.dto.TaskDto;
import com.example.projektplaner.exception.CustomExceptions.ResourceNotFoundException;
import com.example.projektplaner.service.TaskService;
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
import com.example.projektplaner.repository.SubtaskRepository;

import java.time.LocalDate;
import java.util.List;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.when;
import static org.mockito.Mockito.doThrow;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/**
 * Testklasse für {@link TaskController}, die das Verhalten der REST-Endpunkte
 * mit Hilfe von MockMvc und einem gemockten TaskService testet.
 * Security-Filter werden explizit ausgeschlossen.
 */
@WebMvcTest(controllers = TaskController.class, excludeFilters = {
    @ComponentScan.Filter(type = FilterType.ASSIGNABLE_TYPE, classes = com.example.projektplaner.security.JwtFilter.class)
})
@Import(TaskControllerTest.MockConfig.class)
@AutoConfigureMockMvc(addFilters = false)
public class TaskControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private TaskService taskService; // Wird durch MockConfig gemockt

    @Autowired
    private ObjectMapper objectMapper;

    private TaskDto sampleTask;

    @BeforeEach
    void setUp() {
        sampleTask = new TaskDto();
        sampleTask.setId(1L);
        sampleTask.setTitle("Test Task");
        sampleTask.setDescription("Beschreibung");
        sampleTask.setDueDate(LocalDate.of(2025, 6, 1));
        sampleTask.setStatus("TODO");
        sampleTask.setPriority("HIGH");
    }

    @TestConfiguration
    static class MockConfig {
        @Bean
        public TaskService taskService() {
            return Mockito.mock(TaskService.class);
        }
        @Bean
        public SubtaskRepository subtaskRepository() {
            return Mockito.mock(SubtaskRepository.class);
        }
    }

    /**
     * Test für den GET-Endpunkt /api/tasks
     * Erwartet eine Liste mit einem Element.
     */
    @Test
    @DisplayName("GET /api/tasks gibt Liste mit einer Task zurück")
    void testGetAllTasks() throws Exception {
        when(taskService.getAllTasks()).thenReturn(List.of(sampleTask));

        mockMvc.perform(get("/api/tasks"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", Matchers.hasSize(1)))
                .andExpect(jsonPath("$[0].title").value("Test Task"));
    }

    /**
     * Test für den GET-Endpunkt /api/tasks/{id}
     * Erwartet Rückgabe eines konkreten TaskDto.
     */
    @Test
    @DisplayName("GET /api/tasks/{id} gibt spezifisches TaskDto zurück")
    void testGetTaskById() throws Exception {
        when(taskService.getTaskById(1L)).thenReturn(sampleTask);

        mockMvc.perform(get("/api/tasks/1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Test Task"));
    }

    /**
     * Testet, dass GET /api/tasks/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("GET /api/tasks/{id} gibt 404 bei nicht existierender ID zurück")
    void testGetTaskById_notFound() throws Exception {
        when(taskService.getTaskById(999L)).thenReturn(null);
        mockMvc.perform(get("/api/tasks/999"))
                .andExpect(status().isNotFound());
    }

    /**
     * Test für den POST-Endpunkt /api/tasks
     * Erwartet erfolgreiche Erstellung und Rückgabe des Objekts.
     */
    @Test
    @DisplayName("POST /api/tasks erstellt neue Task und gibt sie zurück")
    void testCreateTask() throws Exception {
        when(taskService.createTask(any(TaskDto.class))).thenReturn(sampleTask);

        mockMvc.perform(post("/api/tasks")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(sampleTask)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Test Task"));
    }

    /**
     * Testet, dass POST /api/tasks mit ungültigen Daten (fehlende Pflichtfelder) einen 400-Status zurückgibt.
     */
    @Test
    @DisplayName("POST /api/tasks gibt 400 bei ungültigen Daten zurück")
    void testCreateTask_invalidData() throws Exception {
        TaskDto invalidTask = new TaskDto(); // kein Titel, keine Beschreibung, kein Status
        mockMvc.perform(post("/api/tasks")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(invalidTask)))
                .andExpect(status().isBadRequest());
    }

    /**
     * Test für den DELETE-Endpunkt /api/tasks/{id}
     * Erwartet Status 200 OK bei erfolgreichem Löschen.
     */
    @Test
    @DisplayName("DELETE /api/tasks/{id} löscht Task ohne Fehler")
    void testDeleteTask() throws Exception {
        doNothing().when(taskService).deleteTask(1L);

        mockMvc.perform(delete("/api/tasks/1"))
                .andExpect(status().isOk());
    }

    /**
     * Testet, dass DELETE /api/tasks/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("DELETE /api/tasks/{id} gibt 404 bei nicht existierender ID zurück")
    void testDeleteTask_notFound() throws Exception {
        doThrow(new ResourceNotFoundException("Task mit ID 999 nicht gefunden")).when(taskService).deleteTask(999L);
        mockMvc.perform(delete("/api/tasks/999"))
                .andExpect(status().isNotFound());
    }

    /**
     * Test für den PUT-Endpunkt /api/tasks/{id}
     * Erwartet erfolgreiche Aktualisierung und Rückgabe des Objekts.
     */
    @Test
    @DisplayName("PUT /api/tasks/{id} aktualisiert Task und gibt sie zurück")
    void testUpdateTask() throws Exception {
        when(taskService.updateTask(Mockito.eq(1L), any(TaskDto.class))).thenReturn(sampleTask);

        mockMvc.perform(put("/api/tasks/1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(sampleTask)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Test Task"));
    }
} 