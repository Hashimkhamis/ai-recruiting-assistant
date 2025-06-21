package com.example.projektplaner.dto;

import lombok.Data;
import jakarta.validation.constraints.NotBlank;

@Data
public class HabitDto {
    private Long id;
    @NotBlank(message = "Titel darf nicht leer sein")
    private String title;
    @NotBlank(message = "Beschreibung darf nicht leer sein")
    private String description;
    private int streak;
    private int xp;
} 