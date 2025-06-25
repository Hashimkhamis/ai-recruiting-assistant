package com.example.projektplaner.dto;

import lombok.Data;
import jakarta.validation.constraints.NotBlank;

import java.time.LocalDate;
import java.util.List;

@Data
public class HabitDto {
    private Long id;
    @NotBlank(message = "Titel darf nicht leer sein")
    private String title;
    @NotBlank(message = "Beschreibung darf nicht leer sein")
    private String description;
    private int streak;
    private int xp;
    private String frequency; // "daily" or "weekly"
    private List<LocalDate> completionDates;
    private boolean active = true; // Whether the habit is active or archived
} 