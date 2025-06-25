package com.example.projektplaner.controller;

import com.example.projektplaner.service.HabitService;
import com.example.projektplaner.dto.HabitDto;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.security.Principal;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.http.HttpStatus;
import jakarta.validation.Valid;
import java.time.LocalDate;

@RestController
@RequestMapping("/api/habits")
public class HabitController {
    private final HabitService habitService;

    @Autowired
    public HabitController(HabitService habitService) {
        this.habitService = habitService;
    }

    @GetMapping
    public List<HabitDto> getAllHabits(Principal principal) {
        return habitService.getAllHabitsForUser(principal.getName());
    }

    @GetMapping("/{id}")
    public ResponseEntity<HabitDto> getHabitById(@PathVariable Long id, Principal principal) {
        try {
            HabitDto habit = habitService.getHabitById(id, principal.getName());
            return ResponseEntity.ok(habit);
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
    }

    @PostMapping
    public ResponseEntity<HabitDto> createHabit(@Valid @RequestBody HabitDto habitDto, Principal principal) {
        HabitDto created = habitService.createHabit(habitDto, principal.getName());
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteHabit(@PathVariable Long id, Principal principal) {
        try {
            habitService.deleteHabit(id, principal.getName());
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
    }

    @PostMapping("/{id}/complete")
    public ResponseEntity<Void> completeHabit(@PathVariable Long id, Principal principal) {
        try {
            habitService.completeHabit(id, principal.getName());
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
    }

    @PostMapping("/{id}/activate")
    public ResponseEntity<Void> activateHabit(@PathVariable Long id, Principal principal) {
        try {
            habitService.activateHabit(id, principal.getName());
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
    }

    @PostMapping("/{id}/complete/{date}")
    public ResponseEntity<Void> completeHabitForDate(
            @PathVariable Long id, 
            @PathVariable String date, 
            Principal principal) {
        try {
            LocalDate completionDate = LocalDate.parse(date);
            habitService.completeHabitForDate(id, completionDate, principal.getName());
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).build();
        }
    }

    @DeleteMapping("/{id}/complete/{date}")
    public ResponseEntity<Void> removeHabitCompletionForDate(
            @PathVariable Long id, 
            @PathVariable String date, 
            Principal principal) {
        try {
            LocalDate completionDate = LocalDate.parse(date);
            habitService.removeHabitCompletionForDate(id, completionDate, principal.getName());
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).build();
        }
    }

    @PutMapping("/{id}")
    public ResponseEntity<HabitDto> updateHabit(@PathVariable Long id, @Valid @RequestBody HabitDto habitDto, Principal principal) {
        try {
            HabitDto updated = habitService.updateHabit(id, habitDto, principal.getName());
            return ResponseEntity.ok(updated);
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
    }
} 