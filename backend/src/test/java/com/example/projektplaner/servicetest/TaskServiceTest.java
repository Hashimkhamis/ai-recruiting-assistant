package com.example.projektplaner.servicetest;

import com.example.projektplaner.dto.TaskDto;
import com.example.projektplaner.entities.Task;
import com.example.projektplaner.entities.Status;
import com.example.projektplaner.exception.CustomExceptions;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.SubtaskRepository;
import com.example.projektplaner.repository.TaskRepository;
import com.example.projektplaner.repository.UserRepository;
import com.example.projektplaner.service.TaskService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * Unit-Tests für TaskService.
 * UPDATED: Fixed constructor to include UserRepository and updated exception expectations.
 */
class TaskServiceTest {
    private TaskRepository taskRepository;
    private ProjectRepository projectRepository;
    private UserRepository userRepository;
    private SubtaskRepository subtaskRepository;
    private TaskService taskService;

    @BeforeEach
    void setUp() {
        taskRepository = Mockito.mock(TaskRepository.class);
        projectRepository = Mockito.mock(ProjectRepository.class);
        userRepository = Mockito.mock(UserRepository.class);
        subtaskRepository = Mockito.mock(SubtaskRepository.class);
        taskService = new TaskService(taskRepository, projectRepository, userRepository);
        taskService.subtaskRepository = subtaskRepository; // Feld ist public
    }

    /**
     * Testet, dass getAllTasks eine Liste von TaskDto zurückgibt,
     * die den Daten aus dem Repository entspricht.
     */
    @Test
    void getAllTasks_returnsDtos() {
        Task task = new Task();
        task.setId(1L);
        task.setTitle("Task1");
        task.setStatus(com.example.projektplaner.entities.Status.TODO); // Status setzen
        com.example.projektplaner.entities.Project project = new com.example.projektplaner.entities.Project();
        project.setId(100L);
        project.setTitle("Testprojekt");
        task.setProject(project);
        when(taskRepository.findAll()).thenReturn(List.of(task));
        List<TaskDto> result = taskService.getAllTasks();
        assertEquals(1, result.size());
        assertEquals("Task1", result.get(0).getTitle());
    }

    /**
     * Testet, dass getAllTasks eine leere Liste zurückgibt, wenn keine Tasks vorhanden sind.
     */
    @Test
    void getAllTasks_returnsEmptyList() {
        when(taskRepository.findAll()).thenReturn(List.of());
        List<TaskDto> result = taskService.getAllTasks();
        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    /**
     * Testet, dass getTaskById ein TaskDto zurückgibt, wenn die Task existiert.
     */
    @Test
    void getTaskById_found() {
        Task task = new Task();
        task.setId(2L);
        task.setTitle("T2");
        task.setStatus(com.example.projektplaner.entities.Status.TODO); // Status setzen
        com.example.projektplaner.entities.Project project = new com.example.projektplaner.entities.Project();
        project.setId(100L);
        project.setTitle("Testprojekt");
        task.setProject(project);
        when(taskRepository.findById(2L)).thenReturn(Optional.of(task));
        TaskDto dto = taskService.getTaskById(2L);
        assertNotNull(dto);
        assertEquals("T2", dto.getTitle());
    }

    /**
     * UPDATED: Testet, dass getTaskById null zurückgibt, wenn die Task nicht existiert.
     */
    @Test
    void getTaskById_notFound_returnsNull() {
        when(taskRepository.findById(123L)).thenReturn(Optional.empty());
        assertNull(taskService.getTaskById(123L));
    }

    /**
     * Testet, dass createTask die Task speichert und ein passendes TaskDto zurückgibt.
     */
    @Test
    void createTask_savesAndReturnsDto() {
        TaskDto dto = new TaskDto();
        dto.setTitle("Neu");
        dto.setDescription("Test description");
        dto.setStatus("TODO"); // Status setzen
        com.example.projektplaner.dto.ProjectDto projectDto = new com.example.projektplaner.dto.ProjectDto();
        projectDto.setId(100L);
        projectDto.setTitle("Testprojekt");
        dto.setProject(projectDto);
        Task saved = new Task();
        saved.setId(5L);
        saved.setTitle("Neu");
        saved.setStatus(com.example.projektplaner.entities.Status.TODO); // Status setzen
        com.example.projektplaner.entities.Project project = new com.example.projektplaner.entities.Project();
        project.setId(100L);
        project.setTitle("Testprojekt");
        saved.setProject(project);
        when(taskRepository.save(any(Task.class))).thenReturn(saved);
        when(projectRepository.findById(100L)).thenReturn(Optional.of(project));
        TaskDto result = taskService.createTask(dto);
        assertEquals(5L, result.getId());
        assertEquals("Neu", result.getTitle());
    }

    /**
     * UPDATED: Testet, dass createTask ValidationException wirft bei leerem Titel.
     */
    @Test
    void createTask_emptyTitle_throwsValidationException() {
        TaskDto dto = new TaskDto();
        dto.setTitle(""); // Empty title
        assertThrows(CustomExceptions.ValidationException.class, 
                     () -> taskService.createTask(dto));
    }

    /**
     * Testet, dass deleteTask die Methode delete des Repositories aufruft,
     * wenn die Task existiert.
     */
    @Test
    void deleteTask_delegatesToRepo() {
        Task task = new Task();
        task.setId(7L);
        when(taskRepository.findById(7L)).thenReturn(Optional.of(task));
        task.setSubtasks(List.of());
        taskService.deleteTask(7L);
        verify(taskRepository).delete(task);
    }

    /**
     * UPDATED: Testet, dass deleteTask ResourceNotFoundException wirft, wenn die Task nicht existiert.
     */
    @Test
    void deleteTask_notFound_throwsResourceNotFoundException() {
        when(taskRepository.findById(999L)).thenReturn(Optional.empty());
        assertThrows(CustomExceptions.ResourceNotFoundException.class, 
                     () -> taskService.deleteTask(999L));
    }
} 