package com.example.projektplaner.entities;

import jakarta.persistence.*;
import lombok.Data;
import java.util.ArrayList;
import java.util.List;

/**
 * Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
 * Diese Klasse repräsentiert eine Unteraufgabe (Subtask), die zu einer übergeordneten Aufgabe (Task) gehört.
 * Jede Subtask besitzt einen Titel, eine Beschreibung, einen Status und ist eindeutig einer Task zugeordnet.
 * Die Einführung der Subtask-Logik ermöglicht die feingranulare Aufteilung und Bearbeitung komplexer Aufgaben.
 *
 * Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
 * Die Klasse erbt NICHT mehr von Task, sondern ist über eine ManyToOne-Beziehung mit Task verbunden.
 * Dadurch wird die Datenbankstruktur vereinfacht und die Zuordnung von mehreren Subtasks zu einer Task ermöglicht.
 * Dies ist notwendig, um die One-To-Many-Beziehung zwischen Task und Subtask korrekt abzubilden und die Verwaltung von Unteraufgaben zu erleichtern.
 *
 * Enhanced Subtask entity following new requirements.
 * 
 * NEW FEATURES:
 * - Owner field (read-only, initially the creator)
 * - Log entries for chronological tracking
 * - Done boolean for completion status with strikethrough display
 * - Enhanced relationship management
 * 
 * @author Implementation Team  
 * @version Juni 2025
 */
@Data
@Entity
@Table(name = "subtasks")
public class Subtask {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String title;
    
    @Column(columnDefinition = "TEXT")
    private String description;

    /**
     * NEW: Owner of the subtask (read-only, initially the creator)
     */
    @ManyToOne
    @JoinColumn(name = "owner_id")
    private User owner;

    /**
     * NEW: Simple boolean for completion status
     * Replaces complex Status enum with simple done/not done
     */
    @Column(name = "is_done")
    private Boolean done = false;

    /**
     * Parent task relationship
     */
    @ManyToOne
    @JoinColumn(name = "task_id", nullable = false,
            foreignKey = @ForeignKey(name = "fk_subtask_task", 
                                    foreignKeyDefinition = "FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE"))
    private Task task;

    /**
     * NEW: Log entries for chronological tracking
     * Stores timestamp + author + text for each update
     */
    @OneToMany(mappedBy = "subtask", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("timestamp ASC")
    private List<SubtaskLogEntry> logs = new ArrayList<>();

    /**
     * Default constructor
     */
    public Subtask() {
        this.done = false;
        this.logs = new ArrayList<>();
    }

    /**
     * Constructor with required fields
     */
    public Subtask(String title, String description, User owner, Task task) {
        this.title = title;
        this.description = description;
        this.owner = owner;
        this.task = task;
        this.done = false;
        this.logs = new ArrayList<>();
    }

    /**
     * Add a log entry to this subtask
     */
    public void addLogEntry(String author, String text) {
        SubtaskLogEntry entry = new SubtaskLogEntry(author, text, this);
        this.logs.add(entry);
    }

    /**
     * Mark subtask as done/undone
     */
    public void setDone(boolean done) {
        this.done = done;
    }

    /**
     * Check if subtask is completed
     */
    public boolean isDone() {
        return done != null && done;
    }

    /**
     * Get display title with strikethrough if done
     */
    public String getDisplayTitle() {
        if (isDone()) {
            return "~~" + title + "~~"; // Markdown strikethrough
        }
        return title;
    }

    /**
     * Set the parent task
     */
    public void setTask(Task task) {
        this.task = task;
    }
}