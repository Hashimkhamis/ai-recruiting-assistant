package com.example.projektplaner.entities;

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
        // Logik für das Erstellen einer Task durch ein Mitglied
    }

    /**
     * Löscht eine bestehende Aufgabe.
     * (Die konkrete Implementierung erfolgt projektabhängig.)
     *
     * @param task Die zu löschende Aufgabe.
     */
    public void deleteTask(Task task) {
        // Logik für das Löschen einer Task durch ein Mitglied (optional)
    }

    /**
     * Meldet den Benutzer am System an.
     */
    public void login() {
        // Logik für das Einloggen
    }

    /**
     * Meldet den Benutzer vom System ab.
     */
    public void logout() {
        // Logik für das Ausloggen
    }

    /**
     * Ticket #29: Initiale Sicherheit der Entities (Vergleichbarkeit für Tests und JPA)
     * Überschreibt equals() und hashCode(), sodass zwei Member mit gleicher ID als gleich gelten.
     * Dies ist wichtig für Listenoperationen (contains, remove) und für JPA.
     */
    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Member member = (Member) o;
        return id == member.id;
    }

    @Override
    public int hashCode() {
        return Integer.hashCode(id);
    }
}