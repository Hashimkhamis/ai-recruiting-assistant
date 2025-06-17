package com.example.projektplaner;

import com.example.projektplaner.entities.*;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

// Ticket #28 Tests schreiben für alle Entities
public class OwnerTest {

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testKonstruktorUndVererbung() {
        Owner owner = new Owner( "Max", "Mustermann", "max@example.com", "password");
        assertNull(owner.getId());
        assertEquals("Max", owner.getVorname());
        assertEquals("Mustermann", owner.getNachname());
        assertEquals("max@example.com", owner.getEmail());
        assertTrue(owner instanceof Member);
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testAddAndRemoveUser() {
        Owner owner = new Owner("Max", "Mustermann", "max@example.com", "password");
        Project project = new Project("Projekt", "Beschreibung", LocalDate.now(), LocalDate.now());
        Member member = new Member("Anna", "Beispiel", "anna@example.com");
        owner.addUser(member, project);
        assertTrue(project.getUsers().contains(member));
        owner.removeUser(member, project);
        assertFalse(project.getUsers().contains(member));
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testSicherheitGegenInjection() {
        String evilString = "Robert'); DROP TABLE Students;--";
        Owner owner = new Owner(evilString, evilString, evilString, evilString);
        assertEquals(evilString, owner.getVorname());
        assertEquals(evilString, owner.getNachname());
        assertEquals(evilString, owner.getEmail());
    }
}
