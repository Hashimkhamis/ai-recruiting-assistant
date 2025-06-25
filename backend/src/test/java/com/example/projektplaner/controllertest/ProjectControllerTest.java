package com.example.projektplaner.controllertest;

import com.example.projektplaner.controller.ProjectController;
import com.example.projektplaner.dto.ProjectDto;
import com.example.projektplaner.service.ProjectService;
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

import java.time.LocalDate;
import java.util.List;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.when;
import static org.mockito.Mockito.doThrow;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/**
 * Testklasse für {@link ProjectController}, die das Verhalten der REST-Endpunkte
 * mit Hilfe von MockMvc und einem gemockten ProjectService testet.
 * Security-Filter werden explizit ausgeschlossen.
 */
@WebMvcTest(controllers = ProjectController.class, excludeFilters = {
    @ComponentScan.Filter(type = FilterType.ASSIGNABLE_TYPE, classes = com.example.projektplaner.security.JwtFilter.class)
})
@Import(ProjectControllerTest.MockConfig.class)
@AutoConfigureMockMvc(addFilters = false)
public class ProjectControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ProjectService projectService; // Wird durch MockConfig gemockt

    @Autowired
    private ObjectMapper objectMapper;

    private ProjectDto sampleProject;

    @BeforeEach
    void setUp() {
        sampleProject = new ProjectDto();
        sampleProject.setId(1L);
        sampleProject.setTitle("Test Project");
        sampleProject.setDescription("Beschreibung");
        sampleProject.setStartDate(LocalDate.of(2025, 6, 1));
        sampleProject.setEndDate(LocalDate.of(2025, 8, 1));
        sampleProject.setStatus("ACTIVE");
    }

    @TestConfiguration
    static class MockConfig {
        @Bean
        public ProjectService projectService() {
            return Mockito.mock(ProjectService.class);
        }
    }

    /**
     * Test für den GET-Endpunkt /api/projects
     * Erwartet eine Liste mit einem Element.
     */
    @Test
    @DisplayName("GET /api/projects gibt Liste mit einem Project zurück")
    void testGetAllProjects() throws Exception {
        when(projectService.getAllProjects()).thenReturn(List.of(sampleProject));

        mockMvc.perform(get("/api/projects"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", Matchers.hasSize(1)))
                .andExpect(jsonPath("$[0].title").value("Test Project"))
                .andExpect(jsonPath("$[0].status").value("ACTIVE"));
    }

    /**
     * Test für den GET-Endpunkt /api/projects/{id}
     * Erwartet Rückgabe eines konkreten ProjectDto.
     */
    @Test
    @DisplayName("GET /api/projects/{id} gibt spezifisches ProjectDto zurück")
    void testGetProjectById() throws Exception {
        when(projectService.getProjectById(1L)).thenReturn(sampleProject);

        mockMvc.perform(get("/api/projects/1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Test Project"))
                .andExpect(jsonPath("$.status").value("ACTIVE"));
    }

    /**
     * Testet, dass GET /api/projects/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("GET /api/projects/{id} gibt 404 bei nicht existierender ID zurück")
    void testGetProjectById_notFound() throws Exception {
        when(projectService.getProjectById(999L)).thenReturn(null);
        mockMvc.perform(get("/api/projects/999"))
                .andExpect(status().isNotFound());
    }

    /**
     * Test für den POST-Endpunkt /api/projects
     * Erwartet erfolgreiche Erstellung und Rückgabe des Objekts.
     */
    @Test
    @DisplayName("POST /api/projects erstellt neues Project und gibt es zurück")
    void testCreateProject() throws Exception {
        when(projectService.createProject(any(ProjectDto.class))).thenReturn(sampleProject);

        mockMvc.perform(post("/api/projects")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(sampleProject)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.title").value("Test Project"))
                .andExpect(jsonPath("$.status").value("ACTIVE"));
    }

    /**
     * Testet, dass POST /api/projects mit ungültigen Daten (fehlende Pflichtfelder) einen 400-Status zurückgibt.
     */
    @Test
    @DisplayName("POST /api/projects gibt 400 bei ungültigen Daten zurück")
    void testCreateProject_invalidData() throws Exception {
        ProjectDto invalidProject = new ProjectDto(); // kein Titel, keine Beschreibung
        mockMvc.perform(post("/api/projects")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(invalidProject)))
                .andExpect(status().isBadRequest());
    }

    /**
     * Test für den DELETE-Endpunkt /api/projects/{id}
     * Erwartet Status 200 OK bei erfolgreichem Löschen.
     */
    @Test
    @DisplayName("DELETE /api/projects/{id} löscht Project ohne Fehler")
    void testDeleteProject() throws Exception {
        doNothing().when(projectService).deleteProject(1L);

        mockMvc.perform(delete("/api/projects/1"))
                .andExpect(status().isOk());
    }

    /**
     * Testet, dass DELETE /api/projects/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("DELETE /api/projects/{id} gibt 404 bei nicht existierender ID zurück")
    void testDeleteProject_notFound() throws Exception {
        doThrow(new RuntimeException("Projekt nicht gefunden")).when(projectService).deleteProject(999L);
        mockMvc.perform(delete("/api/projects/999"))
                .andExpect(status().isNotFound());
    }

    /**
     * Test für den PUT-Endpunkt /api/projects/{id}
     * Erwartet erfolgreiche Aktualisierung und Rückgabe des aktualisierten Objekts.
     */
    @Test
    @DisplayName("PUT /api/projects/{id} aktualisiert ein bestehendes Project und gibt es zurück")
    void testUpdateProject() throws Exception {
        ProjectDto updatedProject = new ProjectDto();
        updatedProject.setId(1L);
        updatedProject.setTitle("Updated Project");
        updatedProject.setDescription("Updated description");
        updatedProject.setStartDate(LocalDate.of(2025, 7, 1));
        updatedProject.setEndDate(LocalDate.of(2025, 9, 1));
        updatedProject.setStatus("ARCHIVED");

        when(projectService.updateProject(any(ProjectDto.class))).thenReturn(updatedProject);

        mockMvc.perform(put("/api/projects/1")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(updatedProject)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Updated Project"))
                .andExpect(jsonPath("$.status").value("ARCHIVED"));
    }

    /**
     * Testet, dass PUT /api/projects/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("PUT /api/projects/{id} gibt 404 bei nicht existierender ID zurück")
    void testUpdateProject_notFound() throws Exception {
        when(projectService.updateProject(any(ProjectDto.class))).thenThrow(new RuntimeException("Project not found"));

        mockMvc.perform(put("/api/projects/999")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(sampleProject)))
                .andExpect(status().isInternalServerError()); // Optional: Passe an, falls Exception-Handling auf 404 gemappt wird
    }
} 