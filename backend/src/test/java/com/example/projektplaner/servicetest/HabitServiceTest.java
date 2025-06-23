package com.example.projektplaner.servicetest;

import com.example.projektplaner.dto.HabitDto;
import com.example.projektplaner.entities.Habit;
import com.example.projektplaner.repository.HabitCompletionRepository;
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
 * Testet die wichtigsten CRUD-Methoden mit Mockito.
 */
class HabitServiceTest {
    private HabitRepository habitRepository;
    private HabitCompletionRepository habitCompletionRepository;
    private HabitService habitService;

    private final String username = "testuser";

    @BeforeEach
    void setUp() {
        habitRepository = Mockito.mock(HabitRepository.class);
        habitCompletionRepository = Mockito.mock(HabitCompletionRepository.class);
        habitService = new HabitService(habitRepository, habitCompletionRepository);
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
        com.example.projektplaner.entities.User user = new com.example.projektplaner.entities.User("Max", "Mustermann", "max@test.de", "pw");
        user.setVorname("Max");
        user.setNachname("Mustermann");
        user.setEmail("max@test.de");
        com.example.projektplaner.entities.Project project = new com.example.projektplaner.entities.Project();
        project.setId(100L);
        project.setTitle("Testprojekt");
        com.example.projektplaner.entities.Member member = new com.example.projektplaner.entities.Member(user, project, com.example.projektplaner.entities.Role.OWNER);
        habit.setMember(member);
        habit.setCompletions(new java.util.ArrayList<>());
        when(habitRepository.findAll()).thenReturn(List.of(habit));
        List<HabitDto> result = habitService.getAllHabitsForUser(username);
        assertEquals(1, result.size());
        assertEquals("Test", result.get(0).getTitle());
    }

    /**
     * Testet, dass getAllHabits eine leere Liste zurückgibt, wenn keine Habits vorhanden sind.
     */
    @Test
    void getAllHabits_returnsEmptyList() {
        when(habitRepository.findAll()).thenReturn(List.of());
        List<HabitDto> result = habitService.getAllHabitsForUser(username);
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
        com.example.projektplaner.entities.User user = new com.example.projektplaner.entities.User("Max", "Mustermann", "max@test.de", "pw");
        user.setVorname("Max");
        user.setNachname("Mustermann");
        user.setEmail("max@test.de");
        com.example.projektplaner.entities.Project project = new com.example.projektplaner.entities.Project();
        project.setId(100L);
        project.setTitle("Testprojekt");
        com.example.projektplaner.entities.Member member = new com.example.projektplaner.entities.Member(user, project, com.example.projektplaner.entities.Role.OWNER);
        habit.setMember(member);
        habit.setCompletions(new java.util.ArrayList<>());
        when(habitRepository.findById(2L)).thenReturn(Optional.of(habit));
        HabitDto dto = habitService.getHabitById(2L, username);
        assertNotNull(dto);
        assertEquals("H2", dto.getTitle());
    }

    /**
     * Testet, dass getHabitById null zurückgibt, wenn das Habit nicht existiert.
     */
    @Test
    void getHabitById_notFound_throwsException() {
        when(habitRepository.findById(123L)).thenReturn(Optional.empty());
        assertThrows(RuntimeException.class, () -> habitService.getHabitById(123L, username));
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
        com.example.projektplaner.entities.User user = new com.example.projektplaner.entities.User("Max", "Mustermann", "max@test.de", "pw");
        user.setVorname("Max");
        user.setNachname("Mustermann");
        user.setEmail("max@test.de");
        com.example.projektplaner.entities.Project project = new com.example.projektplaner.entities.Project();
        project.setId(100L);
        project.setTitle("Testprojekt");
        com.example.projektplaner.entities.Member member = new com.example.projektplaner.entities.Member(user, project, com.example.projektplaner.entities.Role.OWNER);
        saved.setMember(member);
        saved.setCompletions(new java.util.ArrayList<>());
        when(habitRepository.save(any(Habit.class))).thenReturn(saved);
        HabitDto result = habitService.createHabit(dto, username);
        assertEquals(5L, result.getId());
        assertEquals("Neu", result.getTitle());
    }

    /**
     * Testet, dass deleteHabit die Methode deleteById des Repositories aufruft.
     */
    @Test
    void deleteHabit_delegatesToRepo() {
        Habit habit = new Habit();
        habit.setId(7L);
        when(habitRepository.findById(7L)).thenReturn(Optional.of(habit));
        habitService.deleteHabit(7L, username);
        verify(habitRepository).deleteById(7L);
    }

    /**
     * Testet, dass deleteHabit eine Exception wirft, wenn das Habit nicht existiert.
     */
    @Test
    void deleteHabit_notFound_throwsException() {
        when(habitRepository.findById(999L)).thenReturn(Optional.empty());
        assertThrows(RuntimeException.class, () -> habitService.deleteHabit(999L, username));
    }

    @Test
    void completeHabit_addsCompletion() {
        Habit habit = new Habit();
        habit.setId(10L);
        habit.setCompletions(new java.util.ArrayList<>());
        when(habitRepository.findById(10L)).thenReturn(Optional.of(habit));
        when(habitRepository.save(any(Habit.class))).thenReturn(habit);

        assertDoesNotThrow(() -> habitService.completeHabit(10L, username));
        verify(habitRepository).save(habit);
        // Es wird ein Completion hinzugefügt
        assertEquals(1, habit.getCompletions().size());
    }

    @Test
    void completeHabit_habitNotFound_throwsException() {
        when(habitRepository.findById(404L)).thenReturn(Optional.empty());
        assertThrows(RuntimeException.class, () -> habitService.completeHabit(404L, username));
    }

    @Test
    void completeHabitForDate_addsCompletionForDate() {
        Habit habit = new Habit();
        habit.setId(11L);
        habit.setFrequency("daily");
        habit.setCompletions(new java.util.ArrayList<>());
        when(habitRepository.findById(11L)).thenReturn(Optional.of(habit));
        when(habitRepository.save(any(Habit.class))).thenReturn(habit);
        LocalDate date = LocalDate.of(2024, 6, 1);

        habitService.completeHabitForDate(11L, date, username);
        verify(habitRepository).save(habit);
        assertTrue(habit.getCompletions().stream().anyMatch(c -> c.getCompletionDate().equals(date)));
    }

    @Test
    void completeHabitForDate_weeklyNotMonday_throwsException() {
        Habit habit = new Habit();
        habit.setId(12L);
        habit.setFrequency("weekly");
        when(habitRepository.findById(12L)).thenReturn(Optional.of(habit));
        LocalDate notMonday = LocalDate.of(2024, 6, 2); // Sonntag
        assertThrows(RuntimeException.class, () -> habitService.completeHabitForDate(12L, notMonday, username));
    }

    @Test
    void completeHabitForDate_alreadyCompleted_doesNotDuplicate() {
        Habit habit = new Habit();
        habit.setId(13L);
        habit.setFrequency("daily");
        habit.setCompletions(new java.util.ArrayList<>());
        LocalDate date = LocalDate.of(2024, 6, 3);
        habit.getCompletions().add(new com.example.projektplaner.entities.HabitCompletion(habit, date));
        when(habitRepository.findById(13L)).thenReturn(Optional.of(habit));
        when(habitRepository.save(any(Habit.class))).thenReturn(habit);

        habitService.completeHabitForDate(13L, date, username);
        // Es bleibt bei einer Completion für das Datum
        long count = habit.getCompletions().stream().filter(c -> c.getCompletionDate().equals(date)).count();
        assertEquals(1, count);
    }

    @Test
    void removeHabitCompletionForDate_removesCompletion() {
        Habit habit = new Habit();
        habit.setId(14L);
        habit.setCompletions(new java.util.ArrayList<>());
        LocalDate date = LocalDate.of(2024, 6, 4);
        habit.getCompletions().add(new com.example.projektplaner.entities.HabitCompletion(habit, date));
        when(habitRepository.findById(14L)).thenReturn(Optional.of(habit));
        when(habitRepository.save(any(Habit.class))).thenReturn(habit);

        habitService.removeHabitCompletionForDate(14L, date, username);
        verify(habitRepository).save(habit);
        assertTrue(habit.getCompletions().stream().noneMatch(c -> c.getCompletionDate().equals(date)));
    }

    @Test
    void removeHabitCompletionForDate_habitNotFound_throwsException() {
        when(habitRepository.findById(9999L)).thenReturn(Optional.empty());
        assertThrows(RuntimeException.class, () -> habitService.removeHabitCompletionForDate(9999L, LocalDate.now(), username));
    }
} 