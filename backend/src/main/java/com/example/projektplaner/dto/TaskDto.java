package com.example.projektplaner.dto;

import lombok.Data;
import java.time.LocalDate;
import java.util.List;
import java.util.ArrayList;
import com.example.projektplaner.dto.SubtaskDto;
import com.example.projektplaner.entities.Project;
import com.example.projektplaner.entities.TaskPriority;
import jakarta.validation.constraints.NotBlank;

/**
 * Enhanced TaskDto with task assignment (Phase 1) and dependencies (Phase 2) support.
 * Combined with member/owner system from friends' work.
 * 
 * PHASE 1 FEATURES: ✅ Task assignment system with tracking
 * PHASE 2 FEATURES: 🆕 Task dependencies and blocking relationships
 * NEW: Updated to support TaskPriority object instead of String priority
 */
@Data
public class TaskDto {
    private Long id;
    @NotBlank(message = "Titel darf nicht leer sein")
    private String title;
    @NotBlank(message = "Beschreibung darf nicht leer sein")
    private String description;
    
    // NEW: Support both TaskPriority object and String for backwards compatibility
    private TaskPriority priority;
    private String priorityString; // For compatibility with frontend
    
    @NotBlank(message = "Status darf nicht leer sein")
    private String status;
    private LocalDate dueDate;
    private ProjectDto project;
    private List<SubtaskDto> subtasks;
    
    // Friends' member/owner system - preserved
    private MemberDto owner;
    private List<MemberDto> assignees;
    
    // PHASE 1: Task Assignment System Fields
    private Long assignedUserId;
    private String assignedUserName; // For display purposes
    private LocalDate assignedAt;
    private String assignmentNotes;
    private boolean isAssigned;
    private boolean isOverdue;
    private boolean isUrgent;
    private String progressDescription;
    
    // PHASE 2: Dependencies System Fields 🆕
    private List<Long> dependencyIds = new ArrayList<>();
    private List<String> dependencyTitles = new ArrayList<>();
    private List<Long> dependentIds = new ArrayList<>();
    private List<String> dependentTitles = new ArrayList<>();
    private boolean isBlocked;
    private long blockingDependenciesCount;
    private long dependentsCount;
    private boolean canStart;
    
    // PHASE 3: Comments System Fields 🆕
    private long commentCount;
    
    // Helper methods for priority conversion
    public String getPriority() {
        if (priority != null) {
            return priority.getDisplayName();
        }
        return priorityString;
    }
    
    public void setPriority(String priorityStr) {
        this.priorityString = priorityStr;
        // Convert string to TaskPriority if needed
        if (priorityStr != null) {
            this.priority = convertStringToPriority(priorityStr);
        }
    }
    
    public void setPriority(TaskPriority priority) {
        this.priority = priority;
        this.priorityString = priority != null ? priority.getDisplayName() : null;
    }
    
    public TaskPriority getPriorityObject() {
        return priority;
    }
    
    private TaskPriority convertStringToPriority(String priorityStr) {
        // Default to medium priority for backwards compatibility
        TaskPriority taskPriority = new TaskPriority();
        switch (priorityStr.toUpperCase()) {
            case "HIGH":
            case "DRINGEND":
                taskPriority.setUrgent(true);
                taskPriority.setImportant(true);
                break;
            case "MEDIUM":
            case "WICHTIG":
                taskPriority.setUrgent(false);
                taskPriority.setImportant(true);
                break;
            case "LOW":
            case "UNWICHTIG":
                taskPriority.setUrgent(false);
                taskPriority.setImportant(false);
                break;
            default:
                taskPriority.setUrgent(false);
                taskPriority.setImportant(true);
        }
        return taskPriority;
    }
    
    // Explicit getters and setters for member/owner system
    public MemberDto getOwner() { return owner; }
    public void setOwner(MemberDto owner) { this.owner = owner; }
    public List<MemberDto> getAssignees() { return assignees; }
    public void setAssignees(List<MemberDto> assignees) { this.assignees = assignees; }
} 