package com.example.projektplaner.entitiestest.repository;

import com.example.projektplaner.entities.Habit;
import com.example.projektplaner.repository.HabitRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@ActiveProfiles("test")
public class HabitRepositoryTest {
    @Autowired
    private HabitRepository habitRepository;

    @Test
    @Transactional
    public void testCreateHabit() {
        Habit habit = new Habit("Daily Jogging", "30 Minuten laufen jeden Tag", 5, null, LocalDate.now());
        Habit saved = habitRepository.save(habit);

        assertNotNull(saved.getId());
        assertEquals("Daily Jogging", saved.getTitle());
        assertEquals("30 Minuten laufen jeden Tag", saved.getDescription());
        assertEquals(5, saved.getStreak());
    }

    @Test
    @Transactional
    public void testFindById() {
        Habit habit = new Habit("Morning Reading", "Bücher lesen am Morgen", 3, null, LocalDate.now());
        Habit saved = habitRepository.save(habit);

        Optional<Habit> optional = habitRepository.findById(saved.getId());
        assertTrue(optional.isPresent());
        Habit found = optional.get();
        assertEquals("Morning Reading", found.getTitle());
        assertEquals("Bücher lesen am Morgen", found.getDescription());
        assertEquals(3, found.getStreak());
    }

    @Test
    @Transactional
    public void testUpdateHabit() {
        Habit habit = new Habit("Evening Walk", "Spaziergang am Abend", 2, null, LocalDate.now());
        Habit saved = habitRepository.save(habit);

        saved.setStreak(4);
        habitRepository.save(saved);

        Habit updated = habitRepository.findById(saved.getId()).orElseThrow();
        assertEquals(4, updated.getStreak());
    }

    @Test
    @Transactional
    public void testDeleteHabit() {
        Habit habit = new Habit("Meditation", "Tägliche Meditation", 1, null, LocalDate.now());
        Habit saved = habitRepository.save(habit);
        Long id = saved.getId();

        habitRepository.deleteById(id);
        assertFalse(habitRepository.findById(id).isPresent());
    }

    @Test
    @Transactional
    public void testCreateHabitWithSimpleConstructor() {
        Habit habit = new Habit("Water Drinking", "8 Gläser Wasser täglich", 0, null, LocalDate.now());
        Habit saved = habitRepository.save(habit);

        assertNotNull(saved.getId());
        assertEquals("Water Drinking", saved.getTitle());
        assertEquals("8 Gläser Wasser täglich", saved.getDescription());
        assertEquals(0, saved.getStreak());
    }

    @Test
    @Transactional
    public void testHabitCompletion() {
        Habit habit = new Habit("Daily Exercise", "Tägliches Training", 0, null, LocalDate.now());

        // Erste Completion
        habit.completeHabit();
        assertEquals(1, habit.getStreak());
        assertEquals(LocalDate.now(), habit.getLastCompletionDate());

        // Mehrfache Completion am selben Tag sollte ignoriert werden
        habit.completeHabit();
        assertEquals(1, habit.getStreak());
    }

    @Test
    @Transactional
    public void testStreakBreaking() {
        Habit habit = new Habit("Exercise", "Tägliche Übung", 5, LocalDate.now().minusDays(2), LocalDate.now());

        assertTrue(habit.isStreakBroken());
        assertEquals(0, habit.getCurrentStreakLength());

        // Nach neuer Completion sollte Streak bei 1 beginnen
        habit.completeHabit();
        assertEquals(1, habit.getStreak());
    }

    @Test
    @Transactional
    public void testHabitValidation() {
        Habit validHabit = new Habit("Valid Habit", "Eine gültige Beschreibung", 0, null, LocalDate.now());
        assertTrue(validHabit.hasValidTitle());

        Habit invalidHabit = new Habit("", "Beschreibung", 0, null, LocalDate.now());
        assertFalse(invalidHabit.hasValidTitle());

        Habit nullTitleHabit = new Habit(null, "Beschreibung", 0, null, LocalDate.now());
        assertFalse(nullTitleHabit.hasValidTitle());
    }

}
