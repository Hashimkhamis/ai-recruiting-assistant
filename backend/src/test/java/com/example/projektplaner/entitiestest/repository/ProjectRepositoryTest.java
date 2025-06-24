package com.example.projektplaner.entitiestest.repository;

import com.example.projektplaner.entities.*;
import com.example.projektplaner.repository.ProjectRepository;
import com.example.projektplaner.repository.UserRepository;
import com.example.projektplaner.repository.MemberRepository;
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
 * UPDATED: Fixed to use direct Member creation instead of removed Project business logic methods.
 */
@SpringBootTest
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
@ActiveProfiles("test")
public class ProjectRepositoryTest {

    @Autowired
    private ProjectRepository projectRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private MemberRepository memberRepository;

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
        Project savedProject = projectRepository.save(project);

        // FIXED: Use direct Member creation and ensure proper association
        Member member = new Member(user, savedProject, Role.OWNER);
        memberRepository.save(member);
        
        // Force refresh from database
        memberRepository.flush();
        projectRepository.flush();

        Project updated = projectRepository.findById(savedProject.getId())
                .orElseThrow(() -> new AssertionError("Projekt nicht gefunden nach addMember"));

        // FIXED: Verify member exists by querying MemberRepository directly (avoids lazy loading issues)
        assertTrue(memberRepository.findAll().stream()
                        .anyMatch(m -> m.getUser().getEmail().equals("mustermail@gmail.com") && 
                                      m.getProject().getId().equals(savedProject.getId())),
                "Benutzer sollte dem Projekt hinzugefügt sein.");

        // FIXED: Use direct member deletion instead of removed business logic methods
        memberRepository.delete(member);
        memberRepository.flush();

        // FIXED: Verify member is deleted by querying MemberRepository directly
        assertFalse(memberRepository.findAll().stream()
                        .anyMatch(m -> m.getUser().getEmail().equals("mustermail@gmail.com") && 
                                      m.getProject().getId().equals(savedProject.getId())),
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
