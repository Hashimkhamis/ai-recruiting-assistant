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
     * Zwei Member sind gleich, wenn User und Projekt gleich sind.
     */
    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;

        Member member = (Member) o;

        if (!user.equals(member.user)) return false;
        return project.equals(member.project);
    }

    @Override
    public int hashCode() {
        int result = user.hashCode();
        result = 31 * result + project.hashCode();
        return result;
    }
}
