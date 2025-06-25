package com.example.projektplaner.entities;

import java.time.LocalDate;
import java.util.List;
import java.util.ArrayList;

import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.Data;
import com.example.projektplaner.entities.ProjectStatus;

/**
 * Die Klasse repräsentiert ein Projekt, das Aufgaben, Benutzer (über Member) und einen zugehörigen Bericht enthalten kann.
 * Projekte werden von Benutzern erstellt und verwaltet. Die Mitgliedschaften werden über die Member-Entität gesteuert.
 * 
 * ARCHITECTURAL CLEANUP: Removed business logic methods (addMember, removeMember) from entity.
 * These operations are now properly handled by ProjectService to maintain separation of concerns.
 * 
 * NEW: Added ProjectStage enum field for project status management.
 *
 * @author Justin, Hashim
 * @version Juni 2025
 */
@Data
@Entity
@Table(name = "projects")
public class Project {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String title;
    private String description;

    @JsonFormat(pattern = "yyyy-MM-dd")
    private LocalDate startDate;

    @JsonFormat(pattern = "yyyy-MM-dd")
    private LocalDate endDate;

    /**
     * NEW: Project stage using fixed enum values
     * Replaces any previous status field with structured stage management
     */
    @Enumerated(EnumType.STRING)
    @Column(name = "stage")
    private ProjectStage stage;

    @OneToMany(mappedBy = "project", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Task> tasks;

    /**
     * Liste aller Mitglieder dieses Projekts (Verbindung zu User + Rolle).
     */
    @OneToMany(mappedBy = "project", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Member> members;

    @Enumerated(EnumType.STRING)
    private ProjectStatus status = ProjectStatus.ACTIVE;

    public Project(String title, String description, LocalDate startDate, LocalDate endDate) {
        this.title = title;
        this.description = description;
        this.startDate = startDate;
        this.endDate = endDate;
        this.stage = ProjectStage.ACTIVE; // Default to ACTIVE
        this.tasks = new ArrayList<>();
        this.members = new ArrayList<>();
        this.status = ProjectStatus.ACTIVE;
    }

    public Project() {
        // Leerer Konstruktor für JPA
        this.stage = ProjectStage.ACTIVE; // Default to ACTIVE
        this.tasks = new ArrayList<>();
        this.members = new ArrayList<>();
        this.status = ProjectStatus.ACTIVE;
    }

    /**
     * ARCHITECTURAL CLEANUP: Business logic methods removed from entity.
     * 
     * Member management is now properly handled by ProjectService or MemberService.
     * This maintains clean separation of concerns:
     * - Entity: Data model only
     * - Service: Business logic and validation
     * 
     * For member operations, use:
     * - ProjectService.addUser(projectId, userId, role)
     * - ProjectService.removeUser(projectId, userId)
     * - MemberService.createMember(...)
     */
}
