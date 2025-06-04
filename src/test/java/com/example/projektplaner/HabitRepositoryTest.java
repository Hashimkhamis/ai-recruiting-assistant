package com.example.projektplaner;

import com.example.projektplaner.entities.Habit;
import com.example.projektplaner.repository.HabitRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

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
        Habit habit = new Habit("Daily Jogging", 5, 100);
        Habit saved = habitRepository.save(habit);

        assertNotNull(saved.getId());
        assertEquals("Daily Jogging", saved.getTitle());
        assertEquals(5, saved.getStreak());
        assertEquals(100, saved.getXp());
    }

    @Test
    @Transactional
    public void testFindById() {
        Habit habit = new Habit("Morning Reading", 3, 50);
        Habit saved = habitRepository.save(habit);

        Optional<Habit> optional = habitRepository.findById(saved.getId());
        assertTrue(optional.isPresent());
        Habit found = optional.get();
        assertEquals("Morning Reading", found.getTitle());
        assertEquals(3, found.getStreak());
        assertEquals(50, found.getXp());
    }

    @Test
    @Transactional
    public void testUpdateHabit() {
        Habit habit = new Habit("Evening Walk", 2, 30);
        Habit saved = habitRepository.save(habit);

        saved.setStreak(4);
        saved.setXp(70);
        habitRepository.save(saved);

        Habit updated = habitRepository.findById(saved.getId()).orElseThrow();
        assertEquals(4, updated.getStreak());
        assertEquals(70, updated.getXp());
    }

    @Test
    @Transactional
    public void testDeleteHabit() {
        Habit habit = new Habit("Meditation", 1, 20);
        Habit saved = habitRepository.save(habit);
        Long id = saved.getId();

        habitRepository.deleteById(id);
        assertFalse(habitRepository.findById(id).isPresent());
    }
}
