import java.util.List;
import java.util.ArrayList;
import lombok.Data;

/**
 * Die Klasse repräsentiert ein Projekt, das Aufgaben, Benutzer und einen zugehörigen Bericht enthalten kann.
 * Projekte werden von Benutzern (diese werden zu Ownern) erstellt und verwaltet.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@Data
public class Project {
    private final int id;
    private String title;
    private String description;
    private Report report;
    private List<Task> tasks;
    private List<User> users;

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
        this.users = new ArrayList<>();
    }

    /**
     * Fügt dem Projekt einen Benutzer hinzu, falls er noch nicht vorhanden ist.
     *
     * @param user Der hinzuzufügende Benutzer.
     */
    public void addUser(User user) {
        if (!users.contains(user)) {
            users.add(user);
        }
    }

    /**
     * Entfernt einen Benutzer aus dem Projekt.
     *
     * @param user Der zu entfernende Benutzer.
     */
    public void removeUser(User user) {
        users.remove(user);
    }
}