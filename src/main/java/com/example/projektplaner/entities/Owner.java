package com.example.projektplaner.entities;

import com.example.projektplaner.entities.Status;
import com.example.projektplaner.entities.Project;
import com.example.projektplaner.entities.Task;

/**
 * Die Klasse implementiert einen Benutzer, der mindestens ein Projekt erstellt hat
 * oder als Co-Entities.Owner einem Projekt angehört.
 * Ein Entities.Owner kann Aufgaben erstellen und löschen sowie andere Benutzer zu Projekten hinzufügen oder entfernen.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
public class Owner extends Member {

    /**
     * Konstruktor zum Erstellen eines neuen Owners.
     *
     * @param id       Die eindeutige ID des Members.
     * @param vorname  Der Vorname des Members.
     * @param nachname Der Nachname des Members.
     * @param email    Die E-Mail-Adresse des Members.
     */
    public Owner(int id, String vorname, String nachname, String email) {
        super(id, vorname, nachname, email);
    }

    /**
     * Ticket #31 Restliche Methodenrümpfe füllen
     * Erstellt eine Aufgabe und fügt sie dem Projekt hinzu.
     * Die Methode ist jetzt mit sinnvoller Logik gefüllt und kann direkt verwendet werden.
     */
    public Task createTask(Project project, String title, String description, Status status) {
        Task task = new Task(null, title, description, status, project);
        project.getTasks().add(task);
        return task;
    }

    /**
     * Ticket #31 Restliche Methodenrümpfe füllen
     * Löscht die angegebene Aufgabe aus dem Projekt.
     * Die Methode ist jetzt mit sinnvoller Logik gefüllt und kann direkt verwendet werden.
     */
    public void deleteTask(Project project, Task task) {
        project.getTasks().remove(task);
    }

    /**
     * Meldet den Entities.Owner am System an.
     * (Noch nicht implementiert)
     */
    public void login() {
        // TODO: Implementieren
    }

    /**
     * Meldet den Entities.Owner vom System ab.
     * (Noch nicht implementiert)
     */
    public void logout() {
        // TODO: Implementieren
    }

    /**
     * Fügt einen Benutzer einem Projekt hinzu.
     * Der Entities.Owner muss tatsächlich die Rolle "Entities.Owner" im Projekt innehaben.
     *
     * @param member    Der hinzuzufügende Benutzer.
     * @param project Das Projekt, zu dem der Benutzer hinzugefügt werden soll.
     */
    public void addUser(Member member, Project project) {
        project.addUser(member);
    }

    /**
     * Entfernt einen Benutzer aus einem Projekt. Ein Benutzer kann nur aus dem
     * Projekt gelöscht werden, wenn der Entities.Owner auch tatsächlich
     * die Rolle "Entities.Owner" im Projekt innehat.
     *
     * @param member    Der zu entfernende Benutzer.
     * @param project Das Projekt, aus dem der Benutzer entfernt werden soll.
     */
    public void removeUser(Member member, Project project) {
        project.removeUser(member);
    }
}