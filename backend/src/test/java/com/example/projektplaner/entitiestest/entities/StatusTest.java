package com.example.projektplaner.entitiestest.entities;

import com.example.projektplaner.entities.Status;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class StatusTest {
    @Test
    void testEnumValues() {
        assertEquals(Status.IDEA_STORAGE, Status.valueOf("IDEA_STORAGE"));
        assertEquals(Status.TODO, Status.valueOf("TODO"));
        assertEquals(Status.IN_PROGRESS, Status.valueOf("IN_PROGRESS"));
        assertEquals(Status.REVIEW, Status.valueOf("REVIEW"));
        assertEquals(Status.CLOSED, Status.valueOf("CLOSED"));
        assertEquals(Status.ARCHIVED, Status.valueOf("ARCHIVED"));
        assertEquals(6, Status.values().length);
    }
} 