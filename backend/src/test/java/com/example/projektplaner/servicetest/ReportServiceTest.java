package com.example.projektplaner.servicetest;

import com.example.projektplaner.dto.ReportDto;
import com.example.projektplaner.entities.Report;
import com.example.projektplaner.repository.ReportRepository;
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
 */
class ReportServiceTest {
    private ReportRepository reportRepository;
    private ReportService reportService;

    @BeforeEach
    void setUp() {
        reportRepository = Mockito.mock(ReportRepository.class);
        reportService = new ReportService(reportRepository);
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
        when(reportRepository.findById(2L)).thenReturn(Optional.of(report));
        ReportDto dto = reportService.getReportById(2L);
        assertNotNull(dto);
        assertEquals("R2", dto.getTitle());
    }

    /**
     * Testet, dass getReportById eine Exception wirft, wenn der Report nicht existiert.
     */
    @Test
    void getReportById_notFound_throwsException() {
        when(reportRepository.findById(123L)).thenReturn(Optional.empty());
        assertThrows(RuntimeException.class, () -> reportService.getReportById(123L));
    }

    /**
     * Testet, dass createReport den Report speichert und ein passendes ReportDto zurückgibt.
     */
    @Test
    void createReport_savesAndReturnsDto() {
        ReportDto dto = new ReportDto();
        dto.setTitle("Neu");
        Report saved = new Report();
        saved.setId(5L);
        saved.setTitle("Neu");
        when(reportRepository.save(any(Report.class))).thenReturn(saved);
        ReportDto result = reportService.createReport(dto);
        assertEquals(5L, result.getId());
        assertEquals("Neu", result.getTitle());
    }

    /**
     * Testet, dass deleteReport die Methode deleteById des Repositories aufruft.
     */
    @Test
    void deleteReport_delegatesToRepo() {
        reportService.deleteReport(7L);
        verify(reportRepository).deleteById(7L);
    }

    /**
     * Testet, dass deleteReport eine Exception wirft, wenn der Report nicht existiert.
     */
    @Test
    void deleteReport_notFound_throwsException() {
        doThrow(new RuntimeException("Report nicht gefunden")).when(reportRepository).deleteById(999L);
        assertThrows(RuntimeException.class, () -> reportService.deleteReport(999L));
    }
} 