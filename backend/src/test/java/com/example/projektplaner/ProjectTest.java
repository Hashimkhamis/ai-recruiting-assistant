package com.example.projektplaner;

import com.example.projektplaner.entities.*;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

// Ticket #28 Tests schreiben für alle Entities
public class ProjectTest {

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testKonstruktorUndGetter() {
        Project project = new Project("Projekt1", "Beschreibung1", LocalDate.now(), LocalDate.now());
        // null, weil ID automatisch generiert wird, wenn das Project in DB gespeichert wird.
        assertNull(project.getId());
        assertEquals("Projekt1", project.getTitle());
        assertEquals("Beschreibung1", project.getDescription());
        assertNotNull(project.getTasks());
        assertNotNull(project.getUsers());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testSetter() {
        Project project = new Project();
        project.setId(2L);
        project.setTitle("Projekt2");
        project.setDescription("Beschreibung2");
        assertEquals(2L, project.getId());
        assertEquals("Projekt2", project.getTitle());
        assertEquals("Beschreibung2", project.getDescription());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testTaskAssoziation() {
        Project project = new Project();
        Task task1 = new Task("Task1", "Desc1", LocalDate.of(2025,6,1),"HIGH",Status.TODO, project);
        Task task2 = new Task("Task2", "Desc2", LocalDate.of(2025,6,1),"HIGH",Status.TODO, project);
        project.getTasks().add(task1);
        project.getTasks().add(task2);
        assertEquals(2, project.getTasks().size());
        assertTrue(project.getTasks().contains(task1));
        assertTrue(project.getTasks().contains(task2));
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testUserAssoziation() {
        Project project = new Project();
        // Ticket #28 Tests schreiben für alle Entities: Member mit unterschiedlichen IDs erzeugen, damit equals/hashCode korrekt funktionieren
        Member m1 = new Member("A", "B", "a@b.de");
        m1.setId(1L);
        Member m2 = new Member("C", "D", "c@d.de");
        project.addUser(m1);
        project.addUser(m2);
        assertEquals(2, project.getUsers().size());
        project.removeUser(m1);
        assertEquals(1, project.getUsers().size());
        assertFalse(project.getUsers().contains(m1));
    }

    // Ticket #28 Tests schreiben für alle Entities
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
