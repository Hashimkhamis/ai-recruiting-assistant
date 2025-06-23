package com.example.projektplaner.entitiestest.repository;

import com.example.projektplaner.entities.*;
import com.example.projektplaner.repository.MemberRepository;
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
 * Integrationstest für die Member-Entity mit echter Datenbankverbindung.
 * Testet die Beziehung zwischen User, Project und Member.
 *
 * Ticket #31: Ersetzt OwnerRepositoryTest durch MemberRepositoryTest.
 */
@SpringBootTest
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
@ActiveProfiles("test")
public class    MemberRepositoryTest {

    @Autowired
    private MemberRepository memberRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ProjectRepository projectRepository;

    @Test
    @Order(1)
    @Transactional
    @Rollback(false)
    public void testCreateMember() {
        User user = new User("Max", "Mustermann", "max@test.de", "pw");
        user.setVorname("Max");
        user.setNachname("Mustermann");
        user.setEmail("max@test.de");
        userRepository.save(user);

        Project project = new Project("Projekt A", "Beschreibung", LocalDate.now(), LocalDate.now());
        projectRepository.save(project);

        Member member = new Member(user, project, Role.OWNER);
        Member saved = memberRepository.save(member);

        assertNotNull(saved.getId(), "Member-ID sollte nach dem Speichern existieren.");
        assertEquals(Role.OWNER, saved.getRole());
    }

    @Test
    @Order(2)
    @Transactional
    public void testFindById() {
        User user = new User("Erik", "Baum", "erik.baum@example.com", "password");
        userRepository.save(user);

        Project project = new Project("Projekt B", "Beschreibung", LocalDate.now(), LocalDate.now());
        projectRepository.save(project);

        Member member = new Member(user, project, Role.MEMBER);
        Member saved = memberRepository.save(member);

        Optional<Member> optional = memberRepository.findById(saved.getId());
        assertTrue(optional.isPresent(), "Member sollte in der DB gefunden werden.");
        assertEquals("Erik", optional.get().getUser().getVorname());
    }

    @Test
    @Order(3)
    @Transactional
    @Rollback(false)
    public void testUpdateMemberRole() {
        User user = new User("Julia", "Meier", "julia.meier@example.com", "password");
        userRepository.save(user);

        Project project = new Project("Projekt C", "Beschreibung", LocalDate.now(), LocalDate.now());
        projectRepository.save(project);

        Member member = new Member(user, project, Role.MEMBER);
        Member saved = memberRepository.save(member);

        saved.setRole(Role.OWNER);
        Member updated = memberRepository.save(saved);

        assertEquals(Role.OWNER, updated.getRole(), "Rolle sollte aktualisiert sein.");
    }

    @Test
    @Order(4)
    @Transactional
    @Rollback(false)
    public void testDeleteMember() {
        User user = new User("Daniel", "Koch", "daniel.koch@example.com", "password");
        userRepository.save(user);

        Project project = new Project("Projekt D", "Beschreibung", LocalDate.now(), LocalDate.now());
        projectRepository.save(project);

        Member member = new Member(user, project, Role.MEMBER);
        Member saved = memberRepository.save(member);
        Long id = saved.getId();

        memberRepository.deleteById(id);

        Optional<Member> deleted = memberRepository.findById(id);
        assertFalse(deleted.isPresent(), "Member sollte gelöscht sein.");
    }
}