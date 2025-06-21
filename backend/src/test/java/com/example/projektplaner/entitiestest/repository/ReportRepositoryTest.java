package com.example.projektplaner.entitiestest.repository;

import com.example.projektplaner.entities.Report;
import com.example.projektplaner.repository.ReportRepository;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.annotation.Rollback;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Integrationstest für die Report-Entity mit echter Datenbankverbindung.
 */
@SpringBootTest
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
@ActiveProfiles("test")
public class ReportRepositoryTest {

    @Autowired
    private ReportRepository reportRepository;

    @Test
    @Transactional
    @Rollback(false)
    public void testCreateReportWithUsedPoint() {
        Report report = new Report();
        report.setTitle("Test Report");
        report.setContent("Some content");
        report.setCreatedAtDate(new Date());
        report.setUsedPoint(new Date());

        Report saved = reportRepository.save(report);

        assertNotNull(saved.getId());
        assertNotNull(saved.getUsedPoint(), "UsedPoint sollte gesetzt sein.");
    }

    @Test
    @Transactional
    @Rollback
    public void testFindReportAndUsedPoint() {
        Report report = new Report();
        report.setTitle("Find Test Report");
        report.setContent("Content");
        report.setCreatedAtDate(new Date());
        report.setUsedPoint(new Date());

        Report saved = reportRepository.save(report);

        Report found = reportRepository.findById(saved.getId())
                .orElseThrow(() -> new AssertionError("Report nicht gefunden"));

        assertNotNull(found.getUsedPoint(), "UsedPoint sollte geladen sein.");
    }

    @Test
    @Transactional
    @Rollback
    public void testUpdateUsedPointInReport() {
        Report report = new Report();
        report.setTitle("Update UsedPoint Test");
        report.setContent("Content");
        report.setCreatedAtDate(new Date());
        report.setUsedPoint(new Date());

        Report saved = reportRepository.save(report);

        // Neue Zeit setzen
        Date newTime = new Date(System.currentTimeMillis() + 10000);
        saved.setUsedPoint(newTime);
        Report updated = reportRepository.save(saved);

        assertEquals(newTime, updated.getUsedPoint(), "UsedPoint sollte aktualisiert sein.");
    }

    @Test
    @Transactional
    @Rollback
    public void testDeleteReport() {
        Report report = new Report();
        report.setTitle("Delete Test Report");
        report.setContent("Content");
        report.setCreatedAtDate(new Date());
        report.setUsedPoint(new Date());

        Report saved = reportRepository.save(report);
        Long id = saved.getId();

        reportRepository.deleteById(id);

        assertFalse(reportRepository.findById(id).isPresent(), "Report sollte gelöscht sein.");
    }
}
