package com.example.projektplaner.service;

import com.example.projektplaner.dto.ProjectDto;
import com.example.projektplaner.dto.TaskDto;
import com.example.projektplaner.entities.Status;
import com.example.projektplaner.entities.Task;
import com.example.projektplaner.repository.TaskRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
public class TaskService {

    private final TaskRepository taskRepository;

    @Autowired
    public TaskService(TaskRepository taskRepository) {
        this.taskRepository = taskRepository;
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

    public void deleteTask(Long id) {
        taskRepository.deleteById(id);
    }

    private TaskDto convertToDto(Task task) {
        TaskDto dto = new TaskDto();
        dto.setId(task.getId());
        dto.setTitle(task.getTitle());
        dto.setDescription(task.getDescription());
        dto.setPriority(task.getPriority());                 // ✅ wichtig
        dto.setStatus(task.getStatus().name());              // ✅ wichtig
        dto.setDueDate(task.getDueDate());                   // ✅ wichtig

        // falls du schon ProjectDto-Mapping hast:
        ProjectDto projectDto = new ProjectDto();
        projectDto.setId(task.getProject().getId());
        projectDto.setTitle(task.getProject().getTitle());
        projectDto.setDescription(task.getProject().getDescription());
        projectDto.setStartDate(task.getProject().getStartDate());
        projectDto.setEndDate(task.getProject().getEndDate());
        dto.setProject(projectDto);                          // ✅ wichtig

        return dto;
    }

    private Task convertToEntity(TaskDto dto) {
        Task task = new Task();
        task.setId(dto.getId());
        task.setTitle(dto.getTitle());
        task.setDescription(dto.getDescription());
        task.setPriority(dto.getPriority());
        task.setStatus(Status.valueOf(dto.getStatus()));
        task.setDueDate(dto.getDueDate());
        // add other field mappings as needed
        return task;
    }
}