package com.example.projektplaner.service;

import com.example.projektplaner.dto.ProjectDto;
import com.example.projektplaner.dto.TaskDto;
import com.example.projektplaner.entities.Project;
import com.example.projektplaner.entities.Task;
import com.example.projektplaner.repository.ProjectRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class ProjectService {

    private final ProjectRepository projectRepository;

    @Autowired
    public ProjectService(ProjectRepository projectRepository) {
        this.projectRepository = projectRepository;
    }

    public List<ProjectDto> getAllProjects() {
        return projectRepository.findAll().stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    public ProjectDto getProjectById(Long id) {
        Optional<Project> optionalProject = projectRepository.findById(id);
        return optionalProject.map(this::convertToDto).orElse(null);
    }

    public ProjectDto createProject(ProjectDto dto) {
        Project project = convertToEntity(dto);
        Project savedProject = projectRepository.save(project);
        return convertToDto(savedProject);
    }

    public ProjectDto addUser(Long id, ProjectDto dto) {
        // Placeholder for user-adding logic; implement as needed
        return getProjectById(id);
    }

    public void removeUser(Long id, Long uid) {
        // Placeholder for user-removal logic; implement as needed
    }

    public void deleteProject(Long id) {
        projectRepository.deleteById(id);
    }

    private ProjectDto convertToDto(Project project) {
        ProjectDto dto = new ProjectDto();
        dto.setId(project.getId());
        dto.setTitle(project.getTitle());
        dto.setDescription(project.getDescription());
        dto.setStartDate(project.getStartDate());
        dto.setEndDate(project.getEndDate());
        if (project.getTasks() != null) {
            dto.setTasks(project.getTasks().stream()
                    .map(this::mapToTaskDto)
                    .collect(Collectors.toList()));
        }        return dto;
    }

    private Project convertToEntity(ProjectDto dto) {
        Project project = new Project();
        if (dto.getId() != null) {
            project.setId(dto.getId());
        }
        project.setTitle(dto.getTitle());
        project.setDescription(dto.getDescription());
        project.setStartDate(dto.getStartDate());
        project.setEndDate(dto.getEndDate());
        return project;
    }

    private TaskDto mapToTaskDto(Task task) {
        TaskDto dto = new TaskDto();
        dto.setId(task.getId());
        dto.setTitle(task.getTitle());
        dto.setDescription(task.getDescription());
        dto.setDueDate(task.getDueDate());
        dto.setPriority(task.getPriority());
        dto.setStatus(task.getStatus().name());
        return dto;
    }
}