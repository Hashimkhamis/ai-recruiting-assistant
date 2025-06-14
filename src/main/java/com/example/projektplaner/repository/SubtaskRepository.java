package com.example.projektplaner.repository;

import com.example.projektplaner.entities.Subtask;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

/**
 * Dieses Interface der Subtask-Klasse ist für die JPA wichtig
 * und bietet CRUD-Operationen und Query-Methoden speicherungen in der DB an.
 *
 * @author Justin Hübner, Komeil Azizyar
 * @version Mai 2025
 */
@Repository
public interface SubtaskRepository extends JpaRepository<Subtask, Long> {
}
