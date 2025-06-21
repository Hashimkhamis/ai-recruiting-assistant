// REST-Controller zur Verwaltung von Benutzern (Users)
// Dieser Controller war zuvor für Member gedacht und wurde auf User umgestellt.
// Bietet Endpunkte zum Abrufen, Erstellen und Löschen von Benutzern.
// Alle Kommentare und Funktionen wurden sinngemäß übernommen.

package com.example.projektplaner.controller;

import com.example.projektplaner.service.UserService;
import com.example.projektplaner.dto.UserDto;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.http.HttpStatus;
import jakarta.validation.Valid;

/**
 * Die Klasse UserController stellt REST-Endpunkte bereit,
 * um Benutzer im System zu verwalten. Sie ermöglicht das Abrufen aller Benutzer,
 * das Anlegen neuer Benutzer sowie das Löschen von Benutzern über ihre ID.
 *
 * Ursprünglich als MemberController implementiert und nun im Zuge der Umstrukturierung angepasst.
 */
@RestController
@RequestMapping("/api/users")
public class UserController {
    private final UserService userService;

    @Autowired
    public UserController(UserService userService) {
        this.userService = userService;
    }

    /**
     * Gibt eine Liste aller Benutzer im System zurück.
     *
     * @return Liste von UserDto-Objekten
     */
    @GetMapping
    public List<UserDto> getAllUsers() {
        return userService.getAllUsers();
    }

    /**
     * Gibt einen Benutzer anhand seiner ID zurück.
     *
     * @param id ID des Benutzers
     * @return UserDto-Objekt
     */
    @GetMapping("/{id}")
    public ResponseEntity<UserDto> getUserById(@PathVariable Long id) {
        UserDto user = userService.getUserById(id);
        if (user == null) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
        }
        return ResponseEntity.ok(user);
    }

    /**
     * Erstellt einen neuen Benutzer im System.
     *
     * @param userDto Daten des neuen Benutzers
     * @return Das gespeicherte UserDto-Objekt
     */
    @PostMapping
    public ResponseEntity<UserDto> createUser(@Valid @RequestBody UserDto userDto) {
        UserDto created = userService.createUser(userDto);
        return ResponseEntity.ok(created);
    }

    /**
     * Löscht einen Benutzer anhand seiner ID.
     *
     * @param id ID des zu löschenden Benutzers
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteUser(@PathVariable Long id) {
        try {
            userService.deleteUser(id);
            return ResponseEntity.ok().build();
        } catch (RuntimeException e) {
            if ("User nicht gefunden".equals(e.getMessage())) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).build();
            }
            throw e;
        }
    }
}
