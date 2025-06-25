package com.example.projektplaner.controller;

import com.example.projektplaner.service.ProjectService;
import com.example.projektplaner.dto.ProjectDto;
import com.example.projektplaner.entities.Role;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.http.ResponseEntity;
import jakarta.validation.Valid;

import java.util.List;

/**
 * REST-Controller für die Verwaltung von Projekten.
 * Bietet Endpunkte zum Abrufen, Erstellen, Löschen und Bearbeiten von Projekten.
 *
 * Ticket #XX: Controller-Logik für Projekt-API
 */
@RestController
@RequestMapping("/api/projects")
public class ProjectController {
    private final ProjectService projectService;

    @Autowired
    public ProjectController(ProjectService projectService) {
        this.projectService = projectService;
    }

    @GetMapping
    public List<ProjectDto> getAllProjects() {
        return projectService.getAllProjects();
    }

    @GetMapping("/{id}")
    public ResponseEntity<ProjectDto> getProjectById(@PathVariable Long id) {
        ProjectDto project = projectService.getProjectById(id);
        if (project == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(project);
    }

    @PostMapping
    public ResponseEntity<ProjectDto> createProject(@Valid @RequestBody ProjectDto projectDto) {
        ProjectDto created = projectService.createProject(projectDto);
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }

    @PostMapping("/{projectId}/users/{userId}/role/{role}")
    public ProjectDto addUserToProject(@PathVariable Long projectId,
                                       @PathVariable Long userId,
                                       @PathVariable String role) {
        try {
            Role parsedRole = Role.valueOf(role.toUpperCase());
            return projectService.addUser(projectId, userId, parsedRole);
        } catch (IllegalArgumentException e) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid Role: " + role);
        }
    }

    @DeleteMapping("/{projectId}/users/{userId}")
    public void removeUserFromProject(@PathVariable Long projectId,
                                      @PathVariable Long userId) {
        projectService.removeUser(projectId, userId);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteProject(@PathVariable Long id) {
        try {
            projectService.deleteProject(id);
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            if ("Projekt nicht gefunden".equals(e.getMessage())) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
            }
            throw e;
        }
    }

    @PutMapping("/{id}")
    public ResponseEntity<ProjectDto> updateProject(@PathVariable Long id, @Valid @RequestBody ProjectDto projectDto) {
        if (projectDto.getId() == null) {
            projectDto.setId(id);
        }
        ProjectDto updated = projectService.updateProject(projectDto);
        return ResponseEntity.ok(updated);
    }
}
