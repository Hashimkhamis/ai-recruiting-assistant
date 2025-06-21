package com.example.projektplaner.dto;

import jakarta.validation.constraints.NotBlank;

public class SubtaskDto {
    private Long id;
    @NotBlank(message = "Titel darf nicht leer sein")
    private String title;
    @NotBlank(message = "Beschreibung darf nicht leer sein")
    private String description;
    @NotBlank(message = "Status darf nicht leer sein")
    private String status;
    // Getter und Setter
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
} 