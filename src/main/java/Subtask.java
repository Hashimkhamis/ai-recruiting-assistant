import java.util.List;
import lombok.Data;

/**
 * Die Klasse repräsentiert eine Unteraufgabe, die zu einer übergeordneten Aufgabe gehört.
 * Eine Unteraufgabe hat einen Titel, eine Beschreibung, einen Status und kann mehreren
 * Benutzern zugewiesen werden.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@Data
public class Subtask {
    private final int id;
    private String title;
    private String description;
    private Status status;
    private List<User> assignees;

    /**
     * Konstruktor zum Erstellen einer neuen Unteraufgabe.
     *
     * @param id          Die eindeutige ID der Unteraufgabe.
     * @param title       Der Titel der Unteraufgabe.
     * @param description Die Beschreibung der Unteraufgabe.
     * @param status      Der aktuelle Status der Unteraufgabe.
     * @param assignees   Die Liste der Benutzer, die der Unteraufgabe zugewiesen sind.
     */
    public Subtask(int id, String title, String description, Status status, List<User> assignees) {
        this.id = id;
        this.title = title;
        this.description = description;
        this.status = status;
        this.assignees = assignees;
    }
}