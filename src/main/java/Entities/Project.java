package Entities;

import java.util.List;
import java.util.ArrayList;

import jakarta.persistence.*;
import lombok.Data;

/**
 * Die Klasse repräsentiert ein Projekt, das Aufgaben, Benutzer und einen zugehörigen Bericht enthalten kann.
 * Projekte werden von Benutzern (diese werden zu Ownern) erstellt und verwaltet.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@Data
@Table
@Entity
public class Project {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private final int id;
    private String title;
    private String description;

    @ManyToOne
    private Report report;
    private List<Task> tasks;
    private List<Member> users;

    /**
     * Konstruktor zum Erstellen eines neuen Projekts.
     *
     * @param id          Die eindeutige ID des Projekts.
     * @param title       Der Titel des Projekts.
     * @param description Die Beschreibung des Projekts.
     */
    public Project(int id, String title, String description) {
        this.id = id;
        this.title = title;
        this.description = description;
        this.tasks = new ArrayList<>();
        this.users = new ArrayList<Member>();
    }

    /**
     * Konstruktor zum Erstellen eines neuen Projekts.
     * Bisher nur für den Compiler nötig.
     *
     */
    public Project() {
        this.id = 1;
        this.title = null;
        this.description = null;
        this.tasks = null;
        this.users = null;
    }

    /**
     * Fügt dem Projekt einen Benutzer hinzu, falls er noch nicht vorhanden ist.
     *
     * @param user Der hinzuzufügende Benutzer.
     */
    public void addUser(Member user) {
        if (!users.contains(user)) {
            users.add(user);
        }
    }

    /**
     * Entfernt einen Benutzer aus dem Projekt.
     *
     * @param user Der zu entfernende Benutzer.
     */
    public void removeUser(Member user) {
        users.remove(user);
    }
}