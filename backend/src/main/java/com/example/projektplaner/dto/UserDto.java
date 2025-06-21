package com.example.projektplaner.dto;

import jakarta.validation.constraints.NotBlank;

/**
 * Data Transfer Object (DTO) für die Darstellung eines Users im System.
 * Ursprünglich als MemberDto benannt und im Rahmen der Umstrukturierung angepasst.
 *
 * @author Team
 * @version Juni 2025
 */
public class UserDto {
    private Long id;
    @NotBlank(message = "Vorname darf nicht leer sein")
    private String vorname;
    @NotBlank(message = "Nachname darf nicht leer sein")
    private String nachname;
    @NotBlank(message = "E-Mail darf nicht leer sein")
    private String email;

    // Getter und Setter

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getVorname() {
        return vorname;
    }

    public void setVorname(String vorname) {
        this.vorname = vorname;
    }

    public String getNachname() {
        return nachname;
    }

    public void setNachname(String nachname) {
        this.nachname = nachname;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }
}
