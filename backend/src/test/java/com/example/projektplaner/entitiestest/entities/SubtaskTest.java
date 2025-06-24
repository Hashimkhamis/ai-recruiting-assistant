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
<<<<<<< HEAD
        Task task = new Task("Task für Subtask", "Beschreibung", java.time.LocalDate.now(), "HIGH", Status.TODO, project, owner, new java.util.ArrayList<>());
        
        // Updated constructor: title, description, owner (User), task
        Subtask subtask = new Subtask("Sub1", "Beschreibung", ownerUser, task);
        
=======
        Task task = new Task("Task für Subtask", "Beschreibung", java.time.LocalDate.now(), Priority.DRINGEND_WICHTIG, Status.TODO, project, owner, new java.util.ArrayList<>());
        Subtask subtask = new Subtask("Sub1", "Beschreibung", Status.TODO, task);
>>>>>>> origin/lrbranch1habits
        assertNull(subtask.getId());
        assertEquals("Sub1", subtask.getTitle());
        assertEquals("Beschreibung", subtask.getDescription());
        assertEquals(ownerUser, subtask.getOwner());
        assertEquals(task, subtask.getTask());
        assertFalse(subtask.isDone()); // Default should be false
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testSetter() {
        Subtask subtask = new Subtask();
        User ownerUser = new User("Max", "Mustermann", "max@test.de", "pw");
        Task task = new Task();
        
        subtask.setId(2L);
        subtask.setTitle("Sub2");
        subtask.setDescription("Desc2");
        subtask.setOwner(ownerUser);
        subtask.setDone(true);
        subtask.setTask(task);
        
        assertEquals(2L, subtask.getId());
        assertEquals("Sub2", subtask.getTitle());
        assertEquals("Desc2", subtask.getDescription());
        assertEquals(ownerUser, subtask.getOwner());
        assertTrue(subtask.isDone());
        assertEquals(task, subtask.getTask());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testDoneStatusAenderung() {
        Subtask subtask = new Subtask();
        
        // Test default state
        assertFalse(subtask.isDone());
        
        // Test setting to done
        subtask.setDone(true);
        assertTrue(subtask.isDone());
        
        // Test setting back to not done
        subtask.setDone(false);
        assertFalse(subtask.isDone());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testDisplayTitle() {
        Subtask subtask = new Subtask();
        subtask.setTitle("Test Task");
        
        // When not done, should return normal title
        subtask.setDone(false);
        assertEquals("Test Task", subtask.getDisplayTitle());
        
        // When done, should return strikethrough title
        subtask.setDone(true);
        assertEquals("~~Test Task~~", subtask.getDisplayTitle());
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

    // Test log entry functionality
    @Test
    void testLogEntries() {
        Subtask subtask = new Subtask();
        
        // Test adding log entries
        subtask.addLogEntry("user1", "Started working on subtask");
        subtask.addLogEntry("user2", "Updated description");
        
        assertEquals(2, subtask.getLogs().size());
        assertEquals("user1", subtask.getLogs().get(0).getAuthor());
        assertEquals("Started working on subtask", subtask.getLogs().get(0).getText());
        assertEquals("user2", subtask.getLogs().get(1).getAuthor());
        assertEquals("Updated description", subtask.getLogs().get(1).getText());
    }
}
