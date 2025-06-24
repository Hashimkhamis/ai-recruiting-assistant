package com.example.projektplaner.service;

import com.example.projektplaner.dto.ReportDto;
import com.example.projektplaner.entities.Report;
import com.example.projektplaner.entities.Project;
import com.example.projektplaner.exception.CustomExceptions;
import com.example.projektplaner.repository.ReportRepository;
import com.example.projektplaner.repository.ProjectRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

/**
 * Enhanced ReportService with proper business logic and validation.
 * 
 * ARCHITECTURAL IMPROVEMENT: Added proper exception handling, validation,
 * and integration with the enhanced Report entity functionality.
 */
@Service
@Transactional
public class ReportService {
    private final ReportRepository reportRepository;
    private final ProjectRepository projectRepository;

    @Autowired
    public ReportService(ReportRepository reportRepository, ProjectRepository projectRepository) {
        this.reportRepository = reportRepository;
        this.projectRepository = projectRepository;
    }

    /**
     * ENHANCED: Get all reports with proper exception handling
     */
    public List<ReportDto> getAllReports() {
        return reportRepository.findAll().stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    /**
     * ENHANCED: Get report by ID with proper exception handling
     */
    public ReportDto getReportById(Long id) {
        Report report = reportRepository.findById(id)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Report with ID " + id + " not found"));
        return convertToDto(report);
    }

    /**
     * ENHANCED: Create report with validation and automatic report generation
     */
    public ReportDto createReport(ReportDto reportDto) {
        validateReportData(reportDto);
        
        // Find associated project if provided
        Project project = null;
        if (reportDto.getProjectId() != null) {
            project = projectRepository.findById(reportDto.getProjectId())
                    .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Project with ID " + reportDto.getProjectId() + " not found"));
        }
        
        // Create report with enhanced constructor
        Report report = new Report(reportDto.getTitle(), reportDto.getContent(), project);
        
        Report savedReport = reportRepository.save(report);
        return convertToDto(savedReport);
    }

    /**
     * NEW FEATURE: Generate report for a specific project
     */
    public ReportDto generateProjectReport(Long projectId, String title, String additionalContent) {
        Project project = projectRepository.findById(projectId)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Project with ID " + projectId + " not found"));
        
        Report report = new Report(title, additionalContent, project);
        Report savedReport = reportRepository.save(report);
        
        return convertToDto(savedReport);
    }

    /**
     * NEW FEATURE: Update report content and regenerate
     */
    public ReportDto updateReport(Long id, ReportDto reportDto) {
        Report existingReport = reportRepository.findById(id)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Report with ID " + id + " not found"));
        
        validateReportData(reportDto);
        
        // Update fields
        existingReport.setTitle(reportDto.getTitle());
        existingReport.updateContent(reportDto.getContent()); // This triggers regeneration
        
        Report savedReport = reportRepository.save(existingReport);
        return convertToDto(savedReport);
    }

    /**
     * ENHANCED: Delete report with validation
     */
    public void deleteReport(Long id) {
        if (!reportRepository.existsById(id)) {
            throw new CustomExceptions.ResourceNotFoundException("Report with ID " + id + " not found");
        }
        reportRepository.deleteById(id);
    }

    /**
     * NEW FEATURE: Get reports by project
     */
    public List<ReportDto> getReportsByProject(Long projectId) {
        Project project = projectRepository.findById(projectId)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Project with ID " + projectId + " not found"));
        
        return reportRepository.findAll().stream()
                .filter(report -> report.getProject() != null && report.getProject().getId().equals(projectId))
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    /**
     * VALIDATION: Proper input validation for report data
     */
    private void validateReportData(ReportDto dto) {
        if (dto.getTitle() == null || dto.getTitle().trim().isEmpty()) {
            throw new CustomExceptions.ValidationException("Report title cannot be empty");
        }
        
        if (dto.getTitle().length() > 255) {
            throw new CustomExceptions.ValidationException("Report title cannot exceed 255 characters");
        }
        
        if (dto.getContent() != null && dto.getContent().length() > 5000) {
            throw new CustomExceptions.ValidationException("Report content cannot exceed 5000 characters");
        }
    }

    /**
     * ENHANCED: DTO conversion with all fields
     */
    private ReportDto convertToDto(Report report) {
        ReportDto dto = new ReportDto();
        dto.setId(report.getId());
        dto.setTitle(report.getTitle());
        dto.setContent(report.getContent());
        dto.setCreatedAt(report.getCreatedAt());
        dto.setReportString(report.getReportString());
        
        if (report.getProject() != null) {
            dto.setProjectId(report.getProject().getId());
        }
        
        return dto;
    }

    /**
     * ENHANCED: Entity conversion with proper initialization
     */
    private Report convertToEntity(ReportDto dto) {
        Report report = new Report();
        if (dto.getId() != null) {
            report.setId(dto.getId());
        }
        report.setTitle(dto.getTitle());
        report.setContent(dto.getContent());
        // createdAt is set automatically in constructor
        return report;
    }
}