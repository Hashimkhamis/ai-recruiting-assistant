package com.example.projektplaner.entitiestest.entities;

import com.example.projektplaner.entities.*;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

// Ticket #28 Tests schreiben für alle Entities
public class SubtaskTest {

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testKonstruktorUndGetter() {
        Project project = new Project("Testprojekt", "Beschreibung", java.time.LocalDate.now(), java.time.LocalDate.now());
        User ownerUser = new User("Max", "Mustermann", "max@test.de", "pw");
        ownerUser.setVorname("Max");
        ownerUser.setNachname("Mustermann");
        ownerUser.setEmail("max@test.de");
        Member owner = new Member(ownerUser, project, Role.OWNER);
        Task task = new Task("Task für Subtask", "Beschreibung", java.time.LocalDate.now(), Priority.DRINGEND_WICHTIG, Status.TODO, project, owner, new java.util.ArrayList<>());
        Subtask subtask = new Subtask("Sub1", "Beschreibung", Status.TODO, task);
        assertNull(subtask.getId());
        assertEquals("Sub1", subtask.getTitle());
        assertEquals("Beschreibung", subtask.getDescription());
        assertEquals(Status.TODO, subtask.getStatus());
        assertEquals(task, subtask.getTask());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testSetter() {
        Subtask subtask = new Subtask();
        subtask.setId(2L);
        subtask.setTitle("Sub2");
        subtask.setDescription("Desc2");
        subtask.setStatus(Status.IN_PROGRESS);
        Task task = new Task();
        subtask.setTask(task);
        assertEquals(2L, subtask.getId());
        assertEquals("Sub2", subtask.getTitle());
        assertEquals("Desc2", subtask.getDescription());
        assertEquals(Status.IN_PROGRESS, subtask.getStatus());
        assertEquals(task, subtask.getTask());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testStatusAenderung() {
        Subtask subtask = new Subtask();
        subtask.setStatus(Status.TODO);
        assertEquals(Status.TODO, subtask.getStatus());
        subtask.setStatus(Status.IN_PROGRESS);
        assertEquals(Status.IN_PROGRESS, subtask.getStatus());
        subtask.setStatus(Status.CLOSED);
        assertEquals(Status.CLOSED, subtask.getStatus());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testSicherheitGegenInjection() {
        String evilString = "Robert'); DROP TABLE Students;--";
        String script = "<script>alert('XSS')</script>";
        Subtask subtask = new Subtask();
        subtask.setTitle(evilString);
        subtask.setDescription(script);
        assertEquals(evilString, subtask.getTitle());
        assertEquals(script, subtask.getDescription());
    }
}
