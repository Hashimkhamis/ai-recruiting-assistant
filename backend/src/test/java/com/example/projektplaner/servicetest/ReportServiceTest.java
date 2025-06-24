package com.example.projektplaner.servicetest;

import com.example.projektplaner.dto.ReportDto;
import com.example.projektplaner.entities.Report;
import com.example.projektplaner.exception.CustomExceptions;
import com.example.projektplaner.repository.ReportRepository;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.service.ReportService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * Unit-Tests für ReportService.
 * Testet die wichtigsten CRUD-Methoden mit Mockito.
 * 
 * UPDATED: Fixed constructor to include ProjectRepository and updated exception expectations.
 */
class ReportServiceTest {
    private ReportRepository reportRepository;
    private ProjectRepository projectRepository;
    private ReportService reportService;

    @BeforeEach
    void setUp() {
        reportRepository = Mockito.mock(ReportRepository.class);
        projectRepository = Mockito.mock(ProjectRepository.class);
        reportService = new ReportService(reportRepository, projectRepository);
    }

    /**
     * Testet, dass getAllReports eine Liste von ReportDto zurückgibt,
     * die den Daten aus dem Repository entspricht.
     */
    @Test
    void getAllReports_returnsDtos() {
        Report report = new Report();
        report.setId(1L);
        report.setTitle("R1");
        report.setCreatedAt(LocalDateTime.now());
        when(reportRepository.findAll()).thenReturn(List.of(report));
        List<ReportDto> result = reportService.getAllReports();
        assertEquals(1, result.size());
        assertEquals("R1", result.get(0).getTitle());
    }

    /**
     * Testet, dass getAllReports eine leere Liste zurückgibt, wenn keine Reports vorhanden sind.
     */
    @Test
    void getAllReports_returnsEmptyList() {
        when(reportRepository.findAll()).thenReturn(List.of());
        List<ReportDto> result = reportService.getAllReports();
        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    /**
     * Testet, dass getReportById ein ReportDto zurückgibt, wenn der Report existiert.
     */
    @Test
    void getReportById_found() {
        Report report = new Report();
        report.setId(2L);
        report.setTitle("R2");
        report.setCreatedAt(LocalDateTime.now());
        when(reportRepository.findById(2L)).thenReturn(Optional.of(report));
        ReportDto dto = reportService.getReportById(2L);
        assertNotNull(dto);
        assertEquals("R2", dto.getTitle());
    }

    /**
     * UPDATED: Testet, dass getReportById ResourceNotFoundException wirft, wenn der Report nicht existiert.
     */
    @Test
    void getReportById_notFound_throwsResourceNotFoundException() {
        when(reportRepository.findById(123L)).thenReturn(Optional.empty());
        assertThrows(CustomExceptions.ResourceNotFoundException.class, 
                     () -> reportService.getReportById(123L));
    }

    /**
     * Testet, dass createReport den Report speichert und ein passendes ReportDto zurückgibt.
     */
    @Test
    void createReport_savesAndReturnsDto() {
        ReportDto dto = new ReportDto();
        dto.setTitle("Neu");
        dto.setContent("Test content");
        Report saved = new Report();
        saved.setId(5L);
        saved.setTitle("Neu");
        saved.setCreatedAt(LocalDateTime.now());
        when(reportRepository.save(any(Report.class))).thenReturn(saved);
        ReportDto result = reportService.createReport(dto);
        assertEquals(5L, result.getId());
        assertEquals("Neu", result.getTitle());
    }

    /**
     * UPDATED: Testet, dass createReport ValidationException wirft bei leerem Titel.
     */
    @Test
    void createReport_emptyTitle_throwsValidationException() {
        ReportDto dto = new ReportDto();
        dto.setTitle(""); // Empty title
        assertThrows(CustomExceptions.ValidationException.class, 
                     () -> reportService.createReport(dto));
    }

    /**
     * UPDATED: Testet, dass deleteReport ResourceNotFoundException wirft, wenn der Report nicht existiert.
     */
    @Test
    void deleteReport_notFound_throwsResourceNotFoundException() {
        when(reportRepository.existsById(999L)).thenReturn(false);
        assertThrows(CustomExceptions.ResourceNotFoundException.class, 
                     () -> reportService.deleteReport(999L));
    }

    /**
     * Testet, dass deleteReport erfolgreich löscht, wenn der Report existiert.
     */
    @Test
    void deleteReport_success() {
        when(reportRepository.existsById(7L)).thenReturn(true);
        reportService.deleteReport(7L);
        verify(reportRepository).deleteById(7L);
    }
} 