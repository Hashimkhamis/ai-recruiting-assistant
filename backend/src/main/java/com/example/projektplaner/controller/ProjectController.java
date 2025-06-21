package com.example.projektplaner.controller;

import com.example.projektplaner.service.ProjectService;
import com.example.projektplaner.dto.ProjectDto;
import com.example.projektplaner.entities.Role;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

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
    public ProjectDto getProjectById(@PathVariable Long id) {
        return projectService.getProjectById(id);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ProjectDto createProject(@RequestBody ProjectDto projectDto) {
        return projectService.createProject(projectDto);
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
    public void deleteProject(@PathVariable Long id) {
        projectService.deleteProject(id);
    }
}
