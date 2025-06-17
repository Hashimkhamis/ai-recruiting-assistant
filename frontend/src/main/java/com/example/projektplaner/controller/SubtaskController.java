package com.example.projektplaner.controller;

import com.example.projektplaner.service.SubtaskService;
import com.example.projektplaner.dto.SubtaskDto;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.List;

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
    public SubtaskDto getSubtaskById(@PathVariable Long id) {
        return subtaskService.getSubtaskById(id);
    }

    @PostMapping
    public SubtaskDto createSubtask(@RequestBody SubtaskDto subtaskDto) {
        return subtaskService.createSubtask(subtaskDto);
    }

    @DeleteMapping("/{id}")
    public void deleteSubtask(@PathVariable Long id) {
        subtaskService.deleteSubtask(id);
    }
} 