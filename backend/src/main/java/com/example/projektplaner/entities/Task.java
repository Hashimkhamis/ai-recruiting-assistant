package com.example.projektplaner.entities;

import jakarta.persistence.*;
import lombok.Data;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.HashSet;

/**
 * Task-Entity mit Assignment-System (Phase 1) und Dependencies-System (Phase 2).
 * 
 * PHASE 1 FEATURES: ✅ COMPLETE
 * - Task assignment to users with tracking and validation
 * - Status indicators (overdue, urgent, assignment status)
 * - Enhanced progress descriptions
 * 
 * PHASE 2 FEATURES: 🆕 NEW
 * - Task dependencies (blocking/blocked-by relationships)
 * - Dependency validation and circular dependency prevention
 * - Enhanced status calculation based on dependencies
 * - Simplified role-based access (OWNER/MEMBER)
 *
 * PRIORITY SYSTEM: Enhanced Eisenhower Matrix
 * - Uses TaskPriority class for flexibility (urgent/important booleans)
 * - Supports Priority enum for compatibility and German labels
 * - Automatic conversion between both systems
 *
 * @author Justin, Hashim, Team  
 * @version Juni 2025
 */
@Data
@Entity
@Table(name = "tasks")
public class Task {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String title;
    private String description;
    private LocalDate dueDate;
    
    /**
     * Enhanced Eisenhower Matrix priority system
     * Uses flexible TaskPriority class with urgent/important boolean combinations
     * Supports conversion to/from Priority enum for compatibility
     */
    @Embedded
    private TaskPriority priority;

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Nutzung eines Enums als Status ermöglicht die klare Definition und Validierung des Aufgabenstatus (z.B. TODOs IN_PROGRESS, DONE).
    @Enumerated(EnumType.STRING)
    private Status status;

    /**
     * ENHANCED: Task assignment system
     * Each task can be assigned to a specific user for accountability
     */
    @ManyToOne
    @JoinColumn(name = "assigned_user_id")
    private User assignedUser;

    /**
     * ENHANCED: Task assignment timestamp for tracking
     */
    @Column(name = "assigned_at")
    private LocalDate assignedAt;

    /**
     * ENHANCED: Task assignment notes/comments
     */
    @Column(name = "assignment_notes", length = 500)
    private String assignmentNotes;

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Beziehung zum Projekt. Eine Task kann einem Projekt zugeordnet sein (ManyToOne).
    // ENHANCED: Projekt ist jetzt optional - Tasks können auch persönliche Aufgaben ohne Projekt sein.
    @ManyToOne
    @JoinColumn(name = "project_id", nullable = true)
    private Project project;

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // OneToMany-Bindung zu Subtasks. Die Initialisierung der Liste verhindert NullPointerExceptions beim Zugriff auf Unteraufgaben.
    // Dadurch können einer Task beliebig viele Subtasks zugeordnet werden, was die Strukturierung und Bearbeitung komplexer Aufgaben erleichtert.
    @OneToMany(mappedBy = "task", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Subtask> subtasks;

    // Friends' member/owner system - preserved
    @ManyToOne
    @JoinColumn(name = "owner_id")
    private Member owner;

    @ManyToMany
    @JoinTable(
        name = "task_assignees",
        joinColumns = @JoinColumn(name = "task_id"),
        inverseJoinColumns = @JoinColumn(name = "member_id")
    )
    private List<Member> assignees;

    // PHASE 2: Dependencies System 🆕
    /**
     * Tasks that this task depends on (must be completed before this task can start)
     * This task is BLOCKED BY these tasks
     */
    @ManyToMany
    @JoinTable(
        name = "task_dependencies",
        joinColumns = @JoinColumn(name = "dependent_task_id"),
        inverseJoinColumns = @JoinColumn(name = "dependency_task_id")
    )
    private Set<Task> dependencies = new HashSet<>();

    /**
     * Tasks that depend on this task (will be blocked until this task is completed)
     * This task BLOCKS these tasks
     */
    @ManyToMany(mappedBy = "dependencies")
    private Set<Task> dependents = new HashSet<>();

    /**
     * PHASE 3: Comments on this task 🆕
     */
    @OneToMany(mappedBy = "task", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Comment> comments = new ArrayList<>();

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Standard-Konstruktor für JPA und Framework-Kompatibilität.
    public Task() {
        this.priority = new TaskPriority(); // Initialize with no priority set
        this.subtasks = new ArrayList<>();
        this.assignees = new ArrayList<>();
        this.dependencies = new HashSet<>();
        this.dependents = new HashSet<>();
        this.comments = new ArrayList<>();
    }

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Konstruktor mit Parametern, um eine Task mit allen relevanten Attributen zu initialisieren.
    // Die Subtask-Liste wird ebenfalls initialisiert, um spätere NullPointerExceptions zu vermeiden.
    // ENHANCED: Projekt ist jetzt optional für persönliche Aufgaben.
    // UPDATED: Constructor now uses TaskPriority instead of String priority
    public Task(String title, String description, LocalDate dueDate, TaskPriority priority, Status status, Project project) {
        this.title = title;
        this.description = description;
        this.dueDate = dueDate;
        this.priority = priority != null ? priority : new TaskPriority();
        this.status = status != null ? status : Status.TODO;
        this.project = project; // Can be null for personal tasks
        this.subtasks = new ArrayList<>();
        this.assignees = new ArrayList<>();
        this.dependencies = new HashSet<>();
        this.dependents = new HashSet<>();
        this.comments = new ArrayList<>();
    }

    // Friends' constructor with member system and Priority enum - preserved and enhanced
    public Task(String title, String description, LocalDate dueDate, Priority priority, Status status, Project project, Member owner, List<Member> assignees) {
        this.title = title;
        this.description = description;
        this.dueDate = dueDate;
        this.priority = new TaskPriority(priority); // Convert Priority enum to TaskPriority
        this.status = status;
        this.project = project;
        this.owner = owner;
        this.assignees = assignees != null ? assignees : new ArrayList<>();
        this.subtasks = new ArrayList<>();
        this.dependencies = new HashSet<>();
        this.dependents = new HashSet<>();
        this.comments = new ArrayList<>();
    }
    
    /**
     * Legacy constructor for backward compatibility (converts string to TaskPriority)
     */
    public Task(String title, String description, LocalDate dueDate, String priorityString, Status status, Project project) {
        this.title = title;
        this.description = description;
        this.dueDate = dueDate;
        this.priority = convertStringToPriority(priorityString);
        this.status = status != null ? status : Status.TODO;
        this.project = project; // Can be null for personal tasks
        this.subtasks = new ArrayList<>();
        this.assignees = new ArrayList<>();
        this.dependencies = new HashSet<>();
        this.dependents = new HashSet<>();
        this.comments = new ArrayList<>();
    }
    
    /**
     * Helper method to convert old string priorities to new TaskPriority
     */
    private TaskPriority convertStringToPriority(String priorityString) {
        if (priorityString == null || priorityString.trim().isEmpty()) {
            return new TaskPriority();
        }
        
        String lower = priorityString.toLowerCase().trim();
        
        // Try to match common priority strings
        if (lower.contains("urgent") && lower.contains("important")) {
            return new TaskPriority(true, true);
        } else if (lower.contains("urgent")) {
            return new TaskPriority(true, false);
        } else if (lower.contains("important")) {
            return new TaskPriority(false, true);
        } else if (lower.contains("low") || lower.contains("none")) {
            return new TaskPriority(false, false);
        }
        
        // Default fallback
        return new TaskPriority();
    }
    
    /**
     * Convenience method to get Priority enum from TaskPriority
     */
    public Priority getPriorityEnum() {
        return this.priority != null ? this.priority.toPriorityEnum() : Priority.NICHT_DRINGEND_NICHT_WICHTIG;
    }
    
    /**
     * Convenience method to set priority using Priority enum
     */
    public void setPriorityEnum(Priority priority) {
        this.priority = new TaskPriority(priority);
    }

    /**
     * Ticket #31 Restliche Methodenrümpfe füllen
     * Fügt einen Subtask hinzu.
     * Die Methode ist jetzt mit sinnvoller Logik gefüllt und kann direkt verwendet werden.
     */
    public void addSubtask(Subtask subtask) {
        if (subtask != null && !subtasks.contains(subtask)) {
            subtasks.add(subtask);
            subtask.setTask(this);
        }
    }

    /**
     * Ticket #31 Restliche Methodenrümpfe füllen
     * Entfernt einen Subtask.
     * Die Methode ist jetzt mit sinnvoller Logik gefüllt und kann direkt verwendet werden.
     */
    public void removeSubtask(Subtask subtask) {
        subtasks.remove(subtask);
        if (subtask != null) {
            subtask.setTask(null);
        }
    }
    
    public void setSubtasks(List<Subtask> subtasks) {
        this.subtasks.clear();
        if (subtasks != null) {
            for (Subtask subtask : subtasks) {
                subtask.setTask(this);
            }
            this.subtasks.addAll(subtasks);
        }
    }

    /**
     * ENHANCED: Assign task to a user with tracking
     */
    public void assignTo(User user, String notes) {
        this.assignedUser = user;
        this.assignedAt = LocalDate.now();
        this.assignmentNotes = notes;
    }

    /**
     * ENHANCED: Unassign task from current user
     */
    public void unassign() {
        this.assignedUser = null;
        this.assignedAt = null;
        this.assignmentNotes = null;
    }

    /**
     * ENHANCED: Check if task is assigned
     */
    public boolean isAssigned() {
        return assignedUser != null;
    }

    /**
     * ENHANCED: Check if task is overdue
     */
    public boolean isOverdue() {
        return dueDate != null && dueDate.isBefore(LocalDate.now());
    }

    /**
     * ENHANCED: Check if task is urgent (due within 3 days)
     */
    public boolean isUrgent() {
        return dueDate != null && dueDate.isBefore(LocalDate.now().plusDays(3));
    }

    /**
     * ENHANCED: Check if task is a personal task (no project assigned)
     */
    public boolean isPersonalTask() {
        return project == null;
    }

    // PHASE 2: Dependency Management Methods 🆕

    /**
     * Add a dependency - this task depends on the given task
     */
    public void addDependency(Task dependencyTask) {
        if (dependencyTask == null || dependencyTask.equals(this)) {
            throw new IllegalArgumentException("Cannot add self or null as dependency");
        }
        
        // Check for circular dependency
        if (wouldCreateCircularDependency(dependencyTask)) {
            throw new IllegalArgumentException("Adding this dependency would create a circular dependency");
        }
        
        this.dependencies.add(dependencyTask);
        dependencyTask.dependents.add(this);
    }

    /**
     * Remove a dependency
     */
    public void removeDependency(Task dependencyTask) {
        if (dependencyTask != null) {
            this.dependencies.remove(dependencyTask);
            dependencyTask.dependents.remove(this);
        }
    }

    /**
     * Check if adding a dependency would create a circular dependency
     */
    private boolean wouldCreateCircularDependency(Task potentialDependency) {
        return hasTransitiveDependency(potentialDependency, new HashSet<>());
    }

    /**
     * Recursive check for transitive dependencies
     */
    private boolean hasTransitiveDependency(Task task, Set<Task> visited) {
        if (visited.contains(task)) {
            return true; // Circular dependency detected
        }
        
        if (task.equals(this)) {
            return true; // Would create direct circular dependency
        }
        
        visited.add(task);
        
        for (Task dependency : task.dependencies) {
            if (hasTransitiveDependency(dependency, visited)) {
                return true;
            }
        }
        
        visited.remove(task);
        return false;
    }

    /**
     * Check if this task can be started (all dependencies completed)
     */
    public boolean canStart() {
        return dependencies.stream()
                .allMatch(dep -> dep.getStatus() == Status.CLOSED);
    }

    /**
     * Check if this task is blocked by incomplete dependencies
     */
    public boolean isBlocked() {
        return !canStart() && status != Status.CLOSED;
    }

    /**
     * Get count of incomplete dependencies
     */
    public long getBlockingDependenciesCount() {
        return dependencies.stream()
                .filter(dep -> dep.getStatus() != Status.CLOSED)
                .count();
    }

    /**
     * Get count of tasks that depend on this task
     */
    public long getDependentsCount() {
        return dependents.size();
    }

    /**
     * PHASE 2: Enhanced progress description including dependency status
     */
    public String getProgressDescription() {
        StringBuilder desc = new StringBuilder();
        desc.append("Status: ").append(status);
        
        if (isAssigned()) {
            desc.append(" | Assigned to: ").append(assignedUser.getVorname()).append(" ").append(assignedUser.getNachname());
        } else {
            desc.append(" | Unassigned");
        }
        
        if (isOverdue()) {
            desc.append(" | OVERDUE");
        } else if (isUrgent()) {
            desc.append(" | URGENT");
        }
        
        // PHASE 2: Dependency status 🆕
        if (isBlocked()) {
            desc.append(" | BLOCKED (").append(getBlockingDependenciesCount())
                      .append(" incomplete dependencies)");
        } else if (!dependencies.isEmpty()) {
            desc.append(" | Ready to start");
        }
        
        if (getDependentsCount() > 0) {
            desc.append(" | Blocks ").append(getDependentsCount()).append(" task(s)");
        }
        
        return desc.toString();
    }
}