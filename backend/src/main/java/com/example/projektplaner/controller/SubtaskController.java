package com.example.projektplaner.controller;

import com.example.projektplaner.service.SubtaskService;
import com.example.projektplaner.dto.SubtaskDto;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.http.HttpStatus;
import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/subtasks")
public class SubtaskController {
    private final SubtaskService subtaskService;

    @Autowired
    public SubtaskController(SubtaskService subtaskService) {
        this.subtaskService = subtaskService;
    }

    @GetMapping
    public List<SubtaskDto> getAllSubtasks() {
        return subtaskService.getAllSubtasks();
    }

    @GetMapping("/{id}")
    public ResponseEntity<SubtaskDto> getSubtaskById(@PathVariable Long id) {
        SubtaskDto subtask = subtaskService.getSubtaskById(id);
        if (subtask == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
        return ResponseEntity.ok(subtask);
    }

    @PostMapping
    public ResponseEntity<SubtaskDto> createSubtask(@Valid @RequestBody SubtaskDto subtaskDto) {
        SubtaskDto created = subtaskService.createSubtask(subtaskDto);
        return ResponseEntity.ok(created);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteSubtask(@PathVariable Long id) {
        try {
            subtaskService.deleteSubtask(id);
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            if ("Subtask nicht gefunden".equals(e.getMessage())) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
            }
            throw e;
        }
    }
} 