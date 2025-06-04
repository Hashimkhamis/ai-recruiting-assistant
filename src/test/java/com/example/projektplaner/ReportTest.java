package com.example.projektplaner;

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
}
