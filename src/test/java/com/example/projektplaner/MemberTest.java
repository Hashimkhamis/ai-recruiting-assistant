package EntitiesTest;

import com.example.projektplaner.entities.*;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

// Ticket #28 Tests schreiben für alle Entities
public class MemberTest {

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testKonstruktorUndGetter() {
        Member member = new Member(1, "Anna", "Beispiel", "anna@example.com");
        assertEquals(1, member.getId());
        assertEquals("Anna", member.getVorname());
        assertEquals("Beispiel", member.getNachname());
        assertEquals("anna@example.com", member.getEmail());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testSetter() {
        Member member = new Member();
        member.setVorname("Max");
        member.setNachname("Mustermann");
        member.setEmail("max@example.com");
        assertEquals("Max", member.getVorname());
        assertEquals("Mustermann", member.getNachname());
        assertEquals("max@example.com", member.getEmail());
    }

    // Ticket #28 Tests schreiben für alle Entities
    @Test
    void testSicherheitGegenInjection() {
        String evilString = "Robert'); DROP TABLE Students;--";
        Member member = new Member(2, evilString, evilString, evilString);
        assertEquals(evilString, member.getVorname());
        assertEquals(evilString, member.getNachname());
        assertEquals(evilString, member.getEmail());
    }
}
