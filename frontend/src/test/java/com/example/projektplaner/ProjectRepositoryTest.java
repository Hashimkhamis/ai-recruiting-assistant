package com.example.projektplaner;

import com.example.projektplaner.entities.Member;
import com.example.projektplaner.entities.Project;
import com.example.projektplaner.repository.ProjectRepository;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.annotation.Rollback;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Integrationstest für die Project-Entity mit echter Datenbankverbindung.
 */
@SpringBootTest
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
@ActiveProfiles("test")
public class ProjectRepositoryTest {

    @Autowired
    private ProjectRepository projectRepository;

    @Test
    @Order(1)
    @Transactional
    @Rollback(false)
    public void testCreateProject() {
        Project project = new Project("Projekt Alpha", "Testbeschreibung Alpha", LocalDate.now(), LocalDate.now());

        Project saved = projectRepository.save(project);

        assertNotNull(saved.getId(), "Projekt-ID sollte nach dem Speichern existieren.");
        assertEquals("Projekt Alpha", saved.getTitle());
    }

    @Test
    @Order(2)
    @Transactional
    public void testFindById() {
        Project project = new Project("Projekt Beta", "Testbeschreibung Beta", LocalDate.now(), LocalDate.now());

        Project saved = projectRepository.save(project);
        Optional<Project> optional = projectRepository.findById(saved.getId());

        assertTrue(optional.isPresent(), "Projekt sollte in der DB gefunden werden.");
        assertEquals("Projekt Beta", optional.get().getTitle());
    }

    @Test
    @Order(3)
    @Transactional
    @Rollback(false)
    public void testAddAndRemoveUser() {
        Project project = new Project("Projekt Gamma", "Projekt mit Benutzer", LocalDate.now(), LocalDate.now());
        Member user = new Member("Max", "Mustermann", "mustermail@gmail.com", "password");

        project.addUser(user);
        Project savedProject = projectRepository.save(project);

        Project updated = projectRepository.findById(savedProject.getId())
                .orElseThrow(() -> new AssertionError("Projekt nicht gefunden nach AddUser"));

        assertTrue(updated.getUsers().stream()
                        .anyMatch(u -> u.getEmail().equals("mustermail@gmail.com")),
                "Benutzer sollte dem Projekt hinzugefügt sein.");

        updated.removeUser(user);
        projectRepository.save(updated);

        Project afterRemove = projectRepository.findById(savedProject.getId())
                .orElseThrow(() -> new AssertionError("Projekt nicht gefunden nach RemoveUser"));

        assertFalse(afterRemove.getUsers().stream()
                        .anyMatch(u -> u.getEmail().equals("mustermail@gmail.com")),
                "Benutzer sollte entfernt sein.");
    }

    @Test
    @Order(4)
    @Transactional
    @Rollback(false)
    public void testDeleteProject() {
        Project project = new Project("Projekt Delta", "Zum Löschen", LocalDate.now(), LocalDate.now());

        Project saved = projectRepository.save(project);
        Long id = saved.getId();

        projectRepository.deleteById(id);

        assertFalse(projectRepository.findById(id).isPresent(),
                "Projekt sollte gelöscht sein.");
    }
}