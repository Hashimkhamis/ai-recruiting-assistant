package Entities;

import java.util.Date;
import java.util.List;

import jakarta.persistence.*;
import lombok.Data;

/**
 * Die Klasse {@code Entities.Report} repräsentiert einen Bericht innerhalb eines Projekts.
 * Ein Bericht enthält Informationen wie Titel, Inhalt, Erstellungsdatum und verwendete Zeitpunkte.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@Data
@Table
@Entity
public class Report {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private final int id;
    private String title;
    private String reportString;
    private Date createdAtDate;
    private List<Date> usedPoints;

    /**
     * Konstruktor zum Erstellen eines neuen Berichts.
     *
     * @param id            Die eindeutige ID des Berichts.
     * @param title         Der Titel des Berichts.
     * @param reportString  Der Inhalt des Berichts.
     * @param createdAtDate Das Erstellungsdatum des Berichts.
     * @param usedPoints    Eine Liste von verwendeten Zeitpunkten.
     */
    public Report(int id, String title, String reportString, Date createdAtDate, List<Date> usedPoints) {
        this.id = id;
        this.title = title;
        this.reportString = reportString;
        this.createdAtDate = createdAtDate;
        this.usedPoints = usedPoints;
    }

    /**
     * Konstruktor zum Erstellen eines neuen Reports.
     * Bisher nur für den Compiler nötig.
     *
     */
    public Report() {
        this.id = 0;
        this.title = null;
        this.reportString = null;
        this.createdAtDate = null;
        this.usedPoints = null;
    }

    /**
     * Generiert den Berichtstext basierend auf dem Erstellungsdatum.
     */
    public void generate() {
        this.reportString = "Entities.Report generated on " + createdAtDate;
    }
}
