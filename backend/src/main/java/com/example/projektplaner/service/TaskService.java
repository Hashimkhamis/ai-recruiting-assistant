package com.example.projektplaner.service;

import com.example.projektplaner.dto.ProjectDto;
import com.example.projektplaner.dto.SubtaskDto;
import com.example.projektplaner.dto.TaskDto;
import com.example.projektplaner.dto.MemberDto;
import com.example.projektplaner.entities.Status;
import com.example.projektplaner.entities.Subtask;
import com.example.projektplaner.entities.Task;
import com.example.projektplaner.entities.Member;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.SubtaskRepository;
import com.example.projektplaner.repository.TaskRepository;
import com.example.projektplaner.repository.MemberRepository;
import jakarta.transaction.Transactional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class TaskService {

    private final TaskRepository taskRepository;
    private final ProjectRepository projectRepository;
    private final MemberRepository memberRepository;

    @Autowired
    public SubtaskRepository subtaskRepository;

    @Autowired
    public TaskService(TaskRepository taskRepository, ProjectRepository projectRepository, MemberRepository memberRepository) {
        this.taskRepository = taskRepository;
        this.projectRepository = projectRepository;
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
        Task task = convertToEntity(dto);
        Task savedTask = taskRepository.save(task);
        return convertToDto(savedTask);
    }

    @Transactional
    public void deleteTask(Long id) {
        Task task = taskRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Task nicht gefunden"));

        task.getSubtasks().forEach(subtask -> subtask.setTask(null));
        task.getSubtasks().clear();

        taskRepository.delete(task);
    }

    public TaskDto updateTask(Long id, TaskDto dto) {
        Task existing = taskRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Task not found"));

        existing.setTitle(dto.getTitle());
        existing.setDescription(dto.getDescription());
        // Änderung Leif 24.06., Grund: Enum-Umstellung auf Eisenhower-Matrix, robustes Mapping
        try {
            if (dto.getPriority() != null) {
                switch (dto.getPriority().toUpperCase()) {
                    case "DRINGEND_WICHTIG":
                    case "DRINGEND_NICHT_WICHTIG":
                    case "NICHT_DRINGEND_WICHTIG":
                    case "NICHT_DRINGEND_NICHT_WICHTIG":
                        existing.setPriority(com.example.projektplaner.entities.Priority.valueOf(dto.getPriority().toUpperCase()));
                        break;
                    default:
                        existing.setPriority(com.example.projektplaner.entities.Priority.NICHT_DRINGEND_NICHT_WICHTIG);
                }
            } else {
                existing.setPriority(com.example.projektplaner.entities.Priority.NICHT_DRINGEND_NICHT_WICHTIG);
            }
        } catch (Exception e) {
            existing.setPriority(com.example.projektplaner.entities.Priority.NICHT_DRINGEND_NICHT_WICHTIG);
        }
        existing.setStatus(Status.valueOf(dto.getStatus()));
        existing.setDueDate(dto.getDueDate());
        existing.setProject(projectRepository.findById(dto.getProject().getId()).orElseThrow());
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
                        subtask.setStatus(Status.valueOf(subtaskDto.getStatus()));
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
        dto.setPriority(task.getPriority() != null ? task.getPriority().name() : null);
        dto.setStatus(task.getStatus().name());
        dto.setDueDate(task.getDueDate());

        ProjectDto projectDto = new ProjectDto();
        projectDto.setId(task.getProject().getId());
        projectDto.setTitle(task.getProject().getTitle());
        projectDto.setDescription(task.getProject().getDescription());
        projectDto.setStartDate(task.getProject().getStartDate());
        projectDto.setEndDate(task.getProject().getEndDate());
        dto.setProject(projectDto);

        dto.setSubtasks(task.getSubtasks().stream().map(this::convertSubtaskToDto).toList());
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
        // Mapping Priority: Nur gültige Enum-Werte zulassen
        try {
            if (dto.getPriority() != null) {
                switch (dto.getPriority().toUpperCase()) {
                    case "DRINGEND_WICHTIG":
                    case "DRINGEND_NICHT_WICHTIG":
                    case "NICHT_DRINGEND_WICHTIG":
                    case "NICHT_DRINGEND_NICHT_WICHTIG":
                        task.setPriority(com.example.projektplaner.entities.Priority.valueOf(dto.getPriority().toUpperCase()));
                        break;
                    default:
                        // Alte Werte wie "NIEDRIG", "MITTEL", "HOCH" werden auf Default gesetzt
                        task.setPriority(com.example.projektplaner.entities.Priority.NICHT_DRINGEND_NICHT_WICHTIG);
                }
            } else {
                task.setPriority(com.example.projektplaner.entities.Priority.NICHT_DRINGEND_NICHT_WICHTIG);
            }
        } catch (Exception e) {
            task.setPriority(com.example.projektplaner.entities.Priority.NICHT_DRINGEND_NICHT_WICHTIG);
        }
        task.setStatus(Status.valueOf(dto.getStatus()));
        task.setDueDate(dto.getDueDate());
        task.setProject(projectRepository.findById(dto.getProject().getId()).orElseThrow());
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
        dto.setStatus(subtask.getStatus().toString());
        return dto;
    }

    private Subtask convertDtoToSubtask(SubtaskDto dto, Task task) {
        Subtask subtask = new Subtask();
        if (dto.getId() != null && dto.getId() != 0) {
            subtask.setId(dto.getId());
        }
        subtask.setTitle(dto.getTitle());
        subtask.setDescription(dto.getDescription());
        subtask.setStatus(Status.valueOf(dto.getStatus()));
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
}