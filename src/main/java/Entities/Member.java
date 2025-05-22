package Entities;

import jakarta.persistence.*;
import lombok.Data;

/**
 * Die Klasse Entities.Member repräsentiert ein Projektmitglied, das Aufgaben verwalten und sich im System ein- oder ausloggen kann.
 * Ein Entities.Member implementiert die {User-Schnittstelle.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@Data
@Table
@Inheritance(strategy = InheritanceType.TABLE_PER_CLASS)
@Entity
public class Member {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private final int id;
    private String vorname;
    private String nachname;
    private String email;

    /**
     * Konstruktor zum Erstellen eines neuen Members.
     *
     * @param id       Die eindeutige ID des Members.
     * @param vorname  Der Vorname des Members.
     * @param nachname Der Nachname des Members.
     * @param email    Die E-Mail-Adresse des Members.
     */
    public Member(int id, String vorname, String nachname, String email) {
        this.id = id;
        this.vorname = vorname;
        this.nachname = nachname;
        this.email = email;
    }

    /**
     * Konstruktor zum Erstellen eines neuen Members.
     * Bisher nur für den Compiler nötig.
     *
     */
    public Member() {
        this.id = 0;
        this.vorname = null;
        this.nachname = null;
        this.email = null;
    }

    /**
     * Erstellt eine neue Aufgabe.
     * (Die konkrete Implementierung erfolgt projektabhängig.)
     */
    public void createTask() {
        // Logik für das Erstellen einer Entities.Task durch ein Mitglied
    }

    /**
     * Löscht eine bestehende Aufgabe.
     * (Die konkrete Implementierung erfolgt projektabhängig.)
     *
     * @param task Die zu löschende Aufgabe.
     */
    public void deleteTask(Task task) {
        // Logik für das Löschen einer Entities.Task durch ein Mitglied (optional)
    }

    /**
     * Meldet den Benutzer am System an.
     */
    public void login() {
        // Login-Logik
    }

    /**
     * Meldet den Benutzer vom System ab.
     */
    public void logout() {
        // Logout-Logik
    }
}