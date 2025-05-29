package com.example.projektplaner.entities;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.Data;

/**
 * Die Klasse Entities.Habit repräsentiert eine Aufgabe mit einem Titel, einer Streak und Erfahrungspunkten (xp).
 *
 * @author Justin
 * @version Mai 2025
 */
@Data
@Entity
@Table
public class Habit {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;

    private String title;

    private int streak;

    private int xp; // Erfahrungspunkte für das Habit

    // Standard-Konstruktor für JPA
    public Habit() {
        this.streak = 0;
        this.xp = 0;
    }

    public Habit(String title, int streak, int xp) {
        this.title = title;
        this.streak = streak;
        this.xp = xp;
    }
}
