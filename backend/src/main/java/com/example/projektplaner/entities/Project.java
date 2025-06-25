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
        this.tasks = new ArrayList<>();
        this.members = new ArrayList<>();
        this.status = ProjectStatus.ACTIVE;
    }

    public Project() {
        // Leerer Konstruktor für JPA
        this.tasks = new ArrayList<>();
        this.members = new ArrayList<>();
        this.status = ProjectStatus.ACTIVE;
    }

    /**
     * Fügt einem Projekt einen Benutzer mit definierter Rolle hinzu.
     *
     * @param user Der Benutzer, der hinzugefügt werden soll.
     * @param role Die Rolle des Benutzers im Projekt.
     */
    public void addMember(User user, Role role) { // Role muss weg
        Member member = new Member(user, this, role);
        if (!members.contains(member)) {
            members.add(member);
        }
    }

    /**
     * Entfernt ein Mitglied anhand des Benutzers aus dem Projekt.
     *
     * @param user Der Benutzer, dessen Mitgliedschaft entfernt werden soll.
     */
    public void removeMember(User user) {
        members.removeIf(member -> member.getUser().equals(user));
    }
}
