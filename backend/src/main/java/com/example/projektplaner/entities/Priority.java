package com.example.projektplaner.entities;

/**
 * Enum für die Eisenhower-Matrix-Priorität.
 * German labels for the four quadrants of the Eisenhower Matrix.
 */
public enum Priority {
    DRINGEND_WICHTIG,           // Urgent & Important (Do First)
    DRINGEND_NICHT_WICHTIG,     // Urgent & Not Important (Schedule)
    NICHT_DRINGEND_WICHTIG,     // Not Urgent & Important (Delegate)
    NICHT_DRINGEND_NICHT_WICHTIG // Not Urgent & Not Important (Delete)
} 