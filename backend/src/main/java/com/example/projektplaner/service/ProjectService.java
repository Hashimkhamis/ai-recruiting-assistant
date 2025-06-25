package com.example.projektplaner.service;

import com.example.projektplaner.dto.MemberDto;
import com.example.projektplaner.dto.ProjectDto;
import com.example.projektplaner.dto.TaskDto;
import com.example.projektplaner.entities.Member;
import com.example.projektplaner.entities.Project;
import com.example.projektplaner.entities.Task;
import com.example.projektplaner.entities.User;
import com.example.projektplaner.entities.Role;
import com.example.projektplaner.entities.ProjectStatus;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.UserRepository;
import com.example.projektplaner.exception.CustomExceptions.*;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class ProjectService {

    private final ProjectRepository projectRepository;
    private final UserRepository userRepository;

    @Autowired
    public ProjectService(ProjectRepository projectRepository, UserRepository userRepository) {
        this.projectRepository = projectRepository;
        this.userRepository = userRepository;
    }

    public List<ProjectDto> getAllProjects() {
        return projectRepository.findAll().stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    public ProjectDto getProjectById(Long id) {
        Optional<Project> optionalProject = projectRepository.findById(id);
        return optionalProject.map(this::convertToDto)
                .orElseThrow(() -> new ResourceNotFoundException("Project not found with id: " + id));
    }

    public ProjectDto createProject(ProjectDto dto) {
        // Validate input
        if (dto.getTitle() == null || dto.getTitle().trim().isEmpty()) {
            throw new ValidationException("Project title cannot be empty");
        }
        
        Project project = convertToEntity(dto);
        Project savedProject = projectRepository.save(project);
        return convertToDto(savedProject);
    }

    public ProjectDto addUser(Long projectId, Long userId, Role role) {
        Optional<Project> projectOpt = projectRepository.findById(projectId);
        Optional<User> userOpt = userRepository.findById(userId);
        if (projectOpt.isPresent() && userOpt.isPresent()) {
            Project project = projectOpt.get();
            User user = userOpt.get();
            
            // Check if user is already a member
            boolean alreadyMember = project.getMembers().stream()
                    .anyMatch(member -> member.getUser().getId().equals(userId));
            
            if (!alreadyMember) {
                Member member = new Member(user, project, role);
                project.getMembers().add(member);
                Project updated = projectRepository.save(project);
                return convertToDto(updated);
            }
        }
        return null;
    }

    public void removeUser(Long projectId, Long userId) {
        Optional<Project> projectOpt = projectRepository.findById(projectId);
        if (projectOpt.isPresent()) {
            Project project = projectOpt.get();
            
            // Remove member from project
            project.getMembers().removeIf(member -> member.getUser().getId().equals(userId));
            projectRepository.save(project);
        }
    }

    public void deleteProject(Long id) {
        if (!projectRepository.existsById(id)) {
            throw new ResourceNotFoundException("Project not found with id: " + id);
        }
        projectRepository.deleteById(id);
    }

    public ProjectDto updateProject(ProjectDto dto) {
        if (dto.getId() == null) throw new RuntimeException("Project ID required");
        Project project = projectRepository.findById(dto.getId())
                .orElseThrow(() -> new RuntimeException("Project not found"));
        project.setTitle(dto.getTitle());
        project.setDescription(dto.getDescription());
        project.setStartDate(dto.getStartDate());
        project.setEndDate(dto.getEndDate());
        if (dto.getStatus() != null) {
            try {
                project.setStatus(ProjectStatus.valueOf(dto.getStatus()));
            } catch (IllegalArgumentException e) {
                project.setStatus(ProjectStatus.ACTIVE);
            }
        }
        Project saved = projectRepository.save(project);
        return convertToDto(saved);
    }

    private ProjectDto convertToDto(Project project) {
        ProjectDto dto = new ProjectDto();
        dto.setId(project.getId());
        dto.setTitle(project.getTitle());
        dto.setDescription(project.getDescription());
        dto.setStartDate(project.getStartDate());
        dto.setEndDate(project.getEndDate());
        if (project.getStatus() != null) {
            dto.setStatus(project.getStatus().name());
        } else {
            dto.setStatus(ProjectStatus.ACTIVE.name());
        }

        if (project.getTasks() != null) {
            dto.setTasks(project.getTasks().stream()
                    .map(this::mapToTaskDto)
                    .collect(Collectors.toList()));
        }

        if (project.getMembers() != null) {
            dto.setMembers(project.getMembers().stream()
                    .map(this::mapToMemberDto)
                    .collect(Collectors.toList()));
        }

        return dto;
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
        if (dto.getStatus() != null) {
            try {
                project.setStatus(ProjectStatus.valueOf(dto.getStatus()));
            } catch (IllegalArgumentException e) {
                project.setStatus(ProjectStatus.ACTIVE);
            }
        } else {
            project.setStatus(ProjectStatus.ACTIVE);
        }
        return project;
    }

    private TaskDto mapToTaskDto(Task task) {
        TaskDto dto = new TaskDto();
        dto.setId(task.getId());
        dto.setTitle(task.getTitle());
        dto.setDescription(task.getDescription());
        dto.setDueDate(task.getDueDate());
        dto.setPriority(task.getPriority() != null ? task.getPriority().name() : "NICHT_DRINGEND_NICHT_WICHTIG");
        dto.setStatus(task.getStatus().name());
        return dto;
    }

    private MemberDto mapToMemberDto(Member member) {
        MemberDto dto = new MemberDto();
        dto.setId(member.getId());
        dto.setProjectId(member.getProject().getId());
        dto.setUserId(member.getUser().getId());
        dto.setVorname(member.getUser().getVorname());
        dto.setNachname(member.getUser().getNachname());
        dto.setEmail(member.getUser().getEmail());
        dto.setRole(member.getRole().name());
        return dto;
    }
}
