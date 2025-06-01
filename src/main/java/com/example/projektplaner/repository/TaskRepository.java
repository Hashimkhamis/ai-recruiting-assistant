package com.example.projektplaner.repository;

import com.example.projektplaner.entities.Task;
import org.springframework.stereotype.Repository;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

/**
 * Dieses Interface der Task-Klasse ist für die JPA wichtig
 * und bietet CRUD-Operationen und Query-Methoden speicherungen in der DB an.
 *
 * @author Justin Hübner, Komeil Azizyar
 * @Version Mai 2025
 */
@Repository
public interface TaskRepository extends JpaRepository<Task, Integer> {
//    List<Task> findAllByOrderByIdDesc();
//    List<Task> findAllByOrderByIdAsc();
//    List<Task> findByStatus(String status);
//    List<Task> findByAssignee(String assignee);
}
