package com.example.projektplaner.entitiestest.repository;

import com.example.projektplaner.entities.User;
import com.example.projektplaner.repository.UserRepository;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.annotation.Rollback;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Integrationstest für die User-Entity mit echter Datenbankverbindung.
 * Ursprünglich: MemberRepositoryTest
 * Angepasst für das neue User-Modell.
 *
 * @author Team
 * @version Juni 2025
 */
@SpringBootTest
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
@ActiveProfiles("test")
public class UserRepositoryTest {

    @Autowired
    private UserRepository userRepository;

    @Test
    @Order(1)
    @Transactional
    @Rollback(false)
    public void testCreateUser() {
        User user = new User("Anna", "Schmidt", "anna.schmidt@example.com", "password");

        User saved = userRepository.save(user);

        assertNotNull(saved.getId(), "User-ID sollte nach dem Speichern existieren.");
        assertEquals("Anna", saved.getVorname());
        assertEquals("Schmidt", saved.getNachname());
        assertEquals("anna.schmidt@example.com", saved.getEmail());
        assertEquals("password", saved.getPassword());
    }

    @Test
    @Order(2)
    @Transactional
    public void testFindById() {
        User user = new User("Tom", "Maier", "tom.maier@example.com", "password");

        User saved = userRepository.save(user);
        Optional<User> optional = userRepository.findById(saved.getId());

        assertTrue(optional.isPresent(), "User sollte in der DB gefunden werden.");
        User found = optional.get();
        assertEquals("Tom", found.getVorname());
        assertEquals("tom.maier@example.com", found.getEmail());
    }

    @Test
    @Order(3)
    @Transactional
    @Rollback(false)
    public void testUpdateUser() {
        User user = new User("Lisa", "Müller", "lisa.mueller@example.com", "password");
        User saved = userRepository.save(user);

        saved.setEmail("lisa.neu@example.com");
        User updated = userRepository.save(saved);

        assertEquals("lisa.neu@example.com", updated.getEmail(), "Email sollte aktualisiert sein.");
    }

    @Test
    @Order(4)
    @Transactional
    @Rollback(false)
    public void testDeleteUser() {
        User user = new User("Jonas", "Becker", "jonas.becker@example.com", "password");
        User saved = userRepository.save(user);
        Long id = saved.getId();

        userRepository.deleteById(id);

        Optional<User> deleted = userRepository.findById(id);
        assertFalse(deleted.isPresent(), "User sollte gelöscht sein.");
    }
}
