package com.example.projektplaner.dto;

/**
 * Data Transfer Object (DTO) für die Darstellung eines Users im System.
 * Ursprünglich als MemberDto benannt und im Rahmen der Umstrukturierung angepasst.
 *
 * @author Team
 * @version Juni 2025
 */
public class UserDto {
    private Long id;
    private String vorname;
    private String nachname;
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
