package com.example.projektplaner.servicetest;

import com.example.projektplaner.dto.RegisterRequest;
import com.example.projektplaner.entities.User;
import com.example.projektplaner.repository.UserRepository;
import com.example.projektplaner.service.AuthService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.mockito.Mockito;
import org.springframework.security.crypto.password.PasswordEncoder;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

/**
 * Unit-Tests für AuthService.
 * Testet die Registrierung eines neuen Users und den Fehlerfall, wenn die E-Mail bereits existiert.
 */
class AuthServiceTest {
    private UserRepository userRepository;
    private PasswordEncoder passwordEncoder;
    private AuthService authService;

    @BeforeEach
    void setUp() {
        userRepository = Mockito.mock(UserRepository.class);
        passwordEncoder = Mockito.mock(PasswordEncoder.class);
        authService = new AuthService(userRepository, passwordEncoder);
    }

    /**
     * Testet, dass register einen neuen User speichert, wenn die E-Mail noch nicht existiert.
     * Das Passwort wird verschlüsselt gespeichert.
     */
    @Test
    void register_success() {
        RegisterRequest req = new RegisterRequest();
        req.setVorname("Max");
        req.setNachname("Muster");
        req.setEmail("max@example.com");
        req.setPassword("pw");
        when(userRepository.existsByEmail("max@example.com")).thenReturn(false);
        when(passwordEncoder.encode("pw")).thenReturn("hashed");
        authService.register(req);
        ArgumentCaptor<User> captor = ArgumentCaptor.forClass(User.class);
        verify(userRepository).save(captor.capture());
        assertEquals("Max", captor.getValue().getVorname());
        assertEquals("hashed", captor.getValue().getPassword());
    }

    /**
     * Testet, dass register eine Exception wirft, wenn die E-Mail bereits existiert.
     */
    @Test
    void register_emailExists_throws() {
        RegisterRequest req = new RegisterRequest();
        req.setEmail("exists@example.com");
        when(userRepository.existsByEmail("exists@example.com")).thenReturn(true);
        assertThrows(RuntimeException.class, () -> authService.register(req));
    }
} 