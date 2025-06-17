package com.example.projektplaner;

import com.example.projektplaner.entities.Owner;
import com.example.projektplaner.repository.OwnerRepository;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.annotation.Rollback;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Integrationstest für die Owner-Entity mit echter Datenbankverbindung.
 */
@SpringBootTest
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
@ActiveProfiles("test")
public class OwnerRepositoryTest {

    @Autowired
    private OwnerRepository ownerRepository;

    @Test
    @Order(1)
    @Transactional
    @Rollback(false)
    public void testCreateOwner() {
        Owner owner = new Owner("Sabine", "Keller", "sabine.keller@example.com", "password");

        Owner saved = ownerRepository.save(owner);

        assertNotNull(saved.getId(), "Owner-ID sollte nach dem Speichern existieren.");
        assertEquals("Sabine", saved.getVorname());
        assertEquals("Keller", saved.getNachname());
        assertEquals("sabine.keller@example.com", saved.getEmail());
    }

    @Test
    @Order(2)
    @Transactional
    public void testFindById() {
        Owner owner = new Owner("Erik", "Baum", "erik.baum@example.com", "password");

        Owner saved = ownerRepository.save(owner);
        Optional<Owner> optional = ownerRepository.findById(saved.getId());

        assertTrue(optional.isPresent(), "Owner sollte in der DB gefunden werden.");
        Owner found = optional.get();
        assertEquals("Erik", found.getVorname());
        assertEquals("erik.baum@example.com", found.getEmail());
    }

    @Test
    @Order(3)
    @Transactional
    @Rollback(false)
    public void testUpdateOwner() {
        Owner owner = new Owner("Julia", "Meier", "julia.meier@example.com", "password");
        Owner saved = ownerRepository.save(owner);

        saved.setNachname("Neumann");
        Owner updated = ownerRepository.save(saved);

        assertEquals("Neumann", updated.getNachname(), "Nachname sollte aktualisiert sein.");
    }

    @Test
    @Order(4)
    @Transactional
    @Rollback(false)
    public void testDeleteOwner() {
        Owner owner = new Owner("Daniel", "Koch", "daniel.koch@example.com", "password");
        Owner saved = ownerRepository.save(owner);
        Long id = saved.getId();

        ownerRepository.deleteById(id);

        Optional<Owner> deleted = ownerRepository.findById(id);
        assertFalse(deleted.isPresent(), "Owner sollte gelöscht sein.");
    }
}
