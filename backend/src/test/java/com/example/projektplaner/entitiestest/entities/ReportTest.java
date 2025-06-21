package com.example.projektplaner.entitiestest.entities;

import com.example.projektplaner.entities.Report;
import org.junit.jupiter.api.Test;
import java.util.Date;

import static org.junit.jupiter.api.Assertions.*;

public class ReportTest {

    @Test
    public void testKonstruktorUndGetter() {
        Report report = new Report();
        report.setId(null);
        report.setUsedPoint(new Date());
        assertNull(report.getId());
        assertNotNull(report.getUsedPoint());
    }

    @Test
    public void testGenerate() {
        Report report = new Report(1L, "Titel", null, new Date());
        report.generate();
        assertNotNull(report.getReportString());
        assertTrue(report.getReportString().contains("generated"));
    }

    @Test
    public void testSetterUndGetterAlleFelder() {
        Report report = new Report();
        report.setId(42L);
        report.setTitle("Titel");
        report.setContent("Inhalt");
        report.setReportString("Bericht");
        Date now = new Date();
        report.setCreatedAtDate(now);
        report.setUsedPoint(now);
        report.setCreatedAt(now);
        assertEquals(42L, report.getId());
        assertEquals("Titel", report.getTitle());
        assertEquals("Inhalt", report.getContent());
        assertEquals("Bericht", report.getReportString());
        assertEquals(now, report.getCreatedAtDate());
        assertEquals(now, report.getUsedPoint());
        assertEquals(now, report.getCreatedAt());
    }
}
