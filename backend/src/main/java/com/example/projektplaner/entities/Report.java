package com.example.projektplaner.entities;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

import jakarta.persistence.*;
import lombok.Data;

/**
 * Die Klasse Report repräsentiert einen Bericht innerhalb eines Projekts.
 * Ein Bericht enthält Informationen wie Titel, Inhalt und Erstellungsdatum.
 * 
 * ARCHITECTURAL CLEANUP: 
 * - Consolidated conflicting date fields into single createdAt timestamp
 * - Fixed relationship mapping with proper foreign key
 * - Enhanced generate method with meaningful report generation
 * - Added proper validation and business rules
 *
 * @author Justin, Komeil, Hashim
 * @version Juni 2025
 */
@Data
@Table(name = "reports")
@Entity
public class Report {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    private String title;
    private String content;
    private String reportString;

    /**
     * ARCHITECTURAL FIX: Single timestamp field instead of multiple conflicting date fields.
     * Replaces: createdAtDate, usedPoint, createdAt
     */
    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    /**
     * ARCHITECTURAL FIX: Proper OneToOne relationship mapping.
     * Fixed foreign key column name from "report_id" to "project_id"
     */
    @OneToOne
    @JoinColumn(name = "project_id", referencedColumnName = "id")
    private Project project;

    /**
     * ENHANCED: Constructor with proper validation and initialization
     */
    public Report(String title, String content, Project project) {
        this.title = title;
        this.content = content;
        this.project = project;
        this.createdAt = LocalDateTime.now();
        generateReport(); // Auto-generate report content
    }

    /**
     * Standard-Konstruktor für JPA/Hibernate
     */
    public Report() {
        this.createdAt = LocalDateTime.now();
    }

    /**
     * ENHANCED BUSINESS LOGIC: Meaningful report generation
     * 
     * Previously: Simple string concatenation with no real value
     * Now: Generates comprehensive project report with statistics
     */
    public void generateReport() {
        if (project == null) {
            this.reportString = "Error: Cannot generate report - no project associated";
            return;
        }

        StringBuilder report = new StringBuilder();
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd.MM.yyyy HH:mm");
        
        // Report header
        report.append("=== PROJECT REPORT ===\n");
        report.append("Generated: ").append(createdAt.format(formatter)).append("\n");
        report.append("Project: ").append(project.getTitle()).append("\n");
        report.append("Description: ").append(project.getDescription() != null ? project.getDescription() : "No description").append("\n\n");
        
        // Project timeline
        report.append("=== PROJECT TIMELINE ===\n");
        if (project.getStartDate() != null) {
            report.append("Start Date: ").append(project.getStartDate()).append("\n");
        }
        if (project.getEndDate() != null) {
            report.append("End Date: ").append(project.getEndDate()).append("\n");
        }
        report.append("\n");
        
        // Task statistics
        report.append("=== TASK STATISTICS ===\n");
        if (project.getTasks() != null && !project.getTasks().isEmpty()) {
            long totalTasks = project.getTasks().size();
            long completedTasks = project.getTasks().stream()
                    .filter(task -> "DONE".equals(task.getStatus().name()))
                    .count();
            long pendingTasks = totalTasks - completedTasks;
            
            report.append("Total Tasks: ").append(totalTasks).append("\n");
            report.append("Completed Tasks: ").append(completedTasks).append("\n");
            report.append("Pending Tasks: ").append(pendingTasks).append("\n");
            
            if (totalTasks > 0) {
                double completionRate = (double) completedTasks / totalTasks * 100;
                report.append("Completion Rate: ").append(String.format("%.1f%%", completionRate)).append("\n");
            }
        } else {
            report.append("No tasks found\n");
        }
        report.append("\n");
        
        // Team information
        report.append("=== TEAM INFORMATION ===\n");
        if (project.getMembers() != null && !project.getMembers().isEmpty()) {
            report.append("Team Size: ").append(project.getMembers().size()).append("\n");
            
            long owners = project.getMembers().stream()
                    .filter(member -> "OWNER".equals(member.getRole().name()))
                    .count();
            long members = project.getMembers().size() - owners;
            
            report.append("Owners: ").append(owners).append("\n");
            report.append("Members: ").append(members).append("\n");
        } else {
            report.append("No team members found\n");
        }
        
        // Custom content if provided
        if (content != null && !content.trim().isEmpty()) {
            report.append("\n=== ADDITIONAL NOTES ===\n");
            report.append(content).append("\n");
        }
        
        this.reportString = report.toString();
    }

    /**
     * VALIDATION: Check if report has valid data
     */
    public boolean isValidReport() {
        return title != null && !title.trim().isEmpty() && 
               reportString != null && !reportString.trim().isEmpty();
    }

    /**
     * BUSINESS LOGIC: Update report content and regenerate
     */
    public void updateContent(String newContent) {
        this.content = newContent;
        generateReport(); // Regenerate with new content
    }
}
