package com.example.projektplaner.entities;

import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
 * Diese Klasse repräsentiert eine Aufgabe (Task) innerhalb eines Projekts.
 * Jede Task besitzt einen Titel, eine Beschreibung, einen Status und ist eindeutig einem Projekt zugeordnet.
 * Zusätzlich können einer Task mehrere Subtasks zugeordnet werden, um komplexe Aufgaben zu unterteilen und feiner zu verwalten.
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
    @Enumerated(EnumType.STRING)
    private Priority priority;

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Nutzung eines Enums als Status ermöglicht die klare Definition und Validierung des Aufgabenstatus (z.B. TODOs IN_PROGRESS, DONE).
    @Enumerated(EnumType.STRING)
    private Status status;

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Beziehung zum Projekt. Jede Task ist eindeutig einem Projekt zugeordnet (ManyToOne).
    // Dies ist notwendig, um Aufgaben projektbezogen zu verwalten und die Zugehörigkeit in der Datenbank abzubilden.
    @ManyToOne
    @JoinColumn(name = "project_id", nullable = false)
    private Project project;

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // OneToMany-Bindung zu Subtasks. Die Initialisierung der Liste verhindert NullPointerExceptions beim Zugriff auf Unteraufgaben.
    // Dadurch können einer Task beliebig viele Subtasks zugeordnet werden, was die Strukturierung und Bearbeitung komplexer Aufgaben erleichtert.
    @OneToMany(mappedBy = "task", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Subtask> subtasks;

    @ManyToOne//(optional = true)     -> einfügen, sobald in Projekte members gespeichert werden.
    @JoinColumn(name = "owner_id")
    private Member owner;

    @ManyToMany
    @JoinTable(
        name = "task_assignees",
        joinColumns = @JoinColumn(name = "task_id"),
        inverseJoinColumns = @JoinColumn(name = "member_id")
    )
    private List<Member> assignees;

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Standard-Konstruktor für JPA und Framework-Kompatibilität.
    public Task() {
        this.subtasks = new ArrayList<>();
    }

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Konstruktor mit Parametern, um eine Task mit allen relevanten Attributen zu initialisieren.
    // Die Subtask-Liste wird ebenfalls initialisiert, um spätere NullPointerExceptions zu vermeiden.
    public Task(String title, String description, LocalDate dueDate, Priority priority, Status status, Project project, Member owner, List<Member> assignees) {
        this.title = title;
        this.description = description;
        this.dueDate = dueDate;
        this.priority = priority;
        this.status = status;
        this.project = project;
        this.owner = owner;
        this.assignees = assignees != null ? assignees : new ArrayList<>();
        this.subtasks = new ArrayList<>();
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
}