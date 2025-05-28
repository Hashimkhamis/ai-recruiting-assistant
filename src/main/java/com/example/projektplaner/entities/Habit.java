package com.example.projektplaner.entities;

import java.util.List;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.Data;

/**
 * Die Klasse Entities.Habit repräsentiert eine Aufgabe mit einem Titel, einer Streak und ein xp.
 *
 * @author Justin
 * @version Mai 2025
 */
@Data
@Table
@Entity
public class Habit {
    @Id
    private final int id;
    private String title;
    private int streak;
    private int xp; // Was ist das und was soll das?

    public Habit(int id, String title, int streak, int xp) {
        this.id = id;
        this.title = title;
        this.streak = streak;
        this.xp = xp;
    }

    /**
     * Konstruktor zum Erstellen eines neuen Habits.
     * Bisher nur für den Compiler nötig.
     *
     */
    public Habit() {
        this.id = 1;
        this.title = null;
        this.streak = 0;
        this.xp = 0;
    }
}
