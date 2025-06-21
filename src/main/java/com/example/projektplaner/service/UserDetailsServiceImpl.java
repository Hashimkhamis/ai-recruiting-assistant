package com.example.projektplaner.service;

import com.example.projektplaner.entities.User;
import com.example.projektplaner.repository.UserRepository;
import lombok.Getter;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import java.util.Collections;
import java.util.List;

/**
 * Dieser Service liefert Benutzerinformationen für die Authentifizierung
 * via Spring Security.
 *
 * Hinweis: Der Klassenname bleibt "UserDetailsService" (ohne "Impl"),
 * da es sich um eine konkrete Implementierung des Interfaces
 * org.springframework.security.core.userdetails.UserDetailsService handelt.
 * Die Benennung ist in Ordnung, solange es keine zweite gleichnamige Klasse gibt.
 *
 * @author Team
 * @version Juni 2025
 */
@Getter
@Service
public class UserDetailsServiceImpl implements UserDetailsService {

    private final UserRepository userRepository;

    @Autowired
    public UserDetailsServiceImpl(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    /**
     * Wird von Spring Security beim Login-Prozess verwendet, um User-Daten zu laden.
     *
     * @param email die E-Mail-Adresse des Benutzers
     * @return ein UserDetails-Objekt für Spring Security
     * @throws UsernameNotFoundException wenn kein Benutzer gefunden wurde
     */
    @Override
    public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new UsernameNotFoundException("User with email " + email + " not found"));

        // Standardrolle ROLE_USER zuweisen
        List<GrantedAuthority> authorities = List.of(new SimpleGrantedAuthority("ROLE_USER"));

        return new org.springframework.security.core.userdetails.User(
                user.getEmail(),
                user.getPassword(),
                authorities
        );
    }
}
