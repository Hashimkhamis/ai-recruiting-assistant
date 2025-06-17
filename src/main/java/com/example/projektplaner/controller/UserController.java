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
    public UserDto getUserById(@PathVariable Long id) {
        return userService.getUserById(id);
    }

    /**
     * Erstellt einen neuen Benutzer im System.
     *
     * @param userDto Daten des neuen Benutzers
     * @return Das gespeicherte UserDto-Objekt
     */
    @PostMapping
    public UserDto createUser(@RequestBody UserDto userDto) {
        return userService.createUser(userDto);
    }

    /**
     * Löscht einen Benutzer anhand seiner ID.
     *
     * @param id ID des zu löschenden Benutzers
     */
    @DeleteMapping("/{id}")
    public void deleteUser(@PathVariable Long id) {
        userService.deleteUser(id);
    }
}
