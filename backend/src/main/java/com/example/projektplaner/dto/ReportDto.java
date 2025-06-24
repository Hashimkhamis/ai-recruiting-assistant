package com.example.projektplaner.dto;

import lombok.Data;

import java.time.LocalDateTime;
import jakarta.validation.constraints.NotBlank;

/**
 * ARCHITECTURAL FIX: Updated to use LocalDateTime to match Report entity changes.
 * This ensures consistency between entity and DTO layer.
 */
@Data
public class ReportDto {
    private Long id;
    @NotBlank(message = "Titel darf nicht leer sein")
    private String title;
    @NotBlank(message = "Inhalt darf nicht leer sein")
    private String content;
    private LocalDateTime createdAt;
    
    // Additional fields for enhanced functionality
    private String reportString; // Generated report content
    private Long projectId;      // Associated project ID
} 