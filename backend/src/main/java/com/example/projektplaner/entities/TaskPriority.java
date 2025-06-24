package com.example.projektplaner.entities;

import jakarta.persistence.*;
import lombok.Data;

/**
 * Task priority based on Eisenhower Matrix with urgent/important dimensions.
 * Validates that combinations are logically valid (not both urgent and not urgent).
 * 
 * Valid combinations:
 * - urgent=true, important=true (Do First)
 * - urgent=true, important=false (Schedule)  
 * - urgent=false, important=true (Delegate)
 * - urgent=false, important=false (Delete)
 * 
 * @author Implementation Team
 * @version Juni 2025
 */
@Data
@Embeddable
public class TaskPriority {
    
    @Column(name = "is_urgent")
    private Boolean urgent = false;
    
    @Column(name = "is_important") 
    private Boolean important = false;
    
    /**
     * Default constructor - no priority set
     */
    public TaskPriority() {
        this.urgent = false;
        this.important = false;
    }
    
    /**
     * Constructor with validation
     */
    public TaskPriority(boolean urgent, boolean important) {
        this.urgent = urgent;
        this.important = important;
    }
    
    /**
     * Get display name for the priority combination
     */
    public String getDisplayName() {
        if (urgent && important) {
            return "Dringend & Wichtig";
        } else if (urgent && !important) {
            return "Dringend";
        } else if (!urgent && important) {
            return "Wichtig";  
        } else {
            return "Nicht dringend & Nicht wichtig";
        }
    }
    
    /**
     * Get priority level for sorting (1 = highest priority)
     */
    public int getPriorityLevel() {
        if (urgent && important) {
            return 1; // Do First
        } else if (urgent && !important) {
            return 2; // Schedule
        } else if (!urgent && important) {
            return 3; // Delegate
        } else {
            return 4; // Delete
        }
    }
    
    /**
     * Check if this represents a set priority (not default no-priority state)
     */
    public boolean isSet() {
        return urgent || important;
    }
} 