package com.example.projektplaner.dto;

import java.time.LocalDate;
import java.util.List;
import com.example.projektplaner.dto.SubtaskDto;
import com.example.projektplaner.entities.Project;
import jakarta.validation.constraints.NotBlank;



public class TaskDto {
    private Long id;
    @NotBlank(message = "Titel darf nicht leer sein")
    private String title;
    @NotBlank(message = "Beschreibung darf nicht leer sein")
    private String description;
    private String priority;
    @NotBlank(message = "Status darf nicht leer sein")
    private String status;
    private LocalDate dueDate;
    private ProjectDto project;
    private List<SubtaskDto> subtasks;
    private MemberDto owner;
    private List<MemberDto> assignees;
    // Getter und Setter
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public List<SubtaskDto> getSubtasks() { return subtasks; }
    public void setSubtasks(List<SubtaskDto> subtasks) { this.subtasks = subtasks; }
    public LocalDate getDueDate() { return dueDate; }
    public void setDueDate(LocalDate startDate) { this.dueDate = startDate; };
    public String getPriority() { return priority; }
    public void setPriority(String priority) { this.priority = priority; }
    public ProjectDto getProject() { return project; }
    public void setProject(ProjectDto project) { this.project = project; }
    public MemberDto getOwner() { return owner; }
    public void setOwner(MemberDto owner) { this.owner = owner; }
    public List<MemberDto> getAssignees() { return assignees; }
    public void setAssignees(List<MemberDto> assignees) { this.assignees = assignees; }
} 