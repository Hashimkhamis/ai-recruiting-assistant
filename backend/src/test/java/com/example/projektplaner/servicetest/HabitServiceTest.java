package com.example.projektplaner.servicetest;

import com.example.projektplaner.dto.HabitDto;
import com.example.projektplaner.entities.Habit;
import com.example.projektplaner.exception.CustomExceptions;
import com.example.projektplaner.repository.HabitRepository;
import com.example.projektplaner.service.HabitService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * Unit-Tests für HabitService.
 * Testet die wichtigsten CRUD-Methoden mit Mockito und neue Gamification-Features.
 * 
 * UPDATED: Added test for enhanced habit gamification features and proper exception handling.
 */
class HabitServiceTest {
    private HabitRepository habitRepository;
    private HabitService habitService;

    @BeforeEach
    void setUp() {
        habitRepository = Mockito.mock(HabitRepository.class);
        habitService = new HabitService(habitRepository);
    }

    /**
     * Testet, dass getAllHabits eine Liste von HabitDto zurückgibt,
     * die den Daten aus dem Repository entspricht.
     */
    @Test
    void getAllHabits_returnsDtos() {
        Habit habit = new Habit();
        habit.setId(1L);
        habit.setTitle("Test");
        habit.setStreak(5);
        when(habitRepository.findAll()).thenReturn(List.of(habit));
        List<HabitDto> result = habitService.getAllHabits();
        assertEquals(1, result.size());
        assertEquals("Test", result.get(0).getTitle());
        assertEquals(5, result.get(0).getStreak());
    }

    /**
     * Testet, dass getAllHabits eine leere Liste zurückgibt, wenn keine Habits vorhanden sind.
     */
    @Test
    void getAllHabits_returnsEmptyList() {
        when(habitRepository.findAll()).thenReturn(List.of());
        List<HabitDto> result = habitService.getAllHabits();
        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    /**
     * Testet, dass getHabitById ein HabitDto zurückgibt, wenn das Habit existiert.
     */
    @Test
    void getHabitById_found() {
        Habit habit = new Habit();
        habit.setId(2L);
        habit.setTitle("H2");
        habit.setStreak(3);
        when(habitRepository.findById(2L)).thenReturn(Optional.of(habit));
        HabitDto dto = habitService.getHabitById(2L);
        assertNotNull(dto);
        assertEquals("H2", dto.getTitle());
        assertEquals(3, dto.getStreak());
    }

    /**
     * UPDATED: Testet, dass getHabitById ResourceNotFoundException wirft, wenn das Habit nicht existiert.
     */
    @Test
    void getHabitById_notFound_throwsResourceNotFoundException() {
        when(habitRepository.findById(123L)).thenReturn(Optional.empty());
        assertThrows(CustomExceptions.ResourceNotFoundException.class, 
                     () -> habitService.getHabitById(123L));
    }

    /**
     * Testet, dass createHabit das Habit speichert und ein passendes HabitDto zurückgibt.
     */
    @Test
    void createHabit_savesAndReturnsDto() {
        HabitDto dto = new HabitDto();
        dto.setTitle("Neu");
        dto.setDescription("Test habit");
        Habit saved = new Habit();
        saved.setId(5L);
        saved.setTitle("Neu");
        saved.setStreak(0);
        when(habitRepository.save(any(Habit.class))).thenReturn(saved);
        HabitDto result = habitService.createHabit(dto);
        assertEquals(5L, result.getId());
        assertEquals("Neu", result.getTitle());
        assertEquals(0, result.getStreak());
    }

    /**
     * UPDATED: Testet, dass createHabit ValidationException wirft bei leerem Titel.
     */
    @Test
    void createHabit_emptyTitle_throwsValidationException() {
        HabitDto dto = new HabitDto();
        dto.setTitle(""); // Empty title
        assertThrows(CustomExceptions.ValidationException.class, 
                     () -> habitService.createHabit(dto));
    }

    /**
     * NEW: Testet, dass completeHabit den Streak korrekt erhöht.
     */
    @Test
    void completeHabit_increasesStreak() {
        Habit habit = new Habit();
        habit.setId(1L);
        habit.setTitle("Test");
        habit.setStreak(5);
        habit.setLastCompletionDate(LocalDate.now().minusDays(1));
        
        when(habitRepository.findById(1L)).thenReturn(Optional.of(habit));
        when(habitRepository.save(any(Habit.class))).thenAnswer(invocation -> invocation.getArgument(0));
        
        HabitDto result = habitService.completeHabit(1L);
        
        assertEquals(6, result.getStreak());
        assertEquals(LocalDate.now(), result.getLastCompletionDate());
        verify(habitRepository).save(any(Habit.class));
    }

    /**
     * NEW: Testet, dass getHabitsNeedingAttention korrekt Habits filtert.
     * Method returns habits completed exactly yesterday (streak about to break).
     */
    @Test
    void getHabitsNeedingAttention_returnsCorrectHabits() {
        Habit habit1 = new Habit();
        habit1.setId(1L);
        habit1.setTitle("Needs Attention");
        habit1.setLastCompletionDate(LocalDate.now().minusDays(1)); // Yesterday - needs attention
        
        Habit habit2 = new Habit();
        habit2.setId(2L);
        habit2.setTitle("Recent");
        habit2.setLastCompletionDate(LocalDate.now()); // Today - doesn't need attention
        
        Habit habit3 = new Habit();
        habit3.setId(3L);
        habit3.setTitle("Old");
        habit3.setLastCompletionDate(LocalDate.now().minusDays(3)); // Too old - doesn't need attention
        
        when(habitRepository.findAll()).thenReturn(List.of(habit1, habit2, habit3));
        
        List<HabitDto> result = habitService.getHabitsNeedingAttention();
        
        assertEquals(1, result.size());
        assertEquals("Needs Attention", result.get(0).getTitle());
    }

    /**
     * UPDATED: Testet, dass deleteHabit ResourceNotFoundException wirft, wenn das Habit nicht existiert.
     */
    @Test
    void deleteHabit_notFound_throwsResourceNotFoundException() {
        when(habitRepository.existsById(999L)).thenReturn(false);
        assertThrows(CustomExceptions.ResourceNotFoundException.class, 
                     () -> habitService.deleteHabit(999L));
    }

    /**
     * Testet, dass deleteHabit erfolgreich löscht, wenn das Habit existiert.
     */
    @Test
    void deleteHabit_success() {
        when(habitRepository.existsById(7L)).thenReturn(true);
        habitService.deleteHabit(7L);
        verify(habitRepository).deleteById(7L);
    }
} 