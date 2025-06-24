package com.example.projektplaner.service;

import com.example.projektplaner.dto.ProjectDto;
import com.example.projektplaner.dto.SubtaskDto;
import com.example.projektplaner.dto.TaskDto;
import com.example.projektplaner.dto.MemberDto;
import com.example.projektplaner.entities.Status;
import com.example.projektplaner.entities.Subtask;
import com.example.projektplaner.entities.Task;
import com.example.projektplaner.entities.User;
import com.example.projektplaner.entities.Member;
import com.example.projektplaner.exception.CustomExceptions.ResourceNotFoundException;
import com.example.projektplaner.exception.CustomExceptions.ValidationException;
import com.example.projektplaner.exception.CustomExceptions.UnauthorizedAccessException;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.SubtaskRepository;
import com.example.projektplaner.repository.TaskRepository;
import com.example.projektplaner.repository.UserRepository;
import com.example.projektplaner.repository.MemberRepository;
import jakarta.transaction.Transactional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class TaskService {

    private final TaskRepository taskRepository;
    private final ProjectRepository projectRepository;
    private final UserRepository userRepository;
    private final MemberRepository memberRepository;

    @Autowired
    public SubtaskRepository subtaskRepository;

    @Autowired
    public TaskService(TaskRepository taskRepository, ProjectRepository projectRepository, UserRepository userRepository, MemberRepository memberRepository) {
        this.taskRepository = taskRepository;
        this.projectRepository = projectRepository;
        this.userRepository = userRepository;
        this.memberRepository = memberRepository;
    }

    public List<TaskDto> getAllTasks() {
        return taskRepository.findAll().stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    public TaskDto getTaskById(Long id) {
        Optional<Task> optionalTask = taskRepository.findById(id);
        return optionalTask.map(this::convertToDto).orElse(null);
    }

    public TaskDto createTask(TaskDto dto) {
        // Validate input
        if (dto.getTitle() == null || dto.getTitle().trim().isEmpty()) {
            throw new ValidationException("Task-Titel darf nicht leer sein");
        }
        // ENHANCED: Project is now optional for personal tasks
        // if (dto.getProject() == null || dto.getProject().getId() == null) {
        //     throw new ValidationException("Task muss einem Projekt zugeordnet sein");
        // }
        
        Task task = convertToEntity(dto);
        Task savedTask = taskRepository.save(task);
        return convertToDto(savedTask);
    }

    @Transactional
    public void deleteTask(Long id) {
        Task task = taskRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Task mit ID " + id + " nicht gefunden"));

        task.getSubtasks().forEach(subtask -> subtask.setTask(null));
        task.getSubtasks().clear();

        taskRepository.delete(task);
    }

    public TaskDto updateTask(Long id, TaskDto dto) {
        Task existing = taskRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Task mit ID " + id + " nicht gefunden"));

        existing.setTitle(dto.getTitle());
        existing.setDescription(dto.getDescription());
        
        // MERGED: Enhanced priority handling supporting both TaskPriority and Priority enum
        if (dto.getPriorityObject() != null) {
            // Use TaskPriority object if available (your system)
            existing.setPriority(dto.getPriorityObject());
        } else if (dto.getPriority() != null) {
            // Convert Priority enum string to TaskPriority (their system)
            try {
                switch (dto.getPriority().toUpperCase()) {
                    case "DRINGEND_WICHTIG":
                        existing.setPriority(new com.example.projektplaner.entities.TaskPriority(true, true));
                        break;
                    case "DRINGEND_NICHT_WICHTIG":
                        existing.setPriority(new com.example.projektplaner.entities.TaskPriority(true, false));
                        break;
                    case "NICHT_DRINGEND_WICHTIG":
                        existing.setPriority(new com.example.projektplaner.entities.TaskPriority(false, true));
                        break;
                    case "NICHT_DRINGEND_NICHT_WICHTIG":
                        existing.setPriority(new com.example.projektplaner.entities.TaskPriority(false, false));
                        break;
                    default:
                        existing.setPriority(new com.example.projektplaner.entities.TaskPriority(false, false));
                }
            } catch (Exception e) {
                existing.setPriority(new com.example.projektplaner.entities.TaskPriority(false, false));
            }
        } else {
            // Default priority
            existing.setPriority(new com.example.projektplaner.entities.TaskPriority(false, false));
        }
        
        existing.setStatus(Status.valueOf(dto.getStatus()));
        existing.setDueDate(dto.getDueDate());
        
        // Handle optional project
        if (dto.getProject() != null && dto.getProject().getId() != null) {
            existing.setProject(projectRepository.findById(dto.getProject().getId()).orElseThrow());
        } else {
            existing.setProject(null); // Personal task
        }
        
        // Friends' member system
        if (dto.getOwner() != null) {
            existing.setOwner(memberRepository.findById(dto.getOwner().getId()).orElse(null));
        }
        // Änderung Leif 24.06., Grund: Listen-Fix für modifizierbare Listen (Assignees)
        if (dto.getAssignees() != null) {
            existing.setAssignees(new java.util.ArrayList<>(
                dto.getAssignees().stream()
                    .map(a -> memberRepository.findById(a.getId()).orElse(null))
                    .filter(m -> m != null)
                    .toList()
            ));
        }
        // Änderung Leif 24.06., Grund: Listen-Fix für modifizierbare Listen (Subtasks)
        if (dto.getSubtasks() != null) {
            List<Subtask> updatedSubtasks = dto.getSubtasks().stream()
                    .map(subtaskDto -> {
                        Subtask subtask = new Subtask();
                        if (subtaskDto.getId() != null) {
                            subtask.setId(subtaskDto.getId());
                        }
                        subtask.setTitle(subtaskDto.getTitle());
                        subtask.setDescription(subtaskDto.getDescription());
                        // Note: Subtask no longer has status, using done boolean instead
                        subtask.setDone(subtaskDto.getStatus() != null && subtaskDto.getStatus().equals("DONE"));
                        subtask.setTask(existing);
                        return subtask;
                    }).toList();
            existing.setSubtasks(new java.util.ArrayList<>(updatedSubtasks));
        }

        Task saved = taskRepository.save(existing);
        return convertToDto(saved);
    }

    private TaskDto convertToDto(Task task) {
        TaskDto dto = new TaskDto();
        dto.setId(task.getId());
        dto.setTitle(task.getTitle());
        dto.setDescription(task.getDescription());
        // MERGED: Handle both TaskPriority and Priority enum in DTO conversion
        if (task.getPriority() != null) {
            dto.setPriority(task.getPriority()); // Use TaskPriority setter
        }
        dto.setStatus(task.getStatus().name());
        dto.setDueDate(task.getDueDate());

        // ENHANCED: Handle optional project for personal tasks
        if (task.getProject() != null) {
            ProjectDto projectDto = new ProjectDto();
            projectDto.setId(task.getProject().getId());
            projectDto.setTitle(task.getProject().getTitle());
            projectDto.setDescription(task.getProject().getDescription());
            projectDto.setStartDate(task.getProject().getStartDate());
            projectDto.setEndDate(task.getProject().getEndDate());
            dto.setProject(projectDto);
        } else {
            // Personal task - no project
            dto.setProject(null);
        }

        dto.setSubtasks(task.getSubtasks().stream().map(this::convertSubtaskToDto).toList());

        // PHASE 1: Add assignment information
        if (task.getAssignedUser() != null) {
            dto.setAssignedUserId(task.getAssignedUser().getId());
            dto.setAssignedUserName(task.getAssignedUser().getVorname() + " " + task.getAssignedUser().getNachname());
            dto.setAssignedAt(task.getAssignedAt());
            dto.setAssignmentNotes(task.getAssignmentNotes());
            dto.setAssigned(true);
        } else {
            dto.setAssigned(false);
        }
        
        dto.setOverdue(task.isOverdue());
        dto.setUrgent(task.isUrgent());
        dto.setProgressDescription(task.getProgressDescription());

        // PHASE 2: Add dependency information 🆕
        task.getDependencies().forEach(dep -> {
            dto.getDependencyIds().add(dep.getId());
            dto.getDependencyTitles().add(dep.getTitle());
        });
        
        task.getDependents().forEach(dep -> {
            dto.getDependentIds().add(dep.getId());
            dto.getDependentTitles().add(dep.getTitle());
        });
        
        dto.setBlocked(task.isBlocked());
        dto.setBlockingDependenciesCount(task.getBlockingDependenciesCount());
        dto.setDependentsCount(task.getDependentsCount());
        dto.setCanStart(task.canStart());

        // PHASE 3: Add comment count 🆕
        dto.setCommentCount(task.getComments().size());

        // Friends' member system
        if (task.getOwner() != null) {
            dto.setOwner(mapToMemberDto(task.getOwner()));
        }
        if (task.getAssignees() != null) {
            dto.setAssignees(task.getAssignees().stream().map(this::mapToMemberDto).toList());
        }
        
        return dto;
    }

    private Task convertToEntity(TaskDto dto) {
        Task task = new Task();
        if (dto.getId() != null && dto.getId() != 0) {
            task.setId(dto.getId());
        }
        task.setTitle(dto.getTitle());
        task.setDescription(dto.getDescription());
        
        // MERGED: Handle priority setting for new tasks
        if (dto.getPriorityObject() != null) {
            task.setPriority(dto.getPriorityObject());
        } else {
            // Default priority for new tasks
            task.setPriority(new com.example.projektplaner.entities.TaskPriority(false, false));
        }
        
        task.setStatus(Status.valueOf(dto.getStatus()));
        task.setDueDate(dto.getDueDate());
        
        // ENHANCED: Handle optional project for personal tasks
        if (dto.getProject() != null && dto.getProject().getId() != null) {
            task.setProject(projectRepository.findById(dto.getProject().getId()).orElseThrow());
        } else {
            task.setProject(null); // Personal task
        }
        
        // Friends' member system
        if (dto.getOwner() != null) {
            task.setOwner(memberRepository.findById(dto.getOwner().getId()).orElse(null));
        }
        if (dto.getAssignees() != null) {
            task.setAssignees(dto.getAssignees().stream()
                .map(a -> memberRepository.findById(a.getId()).orElse(null))
                .filter(m -> m != null)
                .toList());
        }
        if (dto.getSubtasks() != null) {
            List<Subtask> subtasks = dto.getSubtasks().stream()
                    .map(stDto -> convertDtoToSubtask(stDto, task))
                    .collect(Collectors.toList());
            task.setSubtasks(subtasks);
        }
        return task;
    }

    private SubtaskDto convertSubtaskToDto(Subtask subtask) {
        SubtaskDto dto = new SubtaskDto();
        dto.setId(subtask.getId());
        dto.setTitle(subtask.getTitle());
        dto.setDescription(subtask.getDescription());
        dto.setStatus(subtask.isDone() ? "DONE" : "TODO");
        return dto;
    }

    private Subtask convertDtoToSubtask(SubtaskDto dto, Task task) {
        Subtask subtask = new Subtask();
        if (dto.getId() != null && dto.getId() != 0) {
            subtask.setId(dto.getId());
        }
        subtask.setTitle(dto.getTitle());
        subtask.setDescription(dto.getDescription());
        subtask.setDone(dto.getStatus() != null && dto.getStatus().equals("DONE"));
        subtask.setTask(task);
        return subtask;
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

    /**
     * PHASE 1: Assign task to a user
     */
    @Transactional
    public TaskDto assignTask(Long taskId, Long userId, String notes) {
        Task task = taskRepository.findById(taskId)
                .orElseThrow(() -> new ResourceNotFoundException("Task mit ID " + taskId + " nicht gefunden"));
        
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User mit ID " + userId + " nicht gefunden"));
        
        // Validate that user is a member of the project (if task has a project)
        if (task.getProject() != null) {
            boolean isMember = task.getProject().getMembers().stream()
                    .anyMatch(member -> member.getUser().getId().equals(userId));
            
            if (!isMember) {
                throw new UnauthorizedAccessException("User ist kein Mitglied des Projekts");
            }
        }
        // For personal tasks, any user can be assigned
        
        task.assignTo(user, notes);
        Task savedTask = taskRepository.save(task);
        return convertToDto(savedTask);
    }

    /**
     * PHASE 1: Unassign task from current user
     */
    @Transactional
    public TaskDto unassignTask(Long taskId) {
        Task task = taskRepository.findById(taskId)
                .orElseThrow(() -> new ResourceNotFoundException("Task mit ID " + taskId + " nicht gefunden"));
        
        task.unassign();
        Task savedTask = taskRepository.save(task);
        return convertToDto(savedTask);
    }

    /**
     * PHASE 1: Get tasks assigned to a specific user
     */
    public List<TaskDto> getTasksAssignedToUser(Long userId) {
        if (!userRepository.existsById(userId)) {
            throw new ResourceNotFoundException("User mit ID " + userId + " nicht gefunden");
        }
        
        return taskRepository.findAll().stream()
                .filter(task -> task.getAssignedUser() != null && task.getAssignedUser().getId().equals(userId))
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    /**
     * PHASE 1: Get unassigned tasks for a project
     */
    public List<TaskDto> getUnassignedTasksForProject(Long projectId) {
        if (!projectRepository.existsById(projectId)) {
            throw new ResourceNotFoundException("Projekt mit ID " + projectId + " nicht gefunden");
        }
        
        return taskRepository.findAll().stream()
                .filter(task -> task.getProject() != null && task.getProject().getId().equals(projectId) && task.getAssignedUser() == null)
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    /**
     * ENHANCED: Get personal tasks (tasks without project)
     */
    public List<TaskDto> getPersonalTasks() {
        return taskRepository.findAll().stream()
                .filter(task -> task.getProject() == null)
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    // PHASE 2: Dependencies Management Methods 🆕

    /**
     * Add a dependency between tasks (dependentTaskId depends on dependencyTaskId)
     */
    @Transactional
    public TaskDto addTaskDependency(Long dependentTaskId, Long dependencyTaskId) {
        Task dependentTask = taskRepository.findById(dependentTaskId)
                .orElseThrow(() -> new ResourceNotFoundException("Dependent task mit ID " + dependentTaskId + " nicht gefunden"));
        
        Task dependencyTask = taskRepository.findById(dependencyTaskId)
                .orElseThrow(() -> new ResourceNotFoundException("Dependency task mit ID " + dependencyTaskId + " nicht gefunden"));
        
        // Validate tasks are in the same project (or both are personal tasks)
        if (dependentTask.getProject() != null && dependencyTask.getProject() != null) {
            if (!dependentTask.getProject().getId().equals(dependencyTask.getProject().getId())) {
                throw new ValidationException("Tasks müssen im selben Projekt sein");
            }
        } else if (dependentTask.getProject() != null || dependencyTask.getProject() != null) {
            throw new ValidationException("Projekt-Tasks können nicht von persönlichen Tasks abhängen und umgekehrt");
        }
        // Both are personal tasks - allowed
        
        try {
            dependentTask.addDependency(dependencyTask);
            Task savedTask = taskRepository.save(dependentTask);
            return convertToDto(savedTask);
        } catch (IllegalArgumentException e) {
            throw new ValidationException(e.getMessage());
        }
    }

    /**
     * Remove a dependency between tasks
     */
    @Transactional
    public TaskDto removeTaskDependency(Long dependentTaskId, Long dependencyTaskId) {
        Task dependentTask = taskRepository.findById(dependentTaskId)
                .orElseThrow(() -> new ResourceNotFoundException("Dependent task mit ID " + dependentTaskId + " nicht gefunden"));
        
        Task dependencyTask = taskRepository.findById(dependencyTaskId)
                .orElseThrow(() -> new ResourceNotFoundException("Dependency task mit ID " + dependencyTaskId + " nicht gefunden"));
        
        dependentTask.removeDependency(dependencyTask);
        Task savedTask = taskRepository.save(dependentTask);
        return convertToDto(savedTask);
    }

    /**
     * Get all blocked tasks in a project (tasks that cannot start due to dependencies)
     */
    public List<TaskDto> getBlockedTasksForProject(Long projectId) {
        if (!projectRepository.existsById(projectId)) {
            throw new ResourceNotFoundException("Projekt mit ID " + projectId + " nicht gefunden");
        }
        
        return taskRepository.findAll().stream()
                .filter(task -> task.getProject() != null && task.getProject().getId().equals(projectId))
                .filter(Task::isBlocked)
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    /**
     * Get all tasks ready to start in a project (no blocking dependencies)
     */
    public List<TaskDto> getReadyTasksForProject(Long projectId) {
        if (!projectRepository.existsById(projectId)) {
            throw new ResourceNotFoundException("Projekt mit ID " + projectId + " nicht gefunden");
        }
        
        return taskRepository.findAll().stream()
                .filter(task -> task.getProject() != null && task.getProject().getId().equals(projectId))
                .filter(Task::canStart)
                .filter(task -> task.getStatus() != Status.CLOSED)
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    /**
     * Get task dependency graph for a project (for visualization)
     */
    public List<TaskDto> getTaskDependencyGraph(Long projectId) {
        if (!projectRepository.existsById(projectId)) {
            throw new ResourceNotFoundException("Projekt mit ID " + projectId + " nicht gefunden");
        }
        
        return taskRepository.findAll().stream()
                .filter(task -> task.getProject() != null && task.getProject().getId().equals(projectId))
                .filter(task -> !task.getDependencies().isEmpty() || !task.getDependents().isEmpty())
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }
}