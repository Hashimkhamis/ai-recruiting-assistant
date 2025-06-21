package com.example.projektplaner.dto;

import java.time.LocalDate;
import java.util.List;
import com.example.projektplaner.dto.TaskDto;
import com.example.projektplaner.dto.MemberDto;
import jakarta.validation.constraints.NotBlank;

/**
 * Data Transfer Object für die Project-Entität.
 * Beinhaltet Projektdetails, Aufgaben und Mitglieder zur Verwendung in Service- und Controller-Schichten.
 *
 * Ticket #XX: DTO-Erweiterung zur besseren Trennung von Entität und Transportstruktur.
 */
public class ProjectDto {
    private Long id;
    @NotBlank(message = "Titel darf nicht leer sein")
    private String title;
    @NotBlank(message = "Beschreibung darf nicht leer sein")
    private String description;
    private String status;
    private LocalDate startDate;
    private LocalDate endDate;
    private List<TaskDto> tasks;
    private List<MemberDto> members;

    // Getter und Setter
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public LocalDate getStartDate() { return startDate; }
    public void setStartDate(LocalDate startDate) { this.startDate = startDate; }

    public LocalDate getEndDate() { return endDate; }
    public void setEndDate(LocalDate endDate) { this.endDate = endDate; }

    public List<TaskDto> getTasks() { return tasks; }
    public void setTasks(List<TaskDto> tasks) { this.tasks = tasks; }

    public List<MemberDto> getMembers() { return members; }
    public void setMembers(List<MemberDto> members) { this.members = members; }
}
