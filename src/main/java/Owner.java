
import lombok.Data;

/**
 * Die Klasse implementiert einen Benutzer, der mindestens ein Projekt erstellt hat
 * oder als Co-Owner einem Projekt angehört.
 * Ein Owner kann Aufgaben erstellen und löschen sowie andere Benutzer zu Projekten hinzufügen oder entfernen.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@Data
public class Owner implements User {
    private final int id;
    private String vorname;
    private String nachname;
    private String email;

    /**
     * Konstruktor zur Erstellung eines neuen Owners.
     *
     * @param id       Die eindeutige ID des Owners.
     * @param vorname  Der Vorname des Owners.
     * @param nachname Der Nachname des Owners.
     * @param email    Die E-Mail-Adresse des Owners.
     */
    public Owner(int id, String vorname, String nachname, String email) {
        this.id = id;
        this.vorname = vorname;
        this.nachname = nachname;
        this.email = email;
    }

    /**
     * Erstellt eine Aufgabe.
     * (Noch nicht implementiert)
     */
    @Override
    public void createTask() {
        // TODO: Implementieren
    }

    /**
     * Löscht die angegebene Aufgabe.
     * (Noch nicht implementiert)
     *
     * @param task Die zu löschende Aufgabe.
     */
    @Override
    public void deleteTask(Task task) {
        // TODO: Implementieren
    }

    /**
     * Meldet den Owner am System an.
     * (Noch nicht implementiert)
     */
    @Override
    public void login() {
        // TODO: Implementieren
    }

    /**
     * Meldet den Owner vom System ab.
     * (Noch nicht implementiert)
     */
    @Override
    public void logout() {
        // TODO: Implementieren
    }

    /**
     * Fügt einen Benutzer einem Projekt hinzu.
     * Der Owner muss tatsächlich die Rolle "Owner" im Projekt innehaben.
     *
     * @param user    Der hinzuzufügende Benutzer.
     * @param project Das Projekt, zu dem der Benutzer hinzugefügt werden soll.
     */
    public void addUser(User user, Project project) {
        project.addUser(user);
    }

    /**
     * Entfernt einen Benutzer aus einem Projekt. Ein Benutzer kann nur aus dem
     * Projekt gelöscht werden, wenn der Owner auch tatsächlich
     * die Rolle "Owner" im Projekt innehat.
     *
     * @param user    Der zu entfernende Benutzer.
     * @param project Das Projekt, aus dem der Benutzer entfernt werden soll.
     */
    public void removeUser(User user, Project project) {
        project.removeUser(user);
    }
}