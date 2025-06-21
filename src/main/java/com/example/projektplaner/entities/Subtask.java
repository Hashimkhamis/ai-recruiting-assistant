package com.example.projektplaner.entities;

import jakarta.persistence.*;
import lombok.Data;
import com.example.projektplaner.entities.Status;
import com.example.projektplaner.entities.Task;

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
 */
@Data
@Entity
@Table(name = "subtasks")
public class Subtask {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String title;
    private String description;

    @Enumerated(EnumType.STRING)
    private Status status;

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Statt Vererbung erfolgt nun eine ManyToOne-Beziehung zur Task.
    // Dies ermöglicht, dass mehrere Subtasks eindeutig einer Task zugeordnet werden können.
    // Die Datenbankstruktur wird dadurch klarer und die Verwaltung von Unteraufgaben vereinfacht.
    @ManyToOne
    @JoinColumn(name = "task_id", nullable = false,
            foreignKey = @ForeignKey(name = "fk_subtask_task", foreignKeyDefinition = "FOREIGN KEY (task_id) REFERENCES task(id) ON DELETE CASCADE"))
    private Task task;

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Standard-Konstruktor für JPA und Framework-Kompatibilität.
    public Subtask() {}

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Konstruktor mit Parametern, um eine Subtask mit allen relevanten Attributen zu initialisieren.
    // Die Übergabe der zugehörigen Task stellt sicher, dass die Subtask korrekt zugeordnet wird.
    public Subtask(String title, String description, Status status, Task task) {
        this.title = title;
        this.description = description;
        this.status = status;
        this.task = task;
    }

    /**
     * Ticket #31 Restliche Methodenrümpfe füllen
     * Aktualisiert den Status der Subtask.
     * Die Methode ist jetzt mit sinnvoller Logik gefüllt und kann direkt verwendet werden.
     */
    public void updateStatus(Status newStatus) {
        this.status = newStatus;
    }

    public void setTask(Task task) {
        this.task = task;
    }
}