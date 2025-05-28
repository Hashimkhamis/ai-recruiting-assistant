package com.example.projektplaner.entities;

import java.util.Date;
import java.util.List;
import java.time.LocalDateTime;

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
@Table(name = "report")
@Entity
public class Report {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;
    private String content;
    private String title;
    private String reportString;
    private Date createdAtDate;
    private List<Date> usedPoints;
    private LocalDateTime createdAt;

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
        this.createdAt = LocalDateTime.now();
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
        this.createdAt = LocalDateTime.now();
    }

    /**
     * Generiert den Berichtstext basierend auf dem Erstellungsdatum.
     */
    public void generate() {
        this.reportString = "Entities.Report generated on " + createdAtDate;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public Date getCreatedAtDate() {
        return createdAtDate;
    }

    public void setCreatedAtDate(Date createdAtDate) {
        this.createdAtDate = createdAtDate;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }
}
