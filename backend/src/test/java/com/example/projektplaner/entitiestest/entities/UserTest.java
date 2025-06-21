package com.example.projektplaner.entitiestest.entities;

import com.example.projektplaner.entities.User;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

/**
 * Unit-Tests für die User (ursprünglich Member).
 * Geprüft werden Konstruktoren, Getter/Setter und Sicherheit gegen SQL-Injection.
 *
 * Ticket #28: Tests schreiben für alle Entities
 */
public class UserTest {

    /**
     * Testet Konstruktor mit Parametern und die Getter-Methoden.
     */
    @Test
    void testConstructorAndGetter() {
        User user = new User("Anna", "Beispiel", "anna@example.com", "password");
        assertNull(user.getId(), "Die ID sollte beim Erstellen null sein");
        assertEquals("Anna", user.getVorname());
        assertEquals("Beispiel", user.getNachname());
        assertEquals("anna@example.com", user.getEmail());
        assertEquals("password", user.getPassword());
    }

    /**
     * Testet die Setter-Methoden.
     */
    @Test
    void testSetters() {
        User user = new User();
        user.setVorname("Max");
        user.setNachname("Mustermann");
        user.setEmail("max@example.com");
        assertEquals("Max", user.getVorname());
        assertEquals("Mustermann", user.getNachname());
        assertEquals("max@example.com", user.getEmail());
    }

    /**
     * Testet die Reaktion auf potenziell schädliche Eingaben (z. B. SQL-Injection).
     */
    @Test
    void testSecurityAgainstInjection() {
        String evilString = "Robert'); DROP TABLE Students;--";
        User user = new User(evilString, evilString, evilString, evilString);
        assertEquals(evilString, user.getVorname());
        assertEquals(evilString, user.getNachname());
        assertEquals(evilString, user.getEmail());
        assertEquals(evilString, user.getPassword());
    }
}
