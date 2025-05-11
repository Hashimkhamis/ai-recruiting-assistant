
import lombok.Data;

/**
 * Die Klasse Member repräsentiert ein Projektmitglied, das Aufgaben verwalten und sich im System ein- oder ausloggen kann.
 * Ein Member implementiert die {User-Schnittstelle.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@Data
public class Member implements User {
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
     * Erstellt eine neue Aufgabe.
     * (Die konkrete Implementierung erfolgt projektabhängig.)
     */
    @Override
    public void createTask() {
        // Logik für das Erstellen einer Task durch ein Mitglied
    }

    /**
     * Löscht eine bestehende Aufgabe.
     * (Die konkrete Implementierung erfolgt projektabhängig.)
     *
     * @param task Die zu löschende Aufgabe.
     */
    @Override
    public void deleteTask(Task task) {
        // Logik für das Löschen einer Task durch ein Mitglied (optional)
    }

    /**
     * Meldet den Benutzer am System an.
     */
    @Override
    public void login() {
        // Login-Logik
    }

    /**
     * Meldet den Benutzer vom System ab.
     */
    @Override
    public void logout() {
        // Logout-Logik
    }
}