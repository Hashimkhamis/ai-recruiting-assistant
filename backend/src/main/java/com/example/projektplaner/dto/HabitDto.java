package com.example.projektplaner.dto;

import lombok.Data;
import jakarta.validation.constraints.NotBlank;
import java.time.LocalDate;
import java.util.List;

/**
 * Enhanced HabitDto with complete habit tracking functionality.
 * Combined with friends' completion tracking system.
 * 
 * ARCHITECTURAL IMPROVEMENT: Added fields for complete gamification support:
 * - lastCompletionDate: Track when habit was last completed
 * - createdDate: Track habit creation for analytics
 * - streakBroken: UI indicator for streak status
 * - completionDates: List of all completion dates for detailed tracking
 */
@Data
public class HabitDto {
    private Long id;
    @NotBlank(message = "Titel darf nicht leer sein")
    private String title;
    @NotBlank(message = "Beschreibung darf nicht leer sein")
    private String description;
    private int streak;
    private int xp;
    
    // ENHANCED FIELDS for complete habit functionality
    private LocalDate lastCompletionDate;
    private LocalDate createdDate;
    private boolean streakBroken;
    
    // Friends' completion tracking system - preserved
    private String frequency; // "daily" or "weekly"
    private List<LocalDate> completionDates;
    private boolean active = true; // Whether the habit is active or archived
    
    /**
     * Helper method to check if habit can be completed today
     */
    public boolean canCompleteToday() {
        return lastCompletionDate == null || !lastCompletionDate.isEqual(LocalDate.now());
    }
    
    /**
     * Helper method to get days since last completion
     */
    public long daysSinceLastCompletion() {
        if (lastCompletionDate == null) {
            return createdDate != null ? LocalDate.now().toEpochDay() - createdDate.toEpochDay() : 0;
        }
        return LocalDate.now().toEpochDay() - lastCompletionDate.toEpochDay();
    }
} 