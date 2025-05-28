package com.example.projektplaner.dto;

import java.util.List;
import com.example.projektplaner.dto.SubtaskDto;

public class TaskDto {
    private Long id;
    private String title;
    private String description;
    private String status;
    private List<SubtaskDto> subtasks;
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
} 