package com.example.projektplaner.entitiestest.entities;

import com.example.projektplaner.entities.*;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Unit-Tests für die Project-Entity.
 * UPDATED: Fixed to not call removed business logic methods from Project entity.
 */
class ProjectTest {

    @Test
    void testProjectEntityCreation() {
        Project project = new Project("Projekt X", "Beschreibung X", LocalDate.now(), LocalDate.now().plusDays(7));

        assertEquals("Projekt X", project.getTitle());
        assertEquals("Beschreibung X", project.getDescription());
        assertNotNull(project.getStartDate());
        assertNotNull(project.getEndDate());
    }

    @Test
    void testProjectTitleValidation() {
        Project project = new Project();
        project.setTitle("Valider Titel");

        assertTrue(project.getTitle() != null && !project.getTitle().trim().isEmpty());

        project.setTitle("");
        assertFalse(project.getTitle() != null && !project.getTitle().trim().isEmpty());

        project.setTitle(null);
        assertFalse(project.getTitle() != null && !project.getTitle().trim().isEmpty());
    }

    @Test
    void testMemberCollectionInitialization() {
        Project project = new Project();
        assertNotNull(project.getMembers(), "Member-Collection sollte initialisiert sein.");
        assertTrue(project.getMembers().isEmpty(), "Member-Collection sollte leer sein.");
    }

    // REMOVED: Tests that called addMember/removeMember methods - these are now handled by ProjectService
    // These business logic operations have been moved to the service layer for better separation of concerns
    @Test
    void testProjectWithoutDirectMemberManipulation() {
        Project project = new Project("Test Project", "Test Description", LocalDate.now(), LocalDate.now().plusDays(30));
        User u1 = new User("User", "One", "user1@example.com", "password");
        User u2 = new User("User", "Two", "user2@example.com", "password");

        // Members should be managed through ProjectService, not directly on entity
        Member member1 = new Member(u1, project, Role.OWNER);
        Member member2 = new Member(u2, project, Role.MEMBER);
        
        // Direct member list manipulation for testing purposes only
        project.getMembers().add(member1);
        project.getMembers().add(member2);

        assertEquals(2, project.getMembers().size());
        
        // Clean up for test
        project.getMembers().remove(member1);
        assertEquals(1, project.getMembers().size());
    }
}
