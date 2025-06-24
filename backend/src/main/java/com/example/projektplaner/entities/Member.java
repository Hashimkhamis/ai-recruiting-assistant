package com.example.projektplaner.entities;

import jakarta.persistence.*;
import lombok.*;

/**
 * Die Klasse "Member" stellt die Verbindung zwischen einem User und einem Project dar.
 * Sie enthält die jeweilige Rolle des Benutzers innerhalb dieses Projekts (z. B. OWNER, MEMBER).
 * Dies ersetzt die alte Subklassenstruktur wie "Owner extends User".
 *
 * Damit können Benutzer mehreren Projekten mit unterschiedlichen Rollen zugewiesen werden.
 *
 * Hinweis: Der Tabellenname wurde auf "Member" gesetzt, um die Kompatibilität mit der bestehenden DB zu wahren,
 * obwohl die Klasse intern anders benannt ist.
 *
 * @author Justin, Komeil, Hashim
 * @version Juni 2025
 */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "members")
public class Member {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(optional = false)
    @JoinColumn(name = "user_id")
    private User user;

    @ManyToOne(optional = false)
    @JoinColumn(name = "project_id")
    private Project project;

    @Enumerated(EnumType.STRING)
    private Role role;

    /**
     * Konstruktor ohne ID für neue Member-Zuweisungen im Code.
     */
    public Member(User user, Project project, Role role) {
        this.user = user;
        this.project = project;
        this.role = role;
    }

    /**
     * Prüft, ob dieser Member Owner des Projekts ist.
     */
    public boolean isOwner() {
        return Role.OWNER.equals(this.role);
    }

    /**
     * Prüft, ob dieser Member ein reguläres Mitglied ist.
     */
    public boolean isRegularMember() {
        return Role.MEMBER.equals(this.role);
    }

    /**
     * FIXED: Zwei Member sind gleich, wenn ID gleich ist (falls vorhanden) oder User und Projekt gleich sind.
     * Added null safety for proper equality checking.
     */
    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;

        Member member = (Member) o;

        // If both have IDs, compare by ID
        if (id != null && member.id != null) {
            return id.equals(member.id);
        }

        // Otherwise compare by user and project (with null safety)
        if (user != null ? !user.equals(member.user) : member.user != null) return false;
        return project != null ? project.equals(member.project) : member.project == null;
    }

    @Override
    public int hashCode() {
        // If ID exists, use it for hash
        if (id != null) {
            return id.hashCode();
        }
        
        // Otherwise use user and project with null safety
        int result = user != null ? user.hashCode() : 0;
        result = 31 * result + (project != null ? project.hashCode() : 0);
        return result;
    }
}
