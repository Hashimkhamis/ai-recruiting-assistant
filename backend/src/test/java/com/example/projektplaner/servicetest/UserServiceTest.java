package com.example.projektplaner.servicetest;

import com.example.projektplaner.dto.UserDto;
import com.example.projektplaner.entities.User;
import com.example.projektplaner.repository.UserRepository;
import com.example.projektplaner.service.UserService;
import jakarta.persistence.EntityNotFoundException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * Unit-Tests für UserService.
 * Testet die wichtigsten CRUD-Methoden mit Mockito.
 */
class UserServiceTest {
    private UserRepository userRepository;
    private UserService userService;

    @BeforeEach
    void setUp() {
        userRepository = Mockito.mock(UserRepository.class);
        userService = new UserService(userRepository);
    }

    /**
     * Testet, dass getAllUsers eine Liste von UserDto zurückgibt,
     * die den Daten aus dem Repository entspricht.
     */
    @Test
    void getAllUsers_returnsDtos() {
        User user = new User();
        user.setId(1L);
        user.setVorname("Max");
        when(userRepository.findAll()).thenReturn(List.of(user));
        List<UserDto> result = userService.getAllUsers();
        assertEquals(1, result.size());
        assertEquals("Max", result.get(0).getVorname());
    }

    /**
     * Testet, dass getAllUsers eine leere Liste zurückgibt, wenn keine User vorhanden sind.
     */
    @Test
    void getAllUsers_returnsEmptyList() {
        when(userRepository.findAll()).thenReturn(List.of());
        List<UserDto> result = userService.getAllUsers();
        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    /**
     * Testet, dass getUserById ein UserDto zurückgibt, wenn der User existiert.
     */
    @Test
    void getUserById_found() {
        User user = new User();
        user.setId(2L);
        user.setVorname("Anna");
        when(userRepository.findById(2L)).thenReturn(Optional.of(user));
        UserDto dto = userService.getUserById(2L);
        assertNotNull(dto);
        assertEquals("Anna", dto.getVorname());
    }

    /**
     * Testet, dass getUserById eine Exception wirft, wenn der User nicht existiert.
     */
    @Test
    void getUserById_notFound() {
        when(userRepository.findById(99L)).thenReturn(Optional.empty());
        assertThrows(EntityNotFoundException.class, () -> userService.getUserById(99L));
    }

    /**
     * Testet, dass getUserById eine Exception wirft, wenn der User nicht existiert.
     */
    @Test
    void getUserById_notFound_throwsException() {
        when(userRepository.findById(123L)).thenReturn(Optional.empty());
        assertThrows(EntityNotFoundException.class, () -> userService.getUserById(123L));
    }

    /**
     * Testet, dass createUser den User speichert und ein passendes UserDto zurückgibt.
     */
    @Test
    void createUser_savesAndReturnsDto() {
        UserDto dto = new UserDto();
        dto.setVorname("Neu");
        User saved = new User();
        saved.setId(5L);
        saved.setVorname("Neu");
        when(userRepository.save(any(User.class))).thenReturn(saved);
        UserDto result = userService.createUser(dto);
        assertEquals(5L, result.getId());
        assertEquals("Neu", result.getVorname());
    }

    /**
     * Testet, dass deleteUser die Methode deleteById des Repositories aufruft.
     */
    @Test
    void deleteUser_delegatesToRepo() {
        userService.deleteUser(7L);
        verify(userRepository).deleteById(7L);
    }

    /**
     * Testet, dass deleteUser eine Exception wirft, wenn der User nicht existiert.
     */
    @Test
    void deleteUser_notFound_throwsException() {
        doThrow(new EntityNotFoundException("User nicht gefunden")).when(userRepository).deleteById(999L);
        assertThrows(EntityNotFoundException.class, () -> userService.deleteUser(999L));
    }
} 