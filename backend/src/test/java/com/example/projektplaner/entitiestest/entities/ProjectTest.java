package com.example.projektplaner.entitiestest.entities;

import com.example.projektplaner.entities.*;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.UserRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.ArrayList;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Ticket #28 Tests schreiben für alle Entities
 * Testklasse für die Project-Entity.
 * Berücksichtigt die neue Member-Struktur mit User- und Rollen-Zuweisung.
 */
@SpringBootTest
@ActiveProfiles("test")
public class ProjectTest {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ProjectRepository projectRepository;

    @Test
    @Transactional
    void testKonstruktorUndGetter() {
        Project project = new Project("Projekt1", "Beschreibung1", LocalDate.now(), LocalDate.now());
        project.setStatus(ProjectStatus.ACTIVE);
        assertNull(project.getId());
        assertEquals("Projekt1", project.getTitle());
        assertEquals("Beschreibung1", project.getDescription());
        assertNotNull(project.getTasks());
        assertNotNull(project.getMembers());
        assertEquals(ProjectStatus.ACTIVE, project.getStatus());
    }

    @Test
    @Transactional
    void testSetter() {
        Project project = new Project();
        project.setId(2L);
        project.setTitle("Projekt2");
        project.setDescription("Beschreibung2");
        project.setStatus(ProjectStatus.ARCHIVED);
        assertEquals(2L, project.getId());
        assertEquals("Projekt2", project.getTitle());
        assertEquals("Beschreibung2", project.getDescription());
        assertEquals(ProjectStatus.ARCHIVED, project.getStatus());
    }

    @Test
    @Transactional
    void testTaskAssoziation() {
        Project project = new Project();
        User ownerUser = new User("Max", "Mustermann", "max@test.de", "pw");
        ownerUser.setVorname("Max");
        ownerUser.setNachname("Mustermann");
        ownerUser.setEmail("max@test.de");
        Member owner = new Member(ownerUser, project, Role.OWNER);
        Task task1 = new Task("Task1", "Desc1", LocalDate.of(2025, 6, 1), Priority.DRINGEND_WICHTIG, Status.TODO, project, owner, new ArrayList<>());
        Task task2 = new Task("Task2", "Desc2", LocalDate.of(2025, 6, 1), Priority.DRINGEND_WICHTIG, Status.TODO, project, owner, new ArrayList<>());
        project.getTasks().add(task1);
        project.getTasks().add(task2);
        assertEquals(2, project.getTasks().size());
        assertTrue(project.getTasks().contains(task1));
        assertTrue(project.getTasks().contains(task2));
    }

    @Test
    @Transactional
    void testMemberAssociation() {
        Project project = new Project("Proj", "Mitglieder-Test", LocalDate.now(), LocalDate.now());
        projectRepository.save(project);

        User u1 = new User("Anna", "Beispiel", "anna@b.de", "pass");
        User u2 = new User("Carl", "Doe", "c@d.de", "pass");
        userRepository.save(u1);
        userRepository.save(u2);

        // Test direct member list manipulation since business logic moved to service layer
        Member member1 = new Member(u1, project, Role.OWNER);
        Member member2 = new Member(u2, project, Role.MEMBER);
        
        project.getMembers().add(member1);
        project.getMembers().add(member2);

        assertEquals(2, project.getMembers().size());

        project.getMembers().removeIf(m -> m.getUser().equals(u1));

        assertEquals(1, project.getMembers().size());
        assertFalse(project.getMembers().stream().anyMatch(m -> m.getUser().equals(u1)));
    }

    @Test
    void testSicherheitGegenInjection() {
        String evilString = "Robert'); DROP TABLE Students;--";
        String script = "<script>alert('XSS')</script>";
        Project project = new Project();
        project.setTitle(evilString);
        project.setDescription(script);
        assertEquals(evilString, project.getTitle());
        assertEquals(script, project.getDescription());
    }
}
