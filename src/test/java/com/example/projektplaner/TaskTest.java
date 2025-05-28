package EntitiesTest;

import com.example.projektplaner.entities.*;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;
import java.util.List;

// Ticket #28 Tests schreiben für alle Entities
public class TaskTest {

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testKonstruktorUndGetter() {
        Project project = new Project(1, "Testprojekt", "Beschreibung");
        Task task = new Task(1L, "Titel", "Beschreibung", Status.TODO, project);
        assertEquals(1L, task.getId());
        assertEquals("Titel", task.getTitle());
        assertEquals("Beschreibung", task.getDescription());
        assertEquals(Status.TODO, task.getStatus());
        assertEquals(project, task.getProject());
        assertNotNull(task.getSubtasks());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testSetter() {
        Task task = new Task();
        task.setId(2L);
        task.setTitle("Neuer Titel");
        task.setDescription("Neue Beschreibung");
        task.setStatus(Status.IN_PROGRESS);
        Project project = new Project(2, "Projekt2", "Desc");
        task.setProject(project);
        assertEquals(2L, task.getId());
        assertEquals("Neuer Titel", task.getTitle());
        assertEquals("Neue Beschreibung", task.getDescription());
        assertEquals(Status.IN_PROGRESS, task.getStatus());
        assertEquals(project, task.getProject());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testSubtaskAssoziation() {
        Task task = new Task();
        Subtask sub1 = new Subtask(1L, "Sub1", "Desc1", Status.TODO, task);
        Subtask sub2 = new Subtask(2L, "Sub2", "Desc2", Status.TODO, task);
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
