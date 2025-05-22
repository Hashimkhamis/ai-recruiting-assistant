package Entities;

import java.util.List;

import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import lombok.Data;

/**
 * Die Klasse repräsentiert eine Unteraufgabe, die zu einer übergeordneten Aufgabe gehört.
 * Eine Unteraufgabe hat einen Titel, eine Beschreibung, einen Entities.Status und kann mehreren
 * Benutzern zugewiesen werden.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
public class Subtask extends Task {

    /**
     * Konstruktor zum Erstellen einer neuen Unteraufgabe.
     *
     * @param id          Die eindeutige ID der Unteraufgabe.
     * @param title       Der Titel der Unteraufgabe.
     * @param description Die Beschreibung der Unteraufgabe.
     * @param status      Der aktuelle Entities.Status der Unteraufgabe.
     * @param assignees   Die Liste der Benutzer, die der Unteraufgabe zugewiesen sind.
     */
    public Subtask(int id, String title, String description, Status status, List<Member> assignees) {
        super(id, title, description, status, null);
    }
}