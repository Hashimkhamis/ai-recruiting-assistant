package com.example.projektplaner.entities;

import jakarta.persistence.*;
import lombok.*;

/**
 * Ein Owner ist ein spezieller Member, der zusätzlich Projekt-Administration durchführen kann.
 * Die Klasse implementiert einen Benutzer, der mindestens ein Projekt erstellt hat
 * oder als Co-Entities.Owner einem Projekt angehört.
 * Ein Entities. Owner kann Aufgaben erstellen und löschen sowie andere Benutzer zu Projekten hinzufügen oder entfernen.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@Setter
@Getter
@NoArgsConstructor
@Entity
@DiscriminatorValue("OWNER")
public class Owner extends Member {

    /**
     * Konstruktor zum Erstellen eines neuen Owners.
     *
     * @param vorname  Der Vorname des Members.
     * @param nachname Der Nachname des Members.
     * @param email    Die E-Mail-Adresse des Members.
     */
    public Owner(String vorname, String nachname, String email, String password) {
        super(vorname, nachname, email, password);
    }

    /**
     * Erstellt eine Aufgabe.
     * (Noch nicht implementiert)
     */
    public void createTask() {
        // TODO: Implementieren
    }

    /**
     * Löscht die angegebene Aufgabe.
     * (Noch nicht implementiert)
     *
     * @param task Die zu löschende Aufgabe.
     */
    public void deleteTask(Task task) {
        // TODO: Implementieren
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