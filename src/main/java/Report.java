import java.util.Date;
import java.util.List;
import lombok.Data;

/**
 * Die Klasse {@code Report} repräsentiert einen Bericht innerhalb eines Projekts.
 * Ein Bericht enthält Informationen wie Titel, Inhalt, Erstellungsdatum und verwendete Zeitpunkte.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@Data
public class Report {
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
     * Generiert den Berichtstext basierend auf dem Erstellungsdatum.
     */
    public void generate() {
        this.reportString = "Report generated on " + createdAtDate;
    }
}
