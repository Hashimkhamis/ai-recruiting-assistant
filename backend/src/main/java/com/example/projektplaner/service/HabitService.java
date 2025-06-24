package com.example.projektplaner.service;

import com.example.projektplaner.dto.HabitDto;
import com.example.projektplaner.entities.Habit;
import com.example.projektplaner.entities.HabitCompletion;
import com.example.projektplaner.repository.HabitCompletionRepository;
import com.example.projektplaner.repository.HabitRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class HabitService {

    private final HabitRepository habitRepository;
    private final HabitCompletionRepository habitCompletionRepository;

    @Autowired
    public HabitService(HabitRepository habitRepository, HabitCompletionRepository habitCompletionRepository) {
        this.habitRepository = habitRepository;
        this.habitCompletionRepository = habitCompletionRepository;
    }

    @Transactional(readOnly = true)
    public List<HabitDto> getAllHabitsForUser(String username) {
        // For now, return all habits since we can't filter by member
        // This is a temporary workaround until the database structure is updated
        return habitRepository.findAll().stream()
                .peek(h -> h.recalculateStreak())
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public HabitDto getHabitById(Long id, String username) {
        Habit habit = habitRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Habit not found"));
        habit.recalculateStreak();
        return convertToDto(habit);
    }

    @Transactional
    public HabitDto createHabit(HabitDto dto, String username) {
        // Create habit without member relationship for now
        Habit habit = convertToEntity(dto);
        Habit savedHabit = habitRepository.save(habit);
        savedHabit.recalculateStreak();
        habitRepository.save(savedHabit);
        return convertToDto(savedHabit);
    }

    @Transactional
    public void deleteHabit(Long id, String username) {
        Habit habit = habitRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Habit not found"));
        habitRepository.deleteById(id);
    }
    
    @Transactional
    public void completeHabit(Long habitId, String username) {
        Habit habit = habitRepository.findById(habitId)
                .orElseThrow(() -> new RuntimeException("Habit not found"));
        boolean alreadyCompleted = habit.getCompletions().stream()
            .anyMatch(c -> c.getCompletionDate().equals(LocalDate.now()));
        if (!alreadyCompleted) {
            HabitCompletion completion = new HabitCompletion(habit, LocalDate.now());
            habit.getCompletions().add(completion);
            habit.recalculateStreak();
            habitRepository.save(habit);
        }
    }

    @Transactional
    public void completeHabitForDate(Long habitId, LocalDate date, String username) {
        Habit habit = habitRepository.findById(habitId)
                .orElseThrow(() -> new RuntimeException("Habit not found"));
        // Validate weekly habit logic - only allow Monday completions
        if ("weekly".equalsIgnoreCase(habit.getFrequency())) {
            if (date.getDayOfWeek().getValue() != 1) { // Monday = 1
                throw new RuntimeException("Weekly habits can only be completed on Mondays");
            }
        }
        // Check if completion already exists for this date
        boolean alreadyCompleted = habit.getCompletions().stream()
                .anyMatch(completion -> completion.getCompletionDate().equals(date));
        if (!alreadyCompleted) {
            HabitCompletion completion = new HabitCompletion(habit, date);
            habit.getCompletions().add(completion);
            habit.recalculateStreak();
            habitRepository.save(habit);
        }
    }

    @Transactional
    public void removeHabitCompletionForDate(Long habitId, LocalDate date, String username) {
        Habit habit = habitRepository.findById(habitId)
                .orElseThrow(() -> new RuntimeException("Habit not found"));
        boolean removed = habit.getCompletions().removeIf(completion -> completion.getCompletionDate().equals(date));
        if (!removed) {
            throw new RuntimeException("No completion found for the given date");
        }
        habit.recalculateStreak();
        habitRepository.save(habit);
    }

    @Transactional
    public HabitDto updateHabit(Long id, HabitDto dto, String username) {
        Habit habit = habitRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Habit not found"));
        // Optionally: check if habit.getMember().getUser().getEmail().equals(username)
        boolean frequencyChanged = !habit.getFrequency().equalsIgnoreCase(dto.getFrequency());
        habit.setTitle(dto.getTitle());
        habit.setDescription(dto.getDescription());
        habit.setFrequency(dto.getFrequency());
        if (frequencyChanged) {
            if ("weekly".equalsIgnoreCase(dto.getFrequency())) {
                // Keep only completions that are Mondays
                habit.getCompletions().removeIf(c -> c.getCompletionDate().getDayOfWeek().getValue() != 1);
            }
            // If changing to daily, keep all completions (no action needed)
        }
        habit.recalculateStreak();
        Habit updatedHabit = habitRepository.save(habit);
        return convertToDto(updatedHabit);
    }

    private HabitDto convertToDto(Habit habit) {
        habit.recalculateStreak(); // Ensure up-to-date
        System.out.println("[DEBUG] Mapping streak to DTO: " + habit.getStreak() + " for habit " + habit.getTitle());
        HabitDto dto = new HabitDto();
        dto.setId(habit.getId());
        dto.setTitle(habit.getTitle());
        dto.setDescription(habit.getDescription());
        dto.setFrequency(habit.getFrequency());
        dto.setStreak(habit.getStreak());
        dto.setCompletionDates(habit.getCompletions().stream()
                .map(HabitCompletion::getCompletionDate)
                .collect(Collectors.toList()));
        return dto;
    }

    private Habit convertToEntity(HabitDto dto) {
        Habit habit = new Habit();
        habit.setTitle(dto.getTitle());
        habit.setDescription(dto.getDescription());
        habit.setFrequency(dto.getFrequency());
        return habit;
    }
}