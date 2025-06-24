package com.example.projektplaner.servicetest;

import com.example.projektplaner.dto.TaskDto;
import com.example.projektplaner.entities.Task;
import com.example.projektplaner.entities.Status;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.SubtaskRepository;
import com.example.projektplaner.repository.TaskRepository;
import com.example.projektplaner.repository.UserRepository;
import com.example.projektplaner.service.TaskService;
import com.example.projektplaner.dto.MemberDto;
import com.example.projektplaner.entities.Member;
import com.example.projektplaner.entities.Role;
import com.example.projektplaner.repository.MemberRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * Unit-Tests für TaskService.
 * Testet die wichtigsten CRUD-Methoden mit Mockito.
 */
class TaskServiceTest {
    private TaskRepository taskRepository;
    private ProjectRepository projectRepository;
    private SubtaskRepository subtaskRepository;
    private MemberRepository memberRepository;
    private UserRepository userRepository;
    private TaskService taskService;

    @BeforeEach
    void setUp() {
        taskRepository = Mockito.mock(TaskRepository.class);
        projectRepository = Mockito.mock(ProjectRepository.class);
        subtaskRepository = Mockito.mock(SubtaskRepository.class);
        memberRepository = Mockito.mock(MemberRepository.class);
        userRepository = Mockito.mock(UserRepository.class);
        taskService = new TaskService(taskRepository, projectRepository, userRepository, memberRepository);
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
        project.setDescription("Beschreibung");
        project.setStartDate(java.time.LocalDate.now());
        project.setEndDate(java.time.LocalDate.now());
        task.setProject(project);
        com.example.projektplaner.entities.User user = new com.example.projektplaner.entities.User("Max", "Mustermann", "max@test.de", "pw");
        user.setVorname("Max");
        user.setNachname("Mustermann");
        user.setEmail("max@test.de");
        Member owner = new Member();
        owner.setId(1L);
        owner.setRole(Role.OWNER);
        owner.setProject(project);
        owner.setUser(user);
        task.setOwner(owner);
        task.setAssignees(new java.util.ArrayList<>());
        task.setSubtasks(new java.util.ArrayList<>());
        when(memberRepository.findById(1L)).thenReturn(Optional.of(owner));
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
        project.setDescription("Beschreibung");
        project.setStartDate(java.time.LocalDate.now());
        project.setEndDate(java.time.LocalDate.now());
        task.setProject(project);
        com.example.projektplaner.entities.User user = new com.example.projektplaner.entities.User("Max", "Mustermann", "max@test.de", "pw");
        user.setVorname("Max");
        user.setNachname("Mustermann");
        user.setEmail("max@test.de");
        Member owner = new Member();
        owner.setId(1L);
        owner.setRole(Role.OWNER);
        owner.setProject(project);
        owner.setUser(user);
        task.setOwner(owner);
        task.setAssignees(new java.util.ArrayList<>());
        task.setSubtasks(new java.util.ArrayList<>());
        when(memberRepository.findById(1L)).thenReturn(Optional.of(owner));
        when(taskRepository.findById(2L)).thenReturn(Optional.of(task));
        TaskDto dto = taskService.getTaskById(2L);
        assertNotNull(dto);
        assertEquals("T2", dto.getTitle());
    }

    /**
     * Testet, dass getTaskById null zurückgibt, wenn die Task nicht existiert.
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
        dto.setStatus("TODO"); // Status setzen
        com.example.projektplaner.dto.ProjectDto projectDto = new com.example.projektplaner.dto.ProjectDto();
        projectDto.setId(100L);
        projectDto.setTitle("Testprojekt");
        projectDto.setDescription("Beschreibung");
        projectDto.setStartDate(java.time.LocalDate.now());
        projectDto.setEndDate(java.time.LocalDate.now());
        dto.setProject(projectDto);
        MemberDto ownerDto = new MemberDto();
        ownerDto.setId(1L);
        ownerDto.setRole("OWNER");
        dto.setOwner(ownerDto);
        MemberDto assigneeDto = new MemberDto();
        assigneeDto.setId(2L);
        assigneeDto.setRole("MEMBER");
        dto.setAssignees(List.of(assigneeDto));
        Task saved = new Task();
        saved.setId(5L);
        saved.setTitle("Neu");
        saved.setStatus(com.example.projektplaner.entities.Status.TODO); // Status setzen
        com.example.projektplaner.entities.Project project = new com.example.projektplaner.entities.Project();
        project.setId(100L);
        project.setTitle("Testprojekt");
        project.setDescription("Beschreibung");
        project.setStartDate(java.time.LocalDate.now());
        project.setEndDate(java.time.LocalDate.now());
        saved.setProject(project);
        com.example.projektplaner.entities.User user = new com.example.projektplaner.entities.User("Max", "Mustermann", "max@test.de", "pw");
        user.setVorname("Max");
        user.setNachname("Mustermann");
        user.setEmail("max@test.de");
        Member owner = new Member();
        owner.setId(1L);
        owner.setRole(Role.OWNER);
        owner.setProject(project);
        owner.setUser(user);
        Member assignee = new Member();
        assignee.setId(2L);
        assignee.setRole(Role.MEMBER);
        assignee.setProject(project);
        assignee.setUser(user);
        saved.setOwner(owner);
        saved.setAssignees(List.of(assignee));
        saved.setSubtasks(new java.util.ArrayList<>());
        when(memberRepository.findById(1L)).thenReturn(Optional.of(owner));
        when(memberRepository.findById(2L)).thenReturn(Optional.of(assignee));
        when(taskRepository.save(any(Task.class))).thenReturn(saved);
        when(projectRepository.findById(100L)).thenReturn(Optional.of(project));
        TaskDto result = taskService.createTask(dto);
        assertEquals(5L, result.getId());
        assertEquals("Neu", result.getTitle());
        assertNotNull(result.getOwner());
        assertEquals(1L, result.getOwner().getId());
        assertEquals("OWNER", result.getOwner().getRole());
        assertNotNull(result.getAssignees());
        assertEquals(1, result.getAssignees().size());
        assertEquals(2L, result.getAssignees().get(0).getId());
    }

    /**
     * Testet, dass deleteTask die Methode delete des Repositories aufruft,
     * wenn die Task existiert.
     */
    @Test
    void deleteTask_delegatesToRepo() {
        Task task = new Task();
        task.setId(7L);
        com.example.projektplaner.entities.Project project = new com.example.projektplaner.entities.Project();
        project.setId(100L);
        project.setTitle("Testprojekt");
        project.setDescription("Beschreibung");
        project.setStartDate(java.time.LocalDate.now());
        project.setEndDate(java.time.LocalDate.now());
        task.setProject(project);
        com.example.projektplaner.entities.User user = new com.example.projektplaner.entities.User("Max", "Mustermann", "max@test.de", "pw");
        user.setVorname("Max");
        user.setNachname("Mustermann");
        user.setEmail("max@test.de");
        Member owner = new Member();
        owner.setId(1L);
        owner.setRole(Role.OWNER);
        owner.setProject(project);
        owner.setUser(user);
        task.setOwner(owner);
        task.setAssignees(new java.util.ArrayList<>());
        task.setSubtasks(new java.util.ArrayList<>());
        when(memberRepository.findById(1L)).thenReturn(Optional.of(owner));
        when(taskRepository.findById(7L)).thenReturn(Optional.of(task));
        task.setSubtasks(List.of());
        taskService.deleteTask(7L);
        verify(taskRepository).delete(task);
    }

    /**
     * Testet, dass deleteTask eine Exception wirft, wenn die Task nicht existiert.
     */
    @Test
    void deleteTask_notFound_throwsException() {
        when(taskRepository.findById(999L)).thenReturn(Optional.empty());
        assertThrows(RuntimeException.class, () -> taskService.deleteTask(999L));
    }
} 