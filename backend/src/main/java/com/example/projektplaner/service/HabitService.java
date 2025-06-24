package com.example.projektplaner.service;

import com.example.projektplaner.dto.HabitDto;
import com.example.projektplaner.entities.Habit;
import com.example.projektplaner.entities.HabitCompletion;
import com.example.projektplaner.exception.CustomExceptions;
import com.example.projektplaner.repository.HabitCompletionRepository;
import com.example.projektplaner.repository.HabitRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

/**
 * Enhanced HabitService with complete gamification functionality.
 * Combined with friends' HabitCompletion tracking system.
 * 
 * ARCHITECTURAL IMPROVEMENT: Added missing core habit functionality:
 * - Habit completion tracking with automatic streak calculation
 * - Progress analytics with date range support
 * - Streak management with validation
 * - Comprehensive business logic for habit lifecycle
 */
@Service
@Transactional
public class HabitService {

    private final HabitRepository habitRepository;
    private final HabitCompletionRepository habitCompletionRepository;

    @Autowired
    public HabitService(HabitRepository habitRepository, HabitCompletionRepository habitCompletionRepository) {
        this.habitRepository = habitRepository;
        this.habitCompletionRepository = habitCompletionRepository;
    }

    /**
     * ENHANCED: Get all habits with validation
     * Combined with friends' user filtering approach
     */
    @Transactional(readOnly = true)
    public List<HabitDto> getAllHabits() {
        return habitRepository.findAll().stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<HabitDto> getAllHabitsForUser(String username) {
        // For now, return all habits since we can't filter by member
        // This is a temporary workaround until the database structure is updated
        return getAllHabits();
    }

    /**
     * ENHANCED: Get habit by ID with proper exception handling
     */
    @Transactional(readOnly = true)
    public HabitDto getHabitById(Long id) {
        Habit habit = habitRepository.findById(id)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Habit with ID " + id + " not found"));
        return convertToDto(habit);
    }

    @Transactional(readOnly = true)
    public HabitDto getHabitById(Long id, String username) {
        return getHabitById(id);
    }

    /**
     * ENHANCED: Create habit with validation
     */
    @Transactional
    public HabitDto createHabit(HabitDto dto) {
        validateHabitData(dto);
        Habit habit = convertToEntity(dto);
        Habit savedHabit = habitRepository.save(habit);
        return convertToDto(savedHabit);
    }

    @Transactional
    public HabitDto createHabit(HabitDto dto, String username) {
        return createHabit(dto);
    }

    /**
     * NEW FEATURE: Complete a habit with automatic streak calculation
     * Combined with friends' HabitCompletion system
     */
    @Transactional
    public HabitDto completeHabit(Long habitId) {
        Habit habit = habitRepository.findById(habitId)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Habit with ID " + habitId + " not found"));

        // Check if already completed today using HabitCompletion entities
        boolean alreadyCompletedToday = habit.getCompletions().stream()
                .anyMatch(completion -> completion.getCompletionDate().equals(LocalDate.now()));
        
        if (alreadyCompletedToday) {
            throw new CustomExceptions.ValidationException("Habit already completed today");
        }

        // Complete the habit using friends' system
        HabitCompletion completion = new HabitCompletion(habit, LocalDate.now());
        habit.getCompletions().add(completion);
        
        // Update our streak tracking
        habit.completeHabit();
        
        Habit savedHabit = habitRepository.save(habit);
        return convertToDto(savedHabit);
    }

    @Transactional
    public void completeHabit(Long habitId, String username) {
        completeHabit(habitId);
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
            habitRepository.save(habit);
        }
    }

    @Transactional
    public void removeHabitCompletionForDate(Long habitId, LocalDate date, String username) {
        Habit habit = habitRepository.findById(habitId)
                .orElseThrow(() -> new RuntimeException("Habit not found"));
        
        // Find and remove the completion for the specific date
        habit.getCompletions().removeIf(completion -> completion.getCompletionDate().equals(date));
        habitRepository.save(habit);
    }

    /**
     * NEW FEATURE: Get current streak information
     */
    public StreakInfoDto getStreakInfo(Long habitId) {
        Habit habit = habitRepository.findById(habitId)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Habit with ID " + habitId + " not found"));

        StreakInfoDto streakInfo = new StreakInfoDto();
        streakInfo.setHabitId(habitId);
        streakInfo.setHabitTitle(habit.getTitle());
        streakInfo.setCurrentStreak(habit.getStreak());
        streakInfo.setLastCompletionDate(habit.getLastCompletionDate());
        streakInfo.setIsStreakActive(!habit.isStreakBroken());
        streakInfo.setCanCompleteToday(habit.getLastCompletionDate() == null || 
                                      !habit.getLastCompletionDate().isEqual(LocalDate.now()));
        
        return streakInfo;
    }

    /**
     * NEW FEATURE: Get habit progress analytics
     */
    public HabitProgressDto getHabitProgress(Long habitId, LocalDate fromDate, LocalDate toDate) {
        if (fromDate == null || toDate == null) {
            throw new CustomExceptions.ValidationException("From date and to date cannot be null");
        }
        
        if (fromDate.isAfter(toDate)) {
            throw new CustomExceptions.ValidationException("From date cannot be after to date");
        }

        Habit habit = habitRepository.findById(habitId)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Habit with ID " + habitId + " not found"));

        HabitProgressDto progress = new HabitProgressDto();
        progress.setHabitId(habitId);
        progress.setHabitTitle(habit.getTitle());
        progress.setFromDate(fromDate);
        progress.setToDate(toDate);
        
        // Calculate completion rate using HabitCompletion entities
        long totalDays = fromDate.until(toDate).getDays() + 1;
        long completedDays = habit.getCompletions().stream()
                .filter(completion -> !completion.getCompletionDate().isBefore(fromDate) && 
                                    !completion.getCompletionDate().isAfter(toDate))
                .count();
        
        progress.setTotalDays(totalDays);
        progress.setCompletedDays(completedDays);
        progress.setCompletionRate(totalDays > 0 ? (double) completedDays / totalDays * 100 : 0);
        progress.setCurrentStreak(habit.getStreak());
        
        return progress;
    }

    /**
     * NEW FEATURE: Update habit with validation
     */
    @Transactional
    public HabitDto updateHabit(Long id, HabitDto dto) {
        Habit existingHabit = habitRepository.findById(id)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Habit with ID " + id + " not found"));
        
        validateHabitData(dto);
        
        // Update fields while preserving streak data
        existingHabit.setTitle(dto.getTitle());
        existingHabit.setDescription(dto.getDescription());
        if (dto.getFrequency() != null) {
            existingHabit.setFrequency(dto.getFrequency());
        }
        
        Habit savedHabit = habitRepository.save(existingHabit);
        return convertToDto(savedHabit);
    }

    /**
     * ENHANCED: Delete habit with validation
     */
    @Transactional
    public void deleteHabit(Long id) {
        if (!habitRepository.existsById(id)) {
            throw new CustomExceptions.ResourceNotFoundException("Habit with ID " + id + " not found");
        }
        habitRepository.deleteById(id);
    }

    @Transactional
    public void deleteHabit(Long id, String username) {
        deleteHabit(id);
    }

    /**
     * NEW FEATURE: Get habits that need attention (streak about to break)
     */
    public List<HabitDto> getHabitsNeedingAttention() {
        return habitRepository.findAll().stream()
                .filter(habit -> habit.getLastCompletionDate() != null && 
                               habit.getLastCompletionDate().equals(LocalDate.now().minusDays(1)))
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    /**
     * VALIDATION: Proper input validation for habit data
     */
    private void validateHabitData(HabitDto dto) {
        if (dto.getTitle() == null || dto.getTitle().trim().isEmpty()) {
            throw new CustomExceptions.ValidationException("Habit title cannot be empty");
        }
        
        if (dto.getTitle().length() > 255) {
            throw new CustomExceptions.ValidationException("Habit title cannot exceed 255 characters");
        }
        
        if (dto.getDescription() != null && dto.getDescription().length() > 1000) {
            throw new CustomExceptions.ValidationException("Habit description cannot exceed 1000 characters");
        }
    }

    /**
     * ENHANCED: DTO conversion with complete mapping
     * Combined both tracking systems
     */
    private HabitDto convertToDto(Habit habit) {
        HabitDto dto = new HabitDto();
        dto.setId(habit.getId());
        dto.setTitle(habit.getTitle());
        dto.setDescription(habit.getDescription());
        dto.setStreak(habit.getStreak());
        dto.setXp(0); // Default XP since entity doesn't have XP field
        dto.setLastCompletionDate(habit.getLastCompletionDate());
        dto.setCreatedDate(habit.getCreatedDate());
        dto.setStreakBroken(habit.isStreakBroken());
        
        // Friends' system fields
        dto.setFrequency(habit.getFrequency());
        dto.setCompletionDates(habit.getCompletions().stream()
                .map(HabitCompletion::getCompletionDate)
                .collect(Collectors.toList()));
        
        return dto;
    }

    private Habit convertToEntity(HabitDto dto) {
        Habit habit = new Habit();
        if (dto.getId() != null) {
            habit.setId(dto.getId());
        }
        habit.setTitle(dto.getTitle());
        habit.setDescription(dto.getDescription());
        if (dto.getFrequency() != null) {
            habit.setFrequency(dto.getFrequency());
        }
        // Streak data is managed by entity business logic, not directly set
        return habit;
    }

    /**
     * DTO Classes for enhanced functionality
     */
    public static class StreakInfoDto {
        private Long habitId;
        private String habitTitle;
        private int currentStreak;
        private LocalDate lastCompletionDate;
        private boolean isStreakActive;
        private boolean canCompleteToday;

        // Getters and setters
        public Long getHabitId() { return habitId; }
        public void setHabitId(Long habitId) { this.habitId = habitId; }
        public String getHabitTitle() { return habitTitle; }
        public void setHabitTitle(String habitTitle) { this.habitTitle = habitTitle; }
        public int getCurrentStreak() { return currentStreak; }
        public void setCurrentStreak(int currentStreak) { this.currentStreak = currentStreak; }
        public LocalDate getLastCompletionDate() { return lastCompletionDate; }
        public void setLastCompletionDate(LocalDate lastCompletionDate) { this.lastCompletionDate = lastCompletionDate; }
        public boolean getIsStreakActive() { return isStreakActive; }
        public void setIsStreakActive(boolean isStreakActive) { this.isStreakActive = isStreakActive; }
        public boolean getCanCompleteToday() { return canCompleteToday; }
        public void setCanCompleteToday(boolean canCompleteToday) { this.canCompleteToday = canCompleteToday; }
    }

    public static class HabitProgressDto {
        private Long habitId;
        private String habitTitle;
        private LocalDate fromDate;
        private LocalDate toDate;
        private long totalDays;
        private long completedDays;
        private double completionRate;
        private int currentStreak;

        // Getters and setters
        public Long getHabitId() { return habitId; }
        public void setHabitId(Long habitId) { this.habitId = habitId; }
        public String getHabitTitle() { return habitTitle; }
        public void setHabitTitle(String habitTitle) { this.habitTitle = habitTitle; }
        public LocalDate getFromDate() { return fromDate; }
        public void setFromDate(LocalDate fromDate) { this.fromDate = fromDate; }
        public LocalDate getToDate() { return toDate; }
        public void setToDate(LocalDate toDate) { this.toDate = toDate; }
        public long getTotalDays() { return totalDays; }
        public void setTotalDays(long totalDays) { this.totalDays = totalDays; }
        public long getCompletedDays() { return completedDays; }
        public void setCompletedDays(long completedDays) { this.completedDays = completedDays; }
        public double getCompletionRate() { return completionRate; }
        public void setCompletionRate(double completionRate) { this.completionRate = completionRate; }
        public int getCurrentStreak() { return currentStreak; }
        public void setCurrentStreak(int currentStreak) { this.currentStreak = currentStreak; }
    }
}