package com.example.projektplaner.entities;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.util.ArrayList;
import java.util.List;


/**
 * Die Klasse Entities.Member repräsentiert ein Projektmitglied, das Aufgaben verwalten und sich im System ein- oder ausloggen kann.
 * Ein Entities.Member implementiert die {User-Schnittstelle.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Inheritance(strategy = InheritanceType.SINGLE_TABLE)
@DiscriminatorColumn(name = "member_type", discriminatorType = DiscriminatorType.STRING)
public class Member {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String vorname;

    private String nachname;

    private String email;

    private String password;

    @ManyToMany(mappedBy = "users")
    private List<Project> projects = new ArrayList<>();

    /**
     * Konstruktor zum Erstellen eines neuen Members.
     *
     * @param vorname  Der Vorname des Members.
     * @param nachname Der Nachname des Members.
     * @param email    Die E-Mail-Adresse des Members.
     */
    public Member(String vorname, String nachname, String email, String password) {

        this.vorname = vorname;
        this.nachname = nachname;
        this.email = email;
        this.password = password;
    }

    // für compiler noch da, muss bald mal gelöscht werden
    public Member(String vorname, String nachname, String email) {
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
        return Long.hashCode(id);
    }
}