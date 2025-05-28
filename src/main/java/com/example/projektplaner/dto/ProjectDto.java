package com.example.projektplaner.dto;

import java.util.List;
import com.example.projektplaner.dto.TaskDto;

public class ProjectDto {
    private int id;
    private String title;
    private String description;
    private List<TaskDto> tasks;
    // Getter und Setter
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public List<TaskDto> getTasks() { return tasks; }
    public void setTasks(List<TaskDto> tasks) { this.tasks = tasks; }
} 