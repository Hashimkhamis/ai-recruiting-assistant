// WICHTIG: Wir wandeln die alte Member-Klasse in eine User-Klasse um.
// Alle Kommentare, Dokumentation und Methoden bleiben so weit wie möglich erhalten.
// Neue Member-Klasse kommt später als Verbindung zu Projekt mit Rolle.

package com.example.projektplaner.entities;

import jakarta.persistence.*;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.util.ArrayList;
import java.util.List;

/**
 * Die Klasse User repräsentiert einen Benutzer im System,
 * der Aufgaben verwalten und sich im System ein- oder ausloggen kann.
 * Ein User implementiert die User-Schnittstelle und kann an mehreren Projekten teilnehmen.
 *
 * Diese Klasse war vorher Member – der Inhalt bleibt gleich,
 * aber der Name spiegelt jetzt die tatsächliche Bedeutung wider.
 *
 * @author Justin, Komeil, Hashim
 * @version Juni 2025
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "users")
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String vorname;

    private String nachname;

    private String email;

    private String password;

    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Member> memberships = new ArrayList<>();

    /**
     * Konstruktor zum Erstellen eines neuen Users.
     *
     * @param vorname  Der Vorname.
     * @param nachname Der Nachname.
     * @param email    Die E-Mail-Adresse.
     * @param password Das Passwort.
     */
    public User(String vorname, String nachname, String email, String password) {
        this.vorname = vorname;
        this.nachname = nachname;
        this.email = email;
        this.password = password;
    }

    // für compiler noch da, muss bald mal gelöscht werden
    public User(String vorname, String nachname, String email) {
    }

    /**
     * Erstellt eine neue Aufgabe.
     * (Die konkrete Implementierung erfolgt projektabhängig.)
     */
    public void createTask() {
        // Logik für das Erstellen einer Task durch ein Benutzer
    }

    /**
     * Löscht eine bestehende Aufgabe.
     * (Die konkrete Implementierung erfolgt projektabhängig.)
     *
     * @param task Die zu löschende Aufgabe.
     */
    public void deleteTask(Task task) {
        // Logik für das Löschen einer Task durch ein Benutzer (optional)
    }
//
//    /**
//     * Meldet den Benutzer am System an.
//     */
//    public void login() {
//        // Logik für das Einloggen
//    }
//
//    /**
//     * Meldet den Benutzer vom System ab.
//     */
//    public void logout() {
//        // Logik für das Ausloggen
//    }

    /**
     * Ticket #29: Initiale Sicherheit der Entities (Vergleichbarkeit für Tests und JPA)
     * Überschreibt equals() und hashCode(), sodass zwei Benutzer mit gleicher ID als gleich gelten.
     * Dies ist wichtig für Listenoperationen (contains, remove) und für JPA.
     */
    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        User user = (User) o;
        return id == user.id;
    }

    @Override
    public int hashCode() {
        return Long.hashCode(id);
    }
}
