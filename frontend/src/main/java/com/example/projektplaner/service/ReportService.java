package com.example.projektplaner.service;

import com.example.projektplaner.dto.ReportDto;
import com.example.projektplaner.entities.Report;
import com.example.projektplaner.repository.ReportRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class ReportService {
    private final ReportRepository reportRepository;

    @Autowired
    public ReportService(ReportRepository reportRepository) {
        this.reportRepository = reportRepository;
    }

    public List<ReportDto> getAllReports() {
        return reportRepository.findAll().stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    public ReportDto getReportById(Long id) {
        Report report = reportRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Report not found"));
        return convertToDto(report);
    }

    public ReportDto createReport(ReportDto reportDto) {
        Report report = convertToEntity(reportDto);
        Report savedReport = reportRepository.save(report);
        return convertToDto(savedReport);
    }

    public void deleteReport(Long id) {
        reportRepository.deleteById(id);
    }

    private ReportDto convertToDto(Report report) {
        ReportDto dto = new ReportDto();
        dto.setId(report.getId());
        dto.setTitle(report.getTitle());
        dto.setContent(report.getContent());
        dto.setCreatedAt(report.getCreatedAt());
        return dto;
    }

    private Report convertToEntity(ReportDto dto) {
        Report report = new Report();
        report.setId(dto.getId());
        report.setTitle(dto.getTitle());
        report.setContent(dto.getContent());
        report.setCreatedAt(dto.getCreatedAt());
        return report;
    }
}