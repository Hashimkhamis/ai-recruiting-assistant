package com.example.projektplaner.controllertest;

import com.example.projektplaner.controller.ReportController;
import com.example.projektplaner.dto.ReportDto;
import com.example.projektplaner.service.ReportService;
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
import java.time.LocalDateTime;
import java.util.Date;
import java.util.List;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.when;
import static org.mockito.Mockito.doThrow;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/**
 * Testklasse für {@link ReportController}, die das Verhalten der REST-Endpunkte
 * mit Hilfe von MockMvc und einem gemockten ReportService testet.
 * Security-Filter werden explizit ausgeschlossen.
 */
@WebMvcTest(controllers = ReportController.class, excludeFilters = {
    @ComponentScan.Filter(type = FilterType.ASSIGNABLE_TYPE, classes = com.example.projektplaner.security.JwtFilter.class)
})
@Import(ReportControllerTest.MockConfig.class)
@AutoConfigureMockMvc(addFilters = false)
public class ReportControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ReportService reportService; // Wird durch MockConfig gemockt

    @Autowired
    private ObjectMapper objectMapper;

    private ReportDto sampleReport;

    @BeforeEach
    void setUp() {
        sampleReport = new ReportDto();
        sampleReport.setId(1L);
        sampleReport.setTitle("Test Report");
        sampleReport.setContent("Inhalt");
        sampleReport.setCreatedAt(LocalDateTime.now());
    }

    @TestConfiguration
    static class MockConfig {
        @Bean
        public ReportService reportService() {
            return Mockito.mock(ReportService.class);
        }
    }

    /**
     * Test für den GET-Endpunkt /api/reports
     * Erwartet eine Liste mit einem Element.
     */
    @Test
    @DisplayName("GET /api/reports gibt Liste mit einem Report zurück")
    void testGetAllReports() throws Exception {
        when(reportService.getAllReports()).thenReturn(List.of(sampleReport));

        mockMvc.perform(get("/api/reports"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", Matchers.hasSize(1)))
                .andExpect(jsonPath("$[0].title").value("Test Report"));
    }

    /**
     * Test für den GET-Endpunkt /api/reports/{id}
     * Erwartet Rückgabe eines konkreten ReportDto.
     */
    @Test
    @DisplayName("GET /api/reports/{id} gibt spezifisches ReportDto zurück")
    void testGetReportById() throws Exception {
        when(reportService.getReportById(1L)).thenReturn(sampleReport);

        mockMvc.perform(get("/api/reports/1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Test Report"));
    }

    /**
     * Testet, dass GET /api/reports/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("GET /api/reports/{id} gibt 404 bei nicht existierender ID zurück")
    void testGetReportById_notFound() throws Exception {
        when(reportService.getReportById(999L)).thenThrow(new RuntimeException("Report nicht gefunden"));
        mockMvc.perform(get("/api/reports/999"))
                .andExpect(status().isNotFound());
    }

    /**
     * Test für den POST-Endpunkt /api/reports
     * Erwartet erfolgreiche Erstellung und Rückgabe des Objekts.
     */
    @Test
    @DisplayName("POST /api/reports erstellt neuen Report und gibt ihn zurück")
    void testCreateReport() throws Exception {
        when(reportService.createReport(any(ReportDto.class))).thenReturn(sampleReport);

        mockMvc.perform(post("/api/reports")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(sampleReport)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("Test Report"));
    }

    /**
     * Testet, dass POST /api/reports mit ungültigen Daten (fehlende Pflichtfelder) einen 400-Status zurückgibt.
     */
    @Test
    @DisplayName("POST /api/reports gibt 400 bei ungültigen Daten zurück")
    void testCreateReport_invalidData() throws Exception {
        ReportDto invalidReport = new ReportDto(); // kein Titel, kein Content
        mockMvc.perform(post("/api/reports")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(invalidReport)))
                .andExpect(status().isBadRequest());
    }

    /**
     * Test für den DELETE-Endpunkt /api/reports/{id}
     * Erwartet Status 200 OK bei erfolgreichem Löschen.
     */
    @Test
    @DisplayName("DELETE /api/reports/{id} löscht Report ohne Fehler")
    void testDeleteReport() throws Exception {
        doNothing().when(reportService).deleteReport(1L);

        mockMvc.perform(delete("/api/reports/1"))
                .andExpect(status().isOk());
    }

    /**
     * Testet, dass DELETE /api/reports/{id} mit nicht existierender ID einen 404-Status zurückgibt.
     */
    @Test
    @DisplayName("DELETE /api/reports/{id} gibt 404 bei nicht existierender ID zurück")
    void testDeleteReport_notFound() throws Exception {
        doThrow(new RuntimeException("Report nicht gefunden")).when(reportService).deleteReport(999L);
        mockMvc.perform(delete("/api/reports/999"))
                .andExpect(status().isNotFound());
    }
} 