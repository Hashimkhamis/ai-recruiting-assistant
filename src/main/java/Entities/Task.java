package Entities;

import java.util.ArrayList;
import java.util.List;

import jakarta.persistence.*;
import lombok.Data;

/**
 * Die Klasse Entities.Task repräsentiert eine Aufgabe mit einem Titel, einer Beschreibung,
 * einem Entities.Status, einer Priorität, einer Liste von Unteraufgaben sowie einer Liste von zugewiesenen Benutzern.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@Data
@Table
@Inheritance(strategy = InheritanceType.TABLE_PER_CLASS)
@Entity
public class Task {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private final int id;
    private String title;
    private String description;
    private Status status;
    private Priority priority;
    private List<Subtask> subtasks;
    private List<Member> assignees;

    /**
     * Konstruktor zur Erstellung einer neuen Aufgabe.
     *
     * @param id          Die eindeutige ID der Aufgabe.
     * @param title       Der Titel der Aufgabe.
     * @param description Die Beschreibung der Aufgabe.
     * @param status      Der Entities. Status der Aufgabe.
     * @param priority    Die Priorität der Aufgabe.
     */
    public Task(int id, String title, String description, Status status, Priority priority) {
        this.id = id;
        this.title = title;
        this.description = description;
        this.status = status;
        this.priority = priority;
        this.subtasks = new ArrayList<>();
        this.assignees = new ArrayList<>();
    }

    /**
     * Konstruktor zum Erstellen eines neuen Tasks.
     * Bisher nur für den Compiler nötig.
     *
     */
    public Task() {
        this.id = 1;
        this.title = null;
        this.description = null;
        this.status = null;
        this.priority = null;
        this.subtasks = null;
        this.assignees = null;
    }

    /**
     * Fügt eine Unteraufgabe zur Aufgabe hinzu.
     *
     * @param subtask Die hinzuzufügende Unteraufgabe.
     */
    public void createSubtask(Subtask subtask) {
        subtasks.add(subtask);
    }

    /**
     * Entfernt eine Unteraufgabe aus der Aufgabe.
     *
     * @param subtask Die zu entfernende Unteraufgabe.
     */
    public void deleteSubtask(Subtask subtask) {
        subtasks.remove(subtask);
    }
}
