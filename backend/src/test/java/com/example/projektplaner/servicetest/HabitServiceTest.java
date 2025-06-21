package com.example.projektplaner.servicetest;

import com.example.projektplaner.dto.HabitDto;
import com.example.projektplaner.entities.Habit;
import com.example.projektplaner.repository.HabitRepository;
import com.example.projektplaner.service.HabitService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * Unit-Tests für HabitService.
 * Testet die wichtigsten CRUD-Methoden mit Mockito.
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
        when(habitRepository.findAll()).thenReturn(List.of(habit));
        List<HabitDto> result = habitService.getAllHabits();
        assertEquals(1, result.size());
        assertEquals("Test", result.get(0).getTitle());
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
        when(habitRepository.findById(2L)).thenReturn(Optional.of(habit));
        HabitDto dto = habitService.getHabitById(2L);
        assertNotNull(dto);
        assertEquals("H2", dto.getTitle());
    }

    /**
     * Testet, dass getHabitById null zurückgibt, wenn das Habit nicht existiert.
     */
    @Test
    void getHabitById_notFound_returnsNull() {
        when(habitRepository.findById(123L)).thenReturn(Optional.empty());
        assertNull(habitService.getHabitById(123L));
    }

    /**
     * Testet, dass createHabit das Habit speichert und ein passendes HabitDto zurückgibt.
     */
    @Test
    void createHabit_savesAndReturnsDto() {
        HabitDto dto = new HabitDto();
        dto.setTitle("Neu");
        Habit saved = new Habit();
        saved.setId(5L);
        saved.setTitle("Neu");
        when(habitRepository.save(any(Habit.class))).thenReturn(saved);
        HabitDto result = habitService.createHabit(dto);
        assertEquals(5L, result.getId());
        assertEquals("Neu", result.getTitle());
    }

    /**
     * Testet, dass deleteHabit die Methode deleteById des Repositories aufruft.
     */
    @Test
    void deleteHabit_delegatesToRepo() {
        habitService.deleteHabit(7L);
        verify(habitRepository).deleteById(7L);
    }

    /**
     * Testet, dass deleteHabit eine Exception wirft, wenn das Habit nicht existiert.
     */
    @Test
    void deleteHabit_notFound_throwsException() {
        doThrow(new RuntimeException("Habit nicht gefunden")).when(habitRepository).deleteById(999L);
        assertThrows(RuntimeException.class, () -> habitService.deleteHabit(999L));
    }
} 