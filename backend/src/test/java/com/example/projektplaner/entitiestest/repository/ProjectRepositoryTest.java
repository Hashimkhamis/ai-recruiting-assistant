package com.example.projektplaner.entitiestest.repository;

import com.example.projektplaner.entities.*;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.UserRepository;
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
 * Berücksichtigt die neue Member-Struktur (User + Rolle).
 */
@SpringBootTest
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
@ActiveProfiles("test")
public class ProjectRepositoryTest {

    @Autowired
    private ProjectRepository projectRepository;

    @Autowired
    private UserRepository userRepository;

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
    public void testAddAndRemoveMember() {
        Project project = new Project("Projekt Gamma", "Projekt mit Benutzer", LocalDate.now(), LocalDate.now());
        User user = new User("Max", "Mustermann", "mustermail@gmail.com", "password");
        userRepository.save(user);

        project.addMember(user, Role.OWNER);
        Project savedProject = projectRepository.save(project);

        Project updated = projectRepository.findById(savedProject.getId())
                .orElseThrow(() -> new AssertionError("Projekt nicht gefunden nach addMember"));

        assertTrue(updated.getMembers().stream()
                        .anyMatch(m -> m.getUser().getEmail().equals("mustermail@gmail.com")),
                "Benutzer sollte dem Projekt hinzugefügt sein.");

        updated.removeMember(user);
        projectRepository.save(updated);

        Project afterRemove = projectRepository.findById(savedProject.getId())
                .orElseThrow(() -> new AssertionError("Projekt nicht gefunden nach removeMember"));

        assertFalse(afterRemove.getMembers().stream()
                        .anyMatch(m -> m.getUser().getEmail().equals("mustermail@gmail.com")),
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

    @Test
    @Order(5)
    @Transactional
    public void testEqualsUndHashCodeMember() {
        User user = new User("Max", "Mustermann", "max@example.com", "password");
        userRepository.save(user);
        Project project = new Project("Projekt", "Beschreibung", LocalDate.now(), LocalDate.now());
        projectRepository.save(project);

        Member member1 = new Member(user, project, Role.MEMBER);
        Member member2 = new Member(user, project, Role.OWNER);

        member1.setId(1L);
        member2.setId(1L);

        assertEquals(member1, member2);
        assertEquals(member1.hashCode(), member2.hashCode());
    }
}
