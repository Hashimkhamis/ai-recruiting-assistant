package com.example.projektplaner.repository;

import com.example.projektplaner.entities.Subtask;
import com.example.projektplaner.entities.Task;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * Dieses Interface der Subtask-Klasse ist für die JPA wichtig
 * und bietet CRUD-Operationen und Query-Methoden speicherungen in der DB an.
 *
 * @author Justin Hübner
 * @Version Mai 2025
 */
@Repository
public interface SubtaskRepository extends JpaRepository<Subtask, Integer> {
//    List<Subtask> findAllByTask(Task task);
    // TODO: Es wurden nicht alle Operationen von mir bedacht, daher bei Bedarf einfach einfügen
}
