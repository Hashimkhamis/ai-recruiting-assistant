package com.example.projektplaner.entitiestest.entities;

import com.example.projektplaner.entities.*;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

import java.time.LocalDate;
import java.util.ArrayList;

// Ticket #28 Tests schreiben für alle Entities
public class TaskTest {

    private final Project project = new Project("Testprojekt", "Beschreibung", LocalDate.now(), LocalDate.now());
    private final User ownerUser = new User("Max", "Mustermann", "max@test.de", "pw");
    private final Member owner = new Member(ownerUser, project, Role.OWNER);

    public TaskTest() {
        ownerUser.setVorname("Max");
        ownerUser.setNachname("Mustermann");
        ownerUser.setEmail("max@test.de");
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testKonstruktorUndGetter() {
        Task task = new Task("Titel", "Beschreibung", LocalDate.of(2025,6,1), Priority.DRINGEND_WICHTIG, Status.TODO, project, owner, new ArrayList<>());
        // null, weil ID automatisch generiert wird, wenn die Task in DB gespeichert wird.
        assertNull(task.getId());
        assertEquals("Titel", task.getTitle());
        assertEquals("Beschreibung", task.getDescription());
        assertEquals(Status.TODO, task.getStatus());
        assertEquals(project, task.getProject());
        assertNotNull(task.getSubtasks());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testSetter() {
        Task task = new Task("Titel", "Beschreibung", LocalDate.of(2025,6,1), Priority.DRINGEND_WICHTIG, Status.TODO, project, owner, new ArrayList<>());
        task.setId(2L);
        task.setTitle("Neuer Titel");
        task.setDescription("Neue Beschreibung");
        task.setStatus(Status.IN_PROGRESS);
        Project project2 = new Project("Projekt2", "Desc", LocalDate.now(), LocalDate.now());
        task.setProject(project2);
        assertEquals(2L, task.getId());
        assertEquals("Neuer Titel", task.getTitle());
        assertEquals("Neue Beschreibung", task.getDescription());
        assertEquals(Status.IN_PROGRESS, task.getStatus());
        assertEquals(project2, task.getProject());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testSubtaskAssoziation() {
<<<<<<< HEAD
        Task task = new Task("Titel", "Beschreibung", LocalDate.of(2025,6,1),"HIGH",Status.TODO, project, owner, new ArrayList<>());
        // Updated constructor: title, description, owner (User), task
        Subtask sub1 = new Subtask("Sub1", "Desc1", ownerUser, task);
        Subtask sub2 = new Subtask("Sub2", "Desc2", ownerUser, task);
=======
        Task task = new Task("Titel", "Beschreibung", LocalDate.of(2025,6,1), Priority.DRINGEND_WICHTIG, Status.TODO, project, owner, new ArrayList<>());
        Subtask sub1 = new Subtask("Sub1", "Desc1", Status.TODO, task);
        Subtask sub2 = new Subtask("Sub2", "Desc2", Status.TODO, task);
>>>>>>> origin/lrbranch1habits
        task.getSubtasks().add(sub1);
        task.getSubtasks().add(sub2);
        assertEquals(2, task.getSubtasks().size());
        assertTrue(task.getSubtasks().contains(sub1));
        assertTrue(task.getSubtasks().contains(sub2));
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testStatusAenderung() {
        Task task = new Task();
        task.setStatus(Status.TODO);
        assertEquals(Status.TODO, task.getStatus());
        task.setStatus(Status.IN_PROGRESS);
        assertEquals(Status.IN_PROGRESS, task.getStatus());
        task.setStatus(Status.CLOSED);
        assertEquals(Status.CLOSED, task.getStatus());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testSicherheitGegenInjection() {
        String evilString = "Robert'); DROP TABLE Students;--";
        String script = "<script>alert('XSS')</script>";
        Task task = new Task();
        task.setTitle(evilString);
        task.setDescription(script);
        assertEquals(evilString, task.getTitle());
        assertEquals(script, task.getDescription());
    }
}
