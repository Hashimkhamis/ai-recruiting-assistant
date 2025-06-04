package com.example.projektplaner.entities;

import java.time.LocalDate;
import java.util.Date;
import java.util.List;
import java.util.ArrayList;

import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.Data;
import com.example.projektplaner.entities.Report;
import com.example.projektplaner.entities.Task;
import com.example.projektplaner.entities.Member;
import org.springframework.cglib.core.Local;
import org.springframework.data.jpa.convert.threeten.Jsr310JpaConverters;

/**
 * Die Klasse repräsentiert ein Projekt, das Aufgaben, Benutzer und einen zugehörigen Bericht enthalten kann.
 * Projekte werden von Benutzern (diese werden zu Ownern) erstellt und verwaltet.
 *
 * @author Justin
 * @version Mai 2025
 */
@Data
@Table
@Entity
public class Project {

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Das Attribut 'final' wurde entfernt, damit JPA das Feld 'id' verwalten und automatisch generieren kann.
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String title;
    private String description;

    @JsonFormat(pattern = "yyyy-MM-dd")
    private LocalDate startDate;

    @JsonFormat(pattern = "yyyy-MM-dd")
    private LocalDate endDate;

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Einführung einer OneToMany-Beziehung für Tasks. Die Initialisierung der Liste verhindert NullPointerExceptions beim Zugriff auf Aufgaben eines Projekts.
    // Dadurch können einem Projekt mehrere Aufgaben zugeordnet und diese direkt über das Projekt verwaltet werden.
    @OneToMany(mappedBy = "project", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Task> tasks = new ArrayList<>();

    // Ticket #14 Projekt-, Task- und Subtask-Logik (CRUD):
    // Einführung einer ManyToMany-Beziehung für Benutzer (Member). Die JoinTable ermöglicht die Zuordnung mehrerer Benutzer zu mehreren Projekten.
    // Dies ist notwendig, um Teamarbeit und die Verwaltung von Zugriffsrechten auf Projekte zu ermöglichen.
    @ManyToMany(cascade = CascadeType.ALL)
    @JoinTable(
            name = "project_member", // Definiert eine Join-Tabelle für die Beziehung.
            joinColumns = @JoinColumn(name = "project_id"),
            inverseJoinColumns = @JoinColumn(name = "member_id")
    )
    private List<Member> users;

    /**
     * Konstruktor zum Erstellen eines neuen Projekts.
     *
     * @param title       Der Titel des Projekts.
     * @param description Die Beschreibung des Projekts.
     */
    public Project(String title, String description, LocalDate startDate, LocalDate endDate) {
        this.title = title;
        this.description = description;
        this.startDate = LocalDate.of(startDate.getYear(), startDate.getMonthValue(), startDate.getDayOfMonth());
        this.endDate = LocalDate.of(endDate.getYear(), endDate.getMonth(), endDate.getDayOfMonth());
        this.tasks = new ArrayList<>();
        this.users = new ArrayList<>();
    }

    /**
     * Standard-Konstruktor zum Erstellen eines neuen Projekts.
     * Initialisierung der Listen, um Null-Zugriffe zu vermeiden.
     */
    public Project() {
        this.title = null;
        this.description = null;
        this.startDate = null;
        this.endDate = null;
        this.tasks = new ArrayList<>();
        this.users = new ArrayList<>();
    }

    /**
     * Ticket #31 Restliche Methodenrümpfe füllen
     * Fügt dem Projekt einen Benutzer hinzu, falls er noch nicht vorhanden ist.
     * Die Methode ist jetzt mit sinnvoller Logik gefüllt und kann direkt verwendet werden.
     */
    public void addUser(Member user) {
        if (user != null && !users.contains(user)) {
            users.add(user);
        }
    }

    /**
     * Ticket #31 Restliche Methodenrümpfe füllen
     * Entfernt einen Benutzer aus dem Projekt, falls er vorhanden ist.
     * Die Methode ist jetzt mit sinnvoller Logik gefüllt und kann direkt verwendet werden.
     */
    public void removeUser(Member user) {
        users.remove(user);
    }

}