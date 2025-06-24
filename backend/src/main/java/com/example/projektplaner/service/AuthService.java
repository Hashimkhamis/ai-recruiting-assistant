package com.example.projektplaner.service;

import com.example.projektplaner.dto.RegisterRequest;
import com.example.projektplaner.entities.User;
import com.example.projektplaner.exception.CustomExceptions.EmailAlreadyExistsException;
import com.example.projektplaner.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

/**
 * Der AuthService ist zuständig für Registrierungsvorgänge neuer Benutzer.
 * Er überprüft E-Mail-Adressen auf Einzigartigkeit und verschlüsselt Passwörter
 * vor dem Speichern in der Datenbank.
 *
 * Diese Klasse war zuvor auf Member ausgerichtet und wurde im Zuge der Refaktorisierung
 * auf das neue User-Modell angepasst.
 *
 * @author Team
 * @version Juni 2025
 */
@Service
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Autowired
    public AuthService(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    /**
     * Registriert einen neuen Benutzer im System.
     * Wenn die E-Mail bereits existiert, wird eine Exception geworfen.
     * Das Passwort wird vor der Speicherung verschlüsselt.
     *
     * @param request Die Registrierungsdaten (Vorname, Nachname, E-Mail, Passwort)
     */
    public void register(RegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new EmailAlreadyExistsException("E-Mail ist bereits registriert: " + request.getEmail());
        }

        User user = new User();
        user.setVorname(request.getVorname());
        user.setNachname(request.getNachname());
        user.setEmail(request.getEmail());
        user.setPassword(passwordEncoder.encode(request.getPassword()));

        userRepository.save(user);
    }
}
