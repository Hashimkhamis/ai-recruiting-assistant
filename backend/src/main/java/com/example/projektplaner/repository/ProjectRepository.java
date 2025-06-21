package com.example.projektplaner.repository;

import com.example.projektplaner.entities.Project;
import com.example.projektplaner.entities.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Repository-Interface für die Project-Entität.
 * Bietet CRUD-Operationen und Query-Methoden für die Datenpersistenz.
 *
 * @author Justin Hübner, Komeil Azizyar
 * @version Juni 2025
 */
@Repository
public interface ProjectRepository extends JpaRepository<Project, Long> {

    /**
     * Findet alle Projekte, bei denen ein bestimmter Benutzer beteiligt ist.
     * Dies nutzt die Projekt-Mitgliederbeziehung über die Member-Tabelle.
     *
     * @param user Der Benutzer, dessen Projekte abgerufen werden sollen.
     * @return Liste von Projekten, in denen der Benutzer Mitglied ist.
     */
    List<Project> findAllByMembers_User(User user);

    // Weitere spezialisierte Abfragen können bei Bedarf ergänzt werden.
}
