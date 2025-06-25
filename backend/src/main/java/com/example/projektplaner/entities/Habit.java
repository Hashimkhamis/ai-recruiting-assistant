package com.example.projektplaner.entities;

import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;

/**
 * Die Klasse Habit repräsentiert ein Habit (Gewohnheit) mit Streak-System,
 * XP-Belohnungen und Sub-Habits für das Gamification-System.
 *
 * Habits können sowohl positive als auch negative Gewohnheiten darstellen
 * und unterstützen hierarchische Strukturen durch Sub-Habits.
 *
 * @author Justin, Hashim
 * @version Juni 2025
 */
@Data
@Entity
@Table(name = "habits")
public class Habit {

    // Bonus-XP-Konstanten für Streak-Belohnungen
    // XP-System wurde entfernt

    private static final int BASE_STREAK_VALUE = 1; // Startwert für Streaks

    // Datenbankfelder
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(optional = true)
    @JoinColumn(name = "member_id", nullable = true)
    private Member member; // Member, der das Habit besitzt

    @OneToMany(mappedBy = "habit", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.EAGER)
    @lombok.ToString.Exclude
    private List<HabitCompletion> completions;

    private String title; // Name des Habits (z.B. "Joggen")

    private String description; // Beschreibung des Habits

    private int streak; // Aktuelle Streak - aufeinanderfolgende Tage der Erfüllung

    private LocalDate lastCompletionDate; // Datum der letzten Erfüllung

    private LocalDate createdDate = LocalDate.now(); // Erstellungsdatum

    private String frequency; // "daily" or "weekly"

    private boolean active = true; // Whether the habit is active or archived

    /**
     * Standard-Konstruktor für JPA/Hibernate.
     * Initialisiert alle Werte mit Standardwerten.
     */
    public Habit() {
        this.completions = new ArrayList<>();
        this.streak = 0;
        this.lastCompletionDate = null;
        this.createdDate = LocalDate.now();
        this.frequency = "daily";   
        this.active = true;
    }

    /**
     * Konstruktor für Tests und spezielle Fälle.
     * Ermöglicht das Setzen aller Anfangswerte.
     *
     * @param title Name des Habits
     * @param description Beschreibung des Habits
     * @param streak Anfangs-Streak-Wert
     */
    public Habit(String title, String description, int streak, LocalDate lastCompletionDate, LocalDate createdDate) {
        this.title = title;
        this.description = description;
        this.streak = streak;
        this.lastCompletionDate = lastCompletionDate;
        this.createdDate = createdDate != null ? createdDate : LocalDate.now();
        this.completions = new ArrayList<>();
    }

    /**
     * Komplettiert das Habit und berechnet Streak automatisch.
     */
    public void completeHabit() {
        LocalDate today = LocalDate.now();

        // Verhindert mehrfache Completion am selben Tag
        if (lastCompletionDate != null && lastCompletionDate.isEqual(today)) {
            return;
        }

        updateStreak();
        lastCompletionDate = today;
    }

    /**
     * Aktualisiert die Streak basierend auf dem letzten Completion-Datum.
     */
    private void updateStreak() {
        LocalDate today = LocalDate.now();

        if (lastCompletionDate == null) {
            // Erstes Mal - Streak beginnt bei 1
            streak = BASE_STREAK_VALUE;
        } else if (lastCompletionDate.plusDays(1).isEqual(today)) {
            // Aufeinanderfolgender Tag - Streak erhöhen
            streak++;
        } else if (lastCompletionDate.isBefore(today.minusDays(1))) {
            // Streak unterbrochen - neu beginnen
            streak = BASE_STREAK_VALUE;
        }
        // Wenn heute bereits gemacht wurde, passiert nichts (siehe completeHabit())
    }

    /**
     * Gibt die aktuelle Streak-Länge zurück.
     * Berücksichtigt, ob die Streak noch aktiv ist.
     *
     * @return Aktuelle Streak-Länge (0 wenn unterbrochen)
     */
    public int getCurrentStreakLength() {
        if (isStreakBroken()) {
            return 0;
        }
        return streak;
    }

    /**
     * Prüft ob die Streak unterbrochen wurde.
     * Eine Streak ist unterbrochen, wenn mehr als ein Tag seit der letzten Completion vergangen ist.
     *
     * @return true wenn Streak unterbrochen ist
     */
    public boolean isStreakBroken() {
        if (lastCompletionDate == null) {
            return true;
        }

        LocalDate today = LocalDate.now();
        return lastCompletionDate.plusDays(1).isBefore(today);
    }

    /**
     * Prüft ob das Habit einen gültigen Titel hat.
     *
     * @return true wenn Titel nicht null und nicht leer ist
     */
    public boolean hasValidTitle() {
        return title != null && !title.trim().isEmpty();
    }

    /**
     * Recalculates the streak based on completions and frequency.
     * For daily: counts consecutive days up to today.
     * For weekly: counts consecutive weeks (any day of the week) up to this week.
     */
    public void recalculateStreak() {
        if (completions == null || completions.isEmpty()) {
            this.streak = 0;
            return;
        }
        if ("weekly".equalsIgnoreCase(this.frequency)) {
            // For weekly habits, group completions by week (Monday of each week)
            java.util.Set<LocalDate> weekMondays = completions.stream()
                .map(HabitCompletion::getCompletionDate)
                .map(date -> date.with(java.time.DayOfWeek.MONDAY))
                .collect(java.util.stream.Collectors.toSet());
            
            int streak = 0;
            LocalDate today = LocalDate.now();
            LocalDate thisWeekMonday = today.with(java.time.DayOfWeek.MONDAY);
            
            // Count consecutive weeks backwards from this week
            LocalDate currentMonday = thisWeekMonday;
            while (weekMondays.contains(currentMonday)) {
                streak++;
                currentMonday = currentMonday.minusWeeks(1);
            }
            this.streak = streak;
        } else {
            // Daily streak: consecutive days up to today
            java.util.Set<LocalDate> days = completions.stream()
                .map(HabitCompletion::getCompletionDate)
                .collect(java.util.stream.Collectors.toSet());
            int streak = 0;
            LocalDate today = LocalDate.now();
            while (days.contains(today.minusDays(streak))) {
                streak++;
            }
            this.streak = streak;
        }
    }

}
