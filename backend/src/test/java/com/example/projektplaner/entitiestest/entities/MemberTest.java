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

import static org.junit.jupiter.api.Assertions.*;

/**
 * Ticket #28 Tests schreiben für alle Entities
 * Testklasse für die Member-Entity.
 * Diese Klasse ersetzt die vorherige Owner-Testklasse
 * und überprüft die Kernlogik der neuen Member-Entity-Struktur.
 */
@SpringBootTest
@ActiveProfiles("test")
public class MemberTest {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ProjectRepository projectRepository;

    @Test
    @Transactional
    void testKonstruktorUndGetter() {
        User user = new User("Max", "Mustermann", "max@test.de", "pw");
        user.setVorname("Max");
        user.setNachname("Mustermann");
        user.setEmail("max@test.de");
        userRepository.save(user);
        Project project = new Project("Projekt", "Beschreibung", LocalDate.now(), LocalDate.now());
        projectRepository.save(project);
        Member member = new Member(user, project, Role.OWNER);

        assertNull(member.getId());
        assertEquals(user, member.getUser());
        assertEquals(project, member.getProject());
        assertEquals(Role.OWNER, member.getRole());
    }

    @Test
    @Transactional
    void testIsOwnerUndIsRegularMember() {
        User user = new User("Max", "Mustermann", "max@test.de", "pw");
        user.setVorname("Max");
        user.setNachname("Mustermann");
        user.setEmail("max@test.de");
        userRepository.save(user);
        Project project = new Project("Projekt", "Beschreibung", LocalDate.now(), LocalDate.now());
        projectRepository.save(project);

        Member ownerMember = new Member(user, project, Role.OWNER);
        Member regularMember = new Member(user, project, Role.MEMBER);

        assertTrue(ownerMember.isOwner());
        assertFalse(ownerMember.isRegularMember());

        assertFalse(regularMember.isOwner());
        assertTrue(regularMember.isRegularMember());
    }

    @Test
    @Transactional
    void testAddAndRemoveFromProject() {
        User user = new User("Anna", "Beispiel", "anna@b.de", "pw");
        user.setVorname("Anna");
        user.setNachname("Beispiel");
        user.setEmail("anna@b.de");
        userRepository.save(user);
        Project project = new Project("Testprojekt", "Beschreibung", LocalDate.now(), LocalDate.now());
        projectRepository.save(project);

        project.addMember(user, Role.MEMBER);
        assertEquals(1, project.getMembers().size());
        assertEquals(user, project.getMembers().get(0).getUser());

        project.removeMember(user);
        assertTrue(project.getMembers().isEmpty());
    }

    @Test
    @Transactional
    void testEqualsUndHashCode() {
        User user1 = new User("Max", "Mustermann", "max@test.de", "pw");
        user1.setVorname("Max");
        user1.setNachname("Mustermann");
        user1.setEmail("max@test.de");
        userRepository.save(user1);
        Project project1 = new Project("Projekt", "Beschreibung", LocalDate.now(), LocalDate.now());
        projectRepository.save(project1);

        Member member1 = new Member(user1, project1, Role.MEMBER);
        Member member2 = new Member(user1, project1, Role.OWNER); // role shouldn't matter for equality

        member1.setId(1L);
        member2.setId(1L);

        assertEquals(member1, member2);
        assertEquals(member1.hashCode(), member2.hashCode());
    }

    @Test
    void testSicherheitGegenInjection() {
        String evil = "Robert'); DROP TABLE Students;--";
        User user = new User(evil, evil, evil, evil);
        Project project = new Project(evil, evil, LocalDate.now(), LocalDate.now());
        Member member = new Member(user, project, Role.MEMBER);

        assertEquals(evil, member.getUser().getVorname());
        assertEquals(evil, member.getUser().getNachname());
        assertEquals(evil, member.getUser().getEmail());
    }
}
