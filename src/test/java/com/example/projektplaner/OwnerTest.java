package EntitiesTest;

import com.example.projektplaner.entities.*;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

// Ticket #28 Tests schreiben für alle Entities
public class OwnerTest {

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testKonstruktorUndVererbung() {
        Owner owner = new Owner(1, "Max", "Mustermann", "max@example.com");
        assertEquals(1, owner.getId());
        assertEquals("Max", owner.getVorname());
        assertEquals("Mustermann", owner.getNachname());
        assertEquals("max@example.com", owner.getEmail());
        assertTrue(owner instanceof Member);
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testAddAndRemoveUser() {
        Owner owner = new Owner(1, "Max", "Mustermann", "max@example.com");
        Project project = new Project(1, "Projekt", "Beschreibung");
        Member member = new Member(2, "Anna", "Beispiel", "anna@example.com");
        owner.addUser(member, project);
        assertTrue(project.getUsers().contains(member));
        owner.removeUser(member, project);
        assertFalse(project.getUsers().contains(member));
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testSicherheitGegenInjection() {
        String evilString = "Robert'); DROP TABLE Students;--";
        Owner owner = new Owner(3, evilString, evilString, evilString);
        assertEquals(evilString, owner.getVorname());
        assertEquals(evilString, owner.getNachname());
        assertEquals(evilString, owner.getEmail());
    }
}
