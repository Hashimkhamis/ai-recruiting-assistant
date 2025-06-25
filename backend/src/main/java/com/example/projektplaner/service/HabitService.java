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
import java.time.temporal.ChronoUnit;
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
 * 
 * MERGED FEATURES:
 * - Better exception handling with English messages
 * - Weekly habit logic validation (Monday only)
 * - Complete streak and progress tracking
 * - German UI messages with English exception handling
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
                .peek(h -> h.recalculateStreak())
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
        habit.recalculateStreak();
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
        savedHabit.recalculateStreak();
        habitRepository.save(savedHabit);
        return convertToDto(savedHabit);
    }

    @Transactional
    public HabitDto createHabit(HabitDto dto, String username) {
        return createHabit(dto);
    }

    /**
     * NEW FEATURE: Complete a habit with automatic streak calculation
     * Combined with friends' HabitCompletion system
     * Enhanced with better exception handling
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
        habit.recalculateStreak();
        habit.setActive(false);
        
        Habit savedHabit = habitRepository.save(habit);
        return convertToDto(savedHabit);
    }

    @Transactional
    public void activateHabit(Long habitId, String username) {
        Habit habit = habitRepository.findById(habitId)
                .orElseThrow(() -> new RuntimeException("Habit not found"));
        // Mark the habit as active again
        habit.setActive(true);
        habitRepository.save(habit);
    }

    @Transactional
    public void completeHabit(Long habitId, String username) {
        completeHabit(habitId);
    }

    /**
     * MERGED: Complete habit for specific date with weekly validation
     */
    @Transactional
    public void completeHabitForDate(Long habitId, LocalDate date, String username) {
        Habit habit = habitRepository.findById(habitId)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Habit with ID " + habitId + " not found"));
        
        // For weekly habits, check if any day of that week is already completed
        final LocalDate mondayOfWeek = "weekly".equalsIgnoreCase(habit.getFrequency()) 
            ? date.with(java.time.DayOfWeek.MONDAY) 
            : date;
        
        // Check if completion already exists for this week (for weekly habits) or this date (for daily)
        boolean alreadyCompleted;
        if ("weekly".equalsIgnoreCase(habit.getFrequency())) {
            // For weekly habits, check if any day of this week is completed
            alreadyCompleted = habit.getCompletions().stream()
                .anyMatch(completion -> {
                    LocalDate completionMonday = completion.getCompletionDate().with(java.time.DayOfWeek.MONDAY);
                    return completionMonday.equals(mondayOfWeek);
                });
        } else {
            // For daily habits, check if this specific date is completed
            alreadyCompleted = habit.getCompletions().stream()
                .anyMatch(completion -> completion.getCompletionDate().equals(date));
        }
        
        if (!alreadyCompleted) {
            HabitCompletion completion = new HabitCompletion(habit, date); // Store the actual clicked date
            habit.getCompletions().add(completion);
            habit.recalculateStreak();
            habitRepository.save(habit);
        }
    }

    /**
     * MERGED: Remove habit completion for specific date
     */
    @Transactional
    public void removeHabitCompletionForDate(Long habitId, LocalDate date, String username) {
        Habit habit = habitRepository.findById(habitId)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Habit with ID " + habitId + " not found"));
        
        // For weekly habits, remove any completion from that week
        boolean removed;
        if ("weekly".equalsIgnoreCase(habit.getFrequency())) {
            final LocalDate mondayOfWeek = date.with(java.time.DayOfWeek.MONDAY);
            removed = habit.getCompletions().removeIf(completion -> {
                LocalDate completionMonday = completion.getCompletionDate().with(java.time.DayOfWeek.MONDAY);
                return completionMonday.equals(mondayOfWeek);
            });
        } else {
            // For daily habits, remove the specific date
            removed = habit.getCompletions().removeIf(completion -> completion.getCompletionDate().equals(date));
        }
        
        if (!removed) {
            throw new CustomExceptions.ValidationException("No completion found for the given date");
        }
        
        habit.recalculateStreak();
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
        
        long totalDays = ChronoUnit.DAYS.between(fromDate, toDate) + 1;
        progress.setTotalDays(totalDays);
        
        long completedDays = habit.getCompletions().stream()
                .filter(completion -> {
                    LocalDate date = completion.getCompletionDate();
                    return !date.isBefore(fromDate) && !date.isAfter(toDate);
                })
                .count();
        
        progress.setCompletedDays(completedDays);
        progress.setCompletionRate(totalDays > 0 ? (double) completedDays / totalDays * 100 : 0.0);
        progress.setCurrentStreak(habit.getStreak());
        
        return progress;
    }

    /**
     * ENHANCED: Update habit with validation
     */
    @Transactional
    public HabitDto updateHabit(Long id, HabitDto dto) {
        Habit existingHabit = habitRepository.findById(id)
                .orElseThrow(() -> new CustomExceptions.ResourceNotFoundException("Habit with ID " + id + " not found"));

        validateHabitData(dto);
        
        existingHabit.setTitle(dto.getTitle());
        existingHabit.setDescription(dto.getDescription());
        existingHabit.setFrequency(dto.getFrequency());
        
        Habit updatedHabit = habitRepository.save(existingHabit);
        updatedHabit.recalculateStreak();
        habitRepository.save(updatedHabit);
        
        return convertToDto(updatedHabit);
    }

    /**
     * ENHANCED: Delete habit with proper validation
     */
    @Transactional
    public void deleteHabit(Long id) {
        if (!habitRepository.existsById(id)) {
            throw new CustomExceptions.ResourceNotFoundException("Habit with ID " + id + " not found");
        }
        habitRepository.deleteById(id);
    }

    /**
     * VALIDATION: Validate habit data
     */
    private void validateHabitData(HabitDto dto) {
        if (dto.getTitle() == null || dto.getTitle().trim().isEmpty()) {
            throw new CustomExceptions.ValidationException("Habit title cannot be empty");
        }
        
        if (dto.getFrequency() == null || dto.getFrequency().trim().isEmpty()) {
            throw new CustomExceptions.ValidationException("Habit frequency cannot be empty");
        }
        
        String frequency = dto.getFrequency().toLowerCase();
        if (!frequency.equals("daily") && !frequency.equals("weekly")) {
            throw new CustomExceptions.ValidationException("Habit frequency must be either 'daily' or 'weekly'");
        }
    }

    /**
     * CONVERSION: Convert Habit entity to DTO
     */
    private HabitDto convertToDto(Habit habit) {
        HabitDto dto = new HabitDto();
        dto.setId(habit.getId());
        dto.setTitle(habit.getTitle());
        dto.setDescription(habit.getDescription());
        dto.setFrequency(habit.getFrequency());
        dto.setStreak(habit.getStreak());
        dto.setLastCompletionDate(habit.getLastCompletionDate());
        dto.setCreatedDate(habit.getCreatedDate());
        dto.setStreakBroken(habit.isStreakBroken());
        dto.setActive(habit.isActive());
        dto.setCompletionDates(habit.getCompletions().stream()
                .map(HabitCompletion::getCompletionDate)
                .collect(Collectors.toList()));
        return dto;
    }

    /**
     * CONVERSION: Convert DTO to Habit entity
     */
    private Habit convertToEntity(HabitDto dto) {
        Habit habit = new Habit();
        habit.setTitle(dto.getTitle());
        habit.setDescription(dto.getDescription());
        habit.setFrequency(dto.getFrequency());
        habit.setCreatedDate(LocalDate.now());
        habit.setStreak(0);
        habit.setLastCompletionDate(null);
        habit.setActive(dto.isActive());
        return habit;
    }

    /**
     * DTO for streak information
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

    /**
     * DTO for habit progress analytics
     */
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