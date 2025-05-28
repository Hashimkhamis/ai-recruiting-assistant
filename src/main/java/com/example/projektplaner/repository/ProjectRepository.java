package com.example.projektplaner.repository;

import com.example.projektplaner.entities.Project;
import org.springframework.stereotype.Repository;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

/**
 * Dieses Interface der Project-Klasse ist für die JPA wichtig
 * und bietet CRUD-Operationen und Query-Methoden speicherungen in der DB an.
 *
 * @author Justin Hübner
 * @Version Mai 2025
 */
@Repository
public interface ProjectRepository extends JpaRepository<Project, Integer> {
    List<Project> findById(int id);
    List<Project> findByOwnerId(int id);
    // TODO: Es wurden nicht alle Operationen von mir bedacht, daher bei Bedarf einfach einfügen
}
