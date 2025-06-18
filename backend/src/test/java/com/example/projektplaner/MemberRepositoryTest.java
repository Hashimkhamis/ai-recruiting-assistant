package com.example.projektplaner;

import com.example.projektplaner.entities.Member;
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
 * Integrationstest für die Member-Entity mit echter Datenbankverbindung.
 */
@SpringBootTest
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
@ActiveProfiles("test")
public class MemberRepositoryTest {

    @Autowired
    private MemberRepository memberRepository;

    @Test
    @Order(1)
    @Transactional
    @Rollback(false)
    public void testCreateMember() {
        Member member = new Member("Anna", "Schmidt", "anna.schmidt@example.com", "password");

        Member saved = memberRepository.save(member);

        assertNotNull(saved.getId(), "Member-ID sollte nach dem Speichern existieren.");
        assertEquals("Anna", saved.getVorname());
        assertEquals("Schmidt", saved.getNachname());
        assertEquals("anna.schmidt@example.com", saved.getEmail());
        assertEquals("password", saved.getPassword());
    }

    @Test
    @Order(2)
    @Transactional
    public void testFindById() {
        Member member = new Member("Tom", "Maier", "tom.maier@example.com", "password");

        Member saved = memberRepository.save(member);
        Optional<Member> optional = memberRepository.findById(saved.getId());

        assertTrue(optional.isPresent(), "Member sollte in der DB gefunden werden.");
        Member found = optional.get();
        assertEquals("Tom", found.getVorname());
        assertEquals("tom.maier@example.com", found.getEmail());
    }

    @Test
    @Order(3)
    @Transactional
    @Rollback(false)
    public void testUpdateMember() {
        Member member = new Member("Lisa", "Müller", "lisa.mueller@example.com", "password");
        Member saved = memberRepository.save(member);

        saved.setEmail("lisa.neu@example.com");
        Member updated = memberRepository.save(saved);

        assertEquals("lisa.neu@example.com", updated.getEmail(), "Email sollte aktualisiert sein.");
    }

    @Test
    @Order(4)
    @Transactional
    @Rollback(false)
    public void testDeleteMember() {
        Member member = new Member("Jonas", "Becker", "jonas.becker@example.com");
        Member saved = memberRepository.save(member);
        Long id = saved.getId();

        memberRepository.deleteById(id);

        Optional<Member> deleted = memberRepository.findById(id);
        assertFalse(deleted.isPresent(), "Member sollte gelöscht sein.");
    }
}
