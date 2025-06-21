package com.example.projektplaner.entitiestest.entities;

import com.example.projektplaner.entities.Habit;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Testklasse für die Habit-Entity.
 * Deckt Konstruktor, Getter/Setter, Streak-Logik und Validierung ab.
 */
public class HabitTest {

    @Test
    void testKonstruktorUndGetter() {
        Habit habit = new Habit("Trinken", "2 Liter Wasser", 3, LocalDate.now().minusDays(1), LocalDate.now().minusDays(10));
        assertNull(habit.getId()); // ID wird von JPA gesetzt
        assertEquals("Trinken", habit.getTitle());
        assertEquals("2 Liter Wasser", habit.getDescription());
        assertEquals(3, habit.getStreak());
        assertNotNull(habit.getCreatedDate());
    }

    @Test
    void testSetter() {
        Habit habit = new Habit();
        habit.setId(5L);
        habit.setTitle("Sport");
        habit.setDescription("Joggen");
        habit.setStreak(7);
        habit.setLastCompletionDate(LocalDate.now().minusDays(2));
        assertEquals(5L, habit.getId());
        assertEquals("Sport", habit.getTitle());
        assertEquals("Joggen", habit.getDescription());
        assertEquals(7, habit.getStreak());
        assertEquals(LocalDate.now().minusDays(2), habit.getLastCompletionDate());
    }

    @Test
    void testCompleteHabitUndStreakErhoehung() {
        Habit habit = new Habit("Test", "Desc", 0, null, LocalDate.now());
        habit.completeHabit();
        assertEquals(1, habit.getStreak());
        LocalDate today = LocalDate.now();
        assertEquals(today, habit.getLastCompletionDate());
        // Nochmal am selben Tag: Streak bleibt gleich
        habit.completeHabit();
        assertEquals(1, habit.getStreak());
    }

    @Test
    void testStreakErhoehungMehrereTage() {
        Habit habit = new Habit("Test", "Desc", 1, LocalDate.now().minusDays(1), LocalDate.now().minusDays(2));
        habit.completeHabit();
        assertEquals(2, habit.getStreak());
    }

    @Test
    void testStreakResetNachPause() {
        Habit habit = new Habit("Test", "Desc", 5, LocalDate.now().minusDays(3), LocalDate.now().minusDays(10));
        habit.completeHabit();
        assertEquals(1, habit.getStreak());
    }

    @Test
    void testIsStreakBrokenUndCurrentStreakLength() {
        Habit habit = new Habit("Test", "Desc", 3, LocalDate.now().minusDays(2), LocalDate.now().minusDays(10));
        assertTrue(habit.isStreakBroken());
        assertEquals(0, habit.getCurrentStreakLength());
        // Nach Completion ist Streak wieder aktiv
        habit.completeHabit();
        assertFalse(habit.isStreakBroken());
        assertEquals(1, habit.getCurrentStreakLength());
    }

    @Test
    void testHasValidTitle() {
        Habit valid = new Habit("Test", "Desc", 0, null, LocalDate.now());
        assertTrue(valid.hasValidTitle());
        Habit empty = new Habit("", "Desc", 0, null, LocalDate.now());
        assertFalse(empty.hasValidTitle());
        Habit nullTitle = new Habit(null, "Desc", 0, null, LocalDate.now());
        assertFalse(nullTitle.hasValidTitle());
    }
} 