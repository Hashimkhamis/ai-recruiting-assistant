package com.example.projektplaner.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.NotBlank;

/**
 * Data Transfer Object zur Darstellung der Mitgliedschaft eines Users in einem Projekt.
 * Enthält die ID, Benutzerdaten, Projekt-ID und Rolle.
 *
 * Ticket #31: Ersetzt OwnerDto durch MemberDto für mehr Flexibilität bei Rollen.
 *
 * @author Team
 * @version Juni 2025
 */
public class MemberDto {
    private Long id;
    @NotNull(message = "UserId darf nicht null sein")
    private Long userId;
    @NotNull(message = "ProjectId darf nicht null sein")
    private Long projectId;
    private String vorname;
    private String nachname;
    private String email;
    @NotBlank(message = "Rolle darf nicht leer sein")
    private String role; // z. B. "OWNER" oder "MEMBER"

    // Getter und Setter
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }

    public Long getProjectId() { return projectId; }
    public void setProjectId(Long projectId) { this.projectId = projectId; }

    public String getVorname() { return vorname; }
    public void setVorname(String vorname) { this.vorname = vorname; }

    public String getNachname() { return nachname; }
    public void setNachname(String nachname) { this.nachname = nachname; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }
}
