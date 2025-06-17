package com.example.projektplaner.repository;

import com.example.projektplaner.entities.Member;
import com.example.projektplaner.entities.Project;
import com.example.projektplaner.entities.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * Repository-Interface für Member-Entitäten, stellt Methoden für den Zugriff
 * auf Projektmitgliedschaften zur Verfügung.
 *
 * Ticket #31: Ersetzt OwnerRepository durch MemberRepository.
 *
 * @author Team
 * @version Juni 2025
 */
@Repository
public interface MemberRepository extends JpaRepository<Member, Long> {

    /**
     * Sucht alle Member-Einträge zu einem bestimmten Projekt.
     *
     * @param project Das Projekt
     * @return Liste der zugehörigen Member
     */
    List<Member> findByProject(Project project);

    /**
     * Sucht ein bestimmtes Mitglied basierend auf Benutzer und Projekt.
     *
     * @param user Der Benutzer
     * @param project Das Projekt
     * @return Optional des Members, wenn vorhanden
     */
    Optional<Member> findByUserAndProject(User user, Project project);

    /**
     * Sucht alle Projektmitgliedschaften eines Benutzers.
     *
     * @param user Der Benutzer
     * @return Liste aller zugehörigen Member-Einträge
     */
    List<Member> findByUser(User user);
}
