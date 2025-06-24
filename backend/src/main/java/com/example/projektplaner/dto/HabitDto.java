package com.example.projektplaner.dto;

import lombok.Data;
import jakarta.validation.constraints.NotBlank;
import java.time.LocalDate;

/**
 * Enhanced HabitDto with complete habit tracking functionality.
 * 
 * ARCHITECTURAL IMPROVEMENT: Added fields for complete gamification support:
 * - lastCompletionDate: Track when habit was last completed
 * - createdDate: Track habit creation for analytics
 * - streakBroken: UI indicator for streak status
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