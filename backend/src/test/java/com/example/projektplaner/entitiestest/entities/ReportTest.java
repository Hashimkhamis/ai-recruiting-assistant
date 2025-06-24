package com.example.projektplaner.entitiestest.entities;

import com.example.projektplaner.entities.Report;
import com.example.projektplaner.entities.Project;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.time.LocalDateTime;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Unit-Tests für die Report-Entity.
 * UPDATED: Fixed to use new createdAt LocalDateTime field and correct constructor.
 */
class ReportTest {

    @Test
    void testSetterUndGetter() {
        Report report = new Report();
        report.setTitle("Test Report");
        report.setContent("Test Content");
        report.setCreatedAt(LocalDateTime.now());

        assertEquals("Test Report", report.getTitle());
        assertEquals("Test Content", report.getContent());
        assertNotNull(report.getCreatedAt());
    }

    @Test
    void testReportGeneration() {
        Project project = new Project("Test Project", "Test Description", LocalDate.now(), LocalDate.now().plusDays(30));
        
        Report report = new Report("Titel", "Content", project);
        report.generateReport(); // Call the void method
        
        assertNotNull(report.getReportString());
        assertFalse(report.getReportString().isEmpty());
        assertTrue(report.getReportString().contains("Test Project")); // Should contain project name
    }

    @Test
    void testReportKonstruktor() {
        Project project = new Project("Test Project", "Test Description", LocalDate.now(), LocalDate.now().plusDays(30));
        
        Report report = new Report("Test Report", "Test Content", project);
        
        assertEquals("Test Report", report.getTitle());
        assertEquals("Test Content", report.getContent());
        assertEquals(project, report.getProject());
        assertNotNull(report.getCreatedAt(), "CreatedAt sollte automatisch gesetzt werden");
    }

    @Test
    void testDateManagement() {
        Report report = new Report();
        LocalDateTime now = LocalDateTime.now();
        report.setCreatedAt(now);

        assertEquals(now, report.getCreatedAt());
    }
}
