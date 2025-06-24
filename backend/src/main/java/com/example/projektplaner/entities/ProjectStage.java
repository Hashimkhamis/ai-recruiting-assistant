package com.example.projektplaner.entities;

/**
 * Project stage enumeration following the new requirements.
 * Fixed three values without dynamic expansion capability.
 * 
 * @author Implementation Team
 * @version Juni 2025
 */
public enum ProjectStage {
    ACTIVE("Aktiv"),
    ARCHIVED("Archiviert"), 
    COMPLETED("Abgeschlossen");

    private final String displayName;

    ProjectStage(String displayName) {
        this.displayName = displayName;
    }

    public String getDisplayName() {
        return displayName;
    }

    @Override
    public String toString() {
        return displayName;
    }
} 