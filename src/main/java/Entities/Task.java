package Entities;

import jakarta.persistence.*;
import lombok.Data;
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
@Table(name = "task")
public class Task {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String title;
    private String description;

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
    private List<Subtask> subtasks = new ArrayList<>();

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Standard-Konstruktor für JPA und Framework-Kompatibilität.
    public Task() {}

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Konstruktor mit Parametern, um eine Task mit allen relevanten Attributen zu initialisieren.
    // Die Subtask-Liste wird ebenfalls initialisiert, um spätere NullPointerExceptions zu vermeiden.
    public Task(Long id, String title, String description, Status status, Project project) {
        this.id = id;
        this.title = title;
        this.description = description;
        this.status = status;
        this.project = project;
        this.subtasks = new ArrayList<>();
    }
}