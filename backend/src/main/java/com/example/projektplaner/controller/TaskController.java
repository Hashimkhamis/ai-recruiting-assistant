package com.example.projektplaner.controller;

import com.example.projektplaner.service.TaskService;
import com.example.projektplaner.dto.TaskDto;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;
import org.springframework.http.ResponseEntity;
import org.springframework.http.HttpStatus;
import jakarta.validation.Valid;

/**
 * Enhanced TaskController with task assignment (Phase 1) and dependencies (Phase 2).
 * 
 * PHASE 1 FEATURES: ✅ Task assignment system with comprehensive endpoints
 * PHASE 2 FEATURES: 🆕 Task dependencies and workflow management
 */
@RestController
@RequestMapping("/api/tasks")
public class TaskController {
    private final TaskService taskService;

    @Autowired
    public TaskController(TaskService taskService) {
        this.taskService = taskService;
    }

    @GetMapping
    public List<TaskDto> getAllTasks() {
        return taskService.getAllTasks();
    }

    @GetMapping("/{id}")
    public ResponseEntity<TaskDto> getTaskById(@PathVariable Long id) {
        TaskDto task = taskService.getTaskById(id);
        if (task == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
        return ResponseEntity.ok(task);
    }

    /**
     * PHASE 1: Get tasks assigned to a specific user
     */
    @GetMapping("/assigned/user/{userId}")
    public ResponseEntity<List<TaskDto>> getTasksAssignedToUser(@PathVariable Long userId) {
        try {
            List<TaskDto> tasks = taskService.getTasksAssignedToUser(userId);
            return ResponseEntity.ok(tasks);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
    }

    /**
     * PHASE 1: Get unassigned tasks for a project
     */
    @GetMapping("/unassigned/project/{projectId}")
    public ResponseEntity<List<TaskDto>> getUnassignedTasksForProject(@PathVariable Long projectId) {
        try {
            List<TaskDto> tasks = taskService.getUnassignedTasksForProject(projectId);
            return ResponseEntity.ok(tasks);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
    }

    /**
     * ENHANCED: Get personal tasks (tasks without project)
     */
    @GetMapping("/personal")
    public ResponseEntity<List<TaskDto>> getPersonalTasks() {
        try {
            List<TaskDto> tasks = taskService.getPersonalTasks();
            return ResponseEntity.ok(tasks);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).build();
        }
    }

    /**
     * PHASE 1: Assign task to a user
     */
    @PostMapping("/{taskId}/assign/{userId}")
    public ResponseEntity<TaskDto> assignTask(
            @PathVariable Long taskId, 
            @PathVariable Long userId,
            @RequestBody(required = false) Map<String, String> body) {
        try {
            String notes = body != null ? body.get("notes") : null;
            TaskDto assigned = taskService.assignTask(taskId, userId, notes);
            return ResponseEntity.ok(assigned);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).build();
        }
    }

    /**
     * PHASE 1: Unassign task from current user
     */
    @PostMapping("/{taskId}/unassign")
    public ResponseEntity<TaskDto> unassignTask(@PathVariable Long taskId) {
        try {
            TaskDto unassigned = taskService.unassignTask(taskId);
            return ResponseEntity.ok(unassigned);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
    }

    @PostMapping
    public ResponseEntity<TaskDto> createTask(@Valid @RequestBody TaskDto taskDto) {
        TaskDto created = taskService.createTask(taskDto);
        return ResponseEntity.ok(created);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteTask(@PathVariable Long id) {
        taskService.deleteTask(id);
        return ResponseEntity.ok().build();
    }

    @PutMapping("/{id}")
    public ResponseEntity<TaskDto> updateTask(@PathVariable Long id, @Valid @RequestBody TaskDto taskDto) {
        taskDto.setId(id);
        TaskDto updated = taskService.updateTask(id, taskDto);
        if (updated == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
        return ResponseEntity.ok(updated);
    }

    // PHASE 2: Dependencies Management Endpoints 🆕

    /**
     * Add a dependency between tasks
     */
    @PostMapping("/{dependentTaskId}/dependencies/{dependencyTaskId}")
    public ResponseEntity<TaskDto> addTaskDependency(
            @PathVariable Long dependentTaskId, 
            @PathVariable Long dependencyTaskId) {
        try {
            TaskDto updatedTask = taskService.addTaskDependency(dependentTaskId, dependencyTaskId);
            return ResponseEntity.ok(updatedTask);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).build();
        }
    }

    /**
     * Remove a dependency between tasks
     */
    @DeleteMapping("/{dependentTaskId}/dependencies/{dependencyTaskId}")
    public ResponseEntity<TaskDto> removeTaskDependency(
            @PathVariable Long dependentTaskId, 
            @PathVariable Long dependencyTaskId) {
        try {
            TaskDto updatedTask = taskService.removeTaskDependency(dependentTaskId, dependencyTaskId);
            return ResponseEntity.ok(updatedTask);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
    }

    /**
     * Get all blocked tasks for a project
     */
    @GetMapping("/blocked/project/{projectId}")
    public ResponseEntity<List<TaskDto>> getBlockedTasks(@PathVariable Long projectId) {
        try {
            List<TaskDto> blockedTasks = taskService.getBlockedTasksForProject(projectId);
            return ResponseEntity.ok(blockedTasks);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
    }

    /**
     * Get all tasks ready to start for a project
     */
    @GetMapping("/ready/project/{projectId}")
    public ResponseEntity<List<TaskDto>> getReadyTasks(@PathVariable Long projectId) {
        try {
            List<TaskDto> readyTasks = taskService.getReadyTasksForProject(projectId);
            return ResponseEntity.ok(readyTasks);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
    }

    /**
     * Get task dependency graph for a project
     */
    @GetMapping("/dependencies/project/{projectId}")
    public ResponseEntity<List<TaskDto>> getTaskDependencyGraph(@PathVariable Long projectId) {
        try {
            List<TaskDto> dependencyGraph = taskService.getTaskDependencyGraph(projectId);
            return ResponseEntity.ok(dependencyGraph);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
    }
} 