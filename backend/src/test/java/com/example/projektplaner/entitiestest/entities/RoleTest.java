package com.example.projektplaner.entitiestest.entities;

import com.example.projektplaner.entities.Role;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

public class RoleTest {
    @Test
    void testEnumValues() {
        assertEquals(Role.OWNER, Role.valueOf("OWNER"));
        assertEquals(Role.MEMBER, Role.valueOf("MEMBER"));
        assertEquals(2, Role.values().length);
    }
} 