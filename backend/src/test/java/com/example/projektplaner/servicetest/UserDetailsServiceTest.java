package com.example.projektplaner.servicetest;

import com.example.projektplaner.entities.User;
import com.example.projektplaner.repository.UserRepository;
import com.example.projektplaner.service.UserDetailsServiceImpl;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UsernameNotFoundException;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.when;

/**
 * Testklasse zur Verifizierung des UserDetailsServiceImpl-Verhaltens.
 * Prüft das Laden eines Benutzers anhand der E-Mail-Adresse.
 *
 * Ursprünglich MemberDetailsServiceTest, angepasst auf das neue User-Modell.
 *
 * @author Team
 * @version Juni 2025
 */
public class UserDetailsServiceTest {

    private UserRepository userRepository;
    private UserDetailsServiceImpl userDetailsService;

    @BeforeEach
    void setup() {
        userRepository = Mockito.mock(UserRepository.class);
        userDetailsService = new UserDetailsServiceImpl(userRepository);
    }

    @Test
    void loadUserByUsernameFound() {
        User user = new User();
        user.setEmail("user@example.com");
        user.setPassword("encryptedPassword");

        when(userRepository.findByEmail("user@example.com")).thenReturn(Optional.of(user));

        UserDetails userDetails = userDetailsService.loadUserByUsername("user@example.com");

        assertEquals(user.getEmail(), userDetails.getUsername());
        assertEquals(user.getPassword(), userDetails.getPassword());
    }

    @Test
    void loadUserByUsernameNotFound() {
        when(userRepository.findByEmail("missing@example.com")).thenReturn(Optional.empty());

        assertThrows(UsernameNotFoundException.class, () -> {
            userDetailsService.loadUserByUsername("missing@example.com");
        });
    }
}
