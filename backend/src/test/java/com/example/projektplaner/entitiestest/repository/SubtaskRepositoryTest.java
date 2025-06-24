package com.example.projektplaner.entitiestest.repository;

import com.example.projektplaner.entities.Project;
import com.example.projektplaner.entities.Status;
import com.example.projektplaner.entities.Subtask;
import com.example.projektplaner.entities.Task;
import com.example.projektplaner.entities.User;
import com.example.projektplaner.entities.Member;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.SubtaskRepository;
import com.example.projektplaner.repository.TaskRepository;
import com.example.projektplaner.repository.UserRepository;
import com.example.projektplaner.repository.MemberRepository;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.annotation.Rollback;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Integrationstest für die Subtask-Entity mit echter Datenbankverbindung.
 */
@SpringBootTest
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
@ActiveProfiles("test")
public class SubtaskRepositoryTest {

    @Autowired
    private SubtaskRepository subtaskRepository;

    @Autowired
    private TaskRepository taskRepository;

    @Autowired
    private ProjectRepository projectRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private MemberRepository memberRepository;

    private static Project savedProject;
    private static Task savedTask;
    private static Subtask savedSubtask;
    private static User savedUser;

    @Test
    @Order(1)
    @Transactional
    @Rollback(false)
    public void testCreateSubtask() {
        // Zuerst User speichern
        User ownerUser = new User("Max", "Mustermann", "max@test.de", "pw");
        ownerUser.setVorname("Max");
        ownerUser.setNachname("Mustermann");
        ownerUser.setEmail("max@test.de");
        savedUser = userRepository.save(ownerUser);

        // Projekt speichern
        Project project = new Project();
        project.setTitle("Projekt für Subtask");
        project.setDescription("Beschreibung Projekt Subtask");
        savedProject = projectRepository.save(project);

        // Member speichern
        Member owner = new Member(savedUser, savedProject, com.example.projektplaner.entities.Role.OWNER);
        memberRepository.save(owner);

        // Task speichern
        Task task = new Task();
        task.setTitle("Task für Subtask");
        task.setDescription("Beschreibung Task");
        task.setStatus(Status.TODO);
        task.setProject(savedProject);
        task.setOwner(owner);
        task.setAssignees(new java.util.ArrayList<>());
        savedTask = taskRepository.save(task);

        // Subtask anlegen - updated constructor: title, description, owner (User), task
        Subtask subtask = new Subtask("Subtask 1", "Beschreibung Subtask", savedUser, savedTask);
        savedSubtask = subtaskRepository.save(subtask);

        assertNotNull(savedSubtask.getId(), "Subtask-ID sollte nach Speichern existieren.");
        assertEquals("Subtask 1", savedSubtask.getTitle());
        assertEquals(savedUser.getId(), savedSubtask.getOwner().getId());
        assertFalse(savedSubtask.isDone(), "Subtask sollte initial nicht erledigt sein.");
        assertEquals(savedTask.getId(), savedSubtask.getTask().getId());
    }

    @Test
    @Order(2)
    public void testFindById() {
        Optional<Subtask> optional = subtaskRepository.findById(savedSubtask.getId());
        assertTrue(optional.isPresent(), "Subtask sollte gefunden werden.");
        Subtask found = optional.get();
        assertEquals("Subtask 1", found.getTitle());
    }

    @Test
    @Order(3)
    @Transactional
    @Rollback(false)
    public void testUpdateSubtask() {
        Subtask subtask = subtaskRepository.findById(savedSubtask.getId())
                .orElseThrow(() -> new AssertionError("Subtask nicht gefunden"));

        // Update done status instead of Status enum
        subtask.setDone(true);
        Subtask updated = subtaskRepository.save(subtask);

        assertTrue(updated.isDone(), "Subtask sollte als erledigt markiert sein.");
    }

    @Test
    @Order(4)
    @Transactional
    @Rollback(false)
    public void testDeleteSubtask() {
        subtaskRepository.deleteById(savedSubtask.getId());
        assertFalse(subtaskRepository.findById(savedSubtask.getId()).isPresent(), "Subtask sollte gelöscht sein.");

        // Optional: Task und Projekt auch löschen
        taskRepository.deleteById(savedTask.getId());
        projectRepository.deleteById(savedProject.getId());
        userRepository.deleteById(savedUser.getId());
    }
}
