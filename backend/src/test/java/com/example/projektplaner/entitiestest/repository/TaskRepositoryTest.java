package com.example.projektplaner.entitiestest.repository;

import com.example.projektplaner.entities.Project;
import com.example.projektplaner.entities.Status;
import com.example.projektplaner.entities.Task;
import com.example.projektplaner.entities.User;
import com.example.projektplaner.entities.Member;
import com.example.projektplaner.entities.Role;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.TaskRepository;
import com.example.projektplaner.repository.UserRepository;
import com.example.projektplaner.repository.MemberRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@ActiveProfiles("test")
public class TaskRepositoryTest {

    @Autowired
    private TaskRepository taskRepository;

    @Autowired
    private ProjectRepository projectRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private MemberRepository memberRepository;

    private Project createTestProject() {
        Project project = new Project("Testprojekt", "Beschreibung", LocalDate.now(), LocalDate.now());
        return projectRepository.save(project);
    }

    @Test
    @Transactional
    public void testCreateTask() {
        Project project = createTestProject();
        User ownerUser = new User("Max", "Mustermann", "max@test.de", "pw");
        ownerUser.setVorname("Max");
        ownerUser.setNachname("Mustermann");
        ownerUser.setEmail("max@test.de");
        userRepository.save(ownerUser);
        Member owner = new Member(ownerUser, project, Role.OWNER);
        memberRepository.save(owner);
        Task task = new Task();
        task.setTitle("Task 1");
        task.setDescription("Beschreibung der Task 1");
        task.setStatus(Status.TODO);
        task.setProject(project);
        task.setOwner(owner);
        task.setAssignees(new ArrayList<>());

        Task savedTask = taskRepository.save(task);

        assertNotNull(savedTask.getId(), "Task-ID sollte nach dem Speichern existieren.");
        assertEquals("Task 1", savedTask.getTitle());
        assertEquals(Status.TODO, savedTask.getStatus());
        assertEquals(project.getId(), savedTask.getProject().getId());
    }

    @Test
    @Transactional
    public void testFindById() {
        Project project = createTestProject();
        User ownerUser = new User("Max", "Mustermann", "max@test.de", "pw");
        ownerUser.setVorname("Max");
        ownerUser.setNachname("Mustermann");
        ownerUser.setEmail("max@test.de");
        userRepository.save(ownerUser);
        Member owner = new Member(ownerUser, project, Role.OWNER);
        memberRepository.save(owner);
        Task task = new Task();
        task.setTitle("Task to find");
        task.setDescription("Find me");
        task.setStatus(Status.TODO);
        task.setProject(project);
        task.setOwner(owner);
        task.setAssignees(new ArrayList<>());
        Task saved = taskRepository.save(task);

        Optional<Task> optional = taskRepository.findById(saved.getId());
        assertTrue(optional.isPresent(), "Task sollte in der DB gefunden werden.");
        assertEquals("Task to find", optional.get().getTitle());
    }

    @Test
    @Transactional
    public void testUpdateTask() {
        Project project = createTestProject();
        User ownerUser = new User("Max", "Mustermann", "max@test.de", "pw");
        ownerUser.setVorname("Max");
        ownerUser.setNachname("Mustermann");
        ownerUser.setEmail("max@test.de");
        userRepository.save(ownerUser);
        Member owner = new Member(ownerUser, project, Role.OWNER);
        memberRepository.save(owner);
        Task task = new Task();
        task.setTitle("Update Task");
        task.setDescription("Old desc");
        task.setStatus(Status.TODO);
        task.setProject(project);
        task.setOwner(owner);
        task.setAssignees(new ArrayList<>());
        Task saved = taskRepository.save(task);

        saved.setStatus(Status.IN_PROGRESS);
        Task updated = taskRepository.save(saved);

        assertEquals(Status.IN_PROGRESS, updated.getStatus(), "Status sollte aktualisiert sein.");
    }

    @Test
    @Transactional
    public void testDeleteTask() {
        Project project = createTestProject();
        User ownerUser = new User("Max", "Mustermann", "max@test.de", "pw");
        ownerUser.setVorname("Max");
        ownerUser.setNachname("Mustermann");
        ownerUser.setEmail("max@test.de");
        userRepository.save(ownerUser);
        Member owner = new Member(ownerUser, project, Role.OWNER);
        memberRepository.save(owner);
        Task task = new Task();
        task.setTitle("Delete Task");
        task.setDescription("To be deleted");
        task.setStatus(Status.TODO);
        task.setProject(project);
        task.setOwner(owner);
        task.setAssignees(new ArrayList<>());
        Task saved = taskRepository.save(task);
        Long id = saved.getId();

        taskRepository.deleteById(id);
        Optional<Task> optional = taskRepository.findById(id);
        assertFalse(optional.isPresent(), "Task sollte gelöscht sein.");
    }
}