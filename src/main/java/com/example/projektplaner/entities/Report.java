package com.example.projektplaner.entities;

import java.util.Date;
import java.util.List;
import java.time.LocalDateTime;

import jakarta.persistence.*;
import lombok.Data;

/**
 * Die Klasse Report repräsentiert einen Bericht innerhalb eines Projekts.
 * Ein Bericht enthält Informationen wie Titel, Inhalt, Erstellungsdatum und verwendete Zeitpunkte.
 *
 * @author Justin, Komeil, Hashim
 * @version Mai 2025
 */
@Data
@Table(name = "reports")
@Entity
public class Report {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String content;
    private String title;
    private String reportString;
    private Date createdAtDate;

    @OneToOne
    @JoinColumn(name = "report_id")
    private Project project;

//    @OneToMany(mappedBy = "report")
//    private List<UsedPoint> usedPoints;

    @Temporal(TemporalType.TIMESTAMP)
    private Date usedPoint;

    private LocalDateTime createdAt;

    /**
     * Konstruktor zum Erstellen eines neuen Berichts.
     *
     * @param id            Die eindeutige ID des Berichts.
     * @param title         Der Titel des Berichts.
     * @param reportString  Der Inhalt des Berichts.
     * @param createdAtDate Das Erstellungsdatum des Berichts.
     */
    public Report(Long id, String title, String reportString, Date createdAtDate) {
        this.id = id;
        this.title = title;
        this.reportString = reportString;
        this.createdAtDate = createdAtDate;
        this.createdAt = LocalDateTime.now();
    }

    /**
     * Konstruktor zum Erstellen eines neuen Reports.
     * Bisher nur für den Compiler nötig.
     *
     */
    public Report() {
        this.id = null;
        this.title = null;
        this.reportString = null;
        this.createdAtDate = null;
        this.usedPoint = null;
        this.createdAt = LocalDateTime.now();
    }

    /**
     * Generiert den Berichtstext basierend auf dem Erstellungsdatum.
     */
    public void generate() {
        this.reportString = "Entities.Report generated on " + createdAtDate;
    }
}
