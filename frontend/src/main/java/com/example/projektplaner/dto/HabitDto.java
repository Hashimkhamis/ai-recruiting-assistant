package com.example.projektplaner.dto;

public class HabitDto {
    private Long id;
    private String title;
    private String description;
    private int streak;
    private int xp;
    // Getter und Setter
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public int getStreak() { return streak; }
    public void setStreak(int streak) { this.streak = streak; }
    public int getXp() { return xp; }
    public void setXp(int xp) { this.xp = xp; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
} 