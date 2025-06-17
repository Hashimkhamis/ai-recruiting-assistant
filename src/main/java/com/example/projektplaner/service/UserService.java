package com.example.projektplaner.service;

import com.example.projektplaner.dto.UserDto;
import com.example.projektplaner.entities.User;
import com.example.projektplaner.repository.UserRepository;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

/**
 * Service-Klasse für User-bezogene Operationen im System.
 *
 * Verwaltet CRUD-Vorgänge für Benutzer und wandelt zwischen Entity und DTO um.
 * Ursprünglich als MemberService implementiert und im Rahmen der Umstrukturierung
 * auf das neue User-Modell angepasst.
 *
 * @author Team
 * @version Juni 2025
 */
@Service
public class UserService {

    private final UserRepository userRepository;

    @Autowired
    public UserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    /**
     * Gibt eine Liste aller Benutzer als DTOs zurück.
     *
     * @return Liste von UserDto
     */
    public List<UserDto> getAllUsers() {
        return userRepository.findAll().stream()
                .map(this::convertToDto)
                .collect(Collectors.toList());
    }

    /**
     * Gibt einen Benutzer anhand der ID zurück.
     *
     * @param id Benutzer-ID
     * @return UserDto des Benutzers
     * @throws EntityNotFoundException if user not found
     */
    public UserDto getUserById(Long id) {
        Optional<User> optionalUser = userRepository.findById(id);
        return optionalUser.map(this::convertToDto)
                .orElseThrow(() -> new EntityNotFoundException("User with ID " + id + " not found"));
    }

    /**
     * Speichert einen neuen Benutzer.
     *
     * @param dto Die zu speichernden User-Daten
     * @return Das gespeicherte UserDto
     */
    public UserDto createUser(UserDto dto) {
        User user = convertToEntity(dto);
        User savedUser = userRepository.save(user);
        return convertToDto(savedUser);
    }

    /**
     * Löscht einen Benutzer anhand seiner ID.
     *
     * @param id Die ID des zu löschenden Benutzers
     */
    public void deleteUser(Long id) {
        userRepository.deleteById(id);
    }

    /**
     * Konvertiert ein User-Entity in ein DTO.
     *
     * @param user User-Entity
     * @return UserDto
     */
    private UserDto convertToDto(User user) {
        UserDto dto = new UserDto();
        dto.setId(user.getId());
        dto.setVorname(user.getVorname());
        dto.setNachname(user.getNachname());
        dto.setEmail(user.getEmail());
        return dto;
    }

    /**
     * Wandelt ein UserDto in eine User-Entity um.
     *
     * @param dto Daten des Benutzers
     * @return User-Entity
     */
    private User convertToEntity(UserDto dto) {
        User user = new User();
        user.setId(dto.getId());
        user.setVorname(dto.getVorname());
        user.setNachname(dto.getNachname());
        user.setEmail(dto.getEmail());
        return user;
    }
}
